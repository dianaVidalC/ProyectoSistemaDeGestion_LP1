package modelos;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import database.MysqlConexion;
import entidades.ReporteRankingPlato;
import entidades.ReporteVenta;
import interfaces.ReporteInterface;

public class ReporteModel implements ReporteInterface {

	@Override
	public List<ReporteVenta> reporteVentasPorFecha(Date fechaInicio, Date fechaFin) {
		return new ArrayList<>();
	}

	@Override
	public List<ReporteRankingPlato> reporteRankingPlatos(Date fechaInicio, Date fechaFin) {
		return new ArrayList<>();
	}

	private Connection obtenerConexion() throws SQLException {

		Connection cn = MysqlConexion.getConexion();

		if (cn == null) {
			throw new SQLException("No se pudo establecer conexión con MySQL.");
		}

		return cn;
	}

	@Override
	public BigDecimal obtenerVentasPeriodo(LocalDate fechaDesde, LocalDate fechaHasta) {

		String sql = "SELECT COALESCE(SUM(total_amount), 0) AS ventas " + "FROM receipts " + "WHERE status = 'Pagado' "
				+ "AND DATE(issued_at) BETWEEN ? AND ?";

		try (Connection cn = obtenerConexion(); PreparedStatement ps = cn.prepareStatement(sql)) {

			ps.setDate(1, Date.valueOf(fechaDesde));
			ps.setDate(2, Date.valueOf(fechaHasta));

			try (ResultSet rs = ps.executeQuery()) {

				if (rs.next()) {
					return rs.getBigDecimal("ventas");
				}
			}

		} catch (SQLException e) {
			throw new RuntimeException("Error al obtener las ventas del periodo.", e);
		}

		return BigDecimal.ZERO;
	}

	@Override
	public Map<String, Object> obtenerResumenPedidos(LocalDate fechaDesde, LocalDate fechaHasta) {

		Map<String, Object> resumen = new HashMap<>();

		String sql = "SELECT " + "COUNT(o.order_id) AS pedidosAtendidos, "
				+ "SUM(CASE WHEN dt.table_number <> 'Para Llevar' " + "THEN 1 ELSE 0 END) AS mesasAtendidas, "
				+ "SUM(CASE WHEN dt.table_number = 'Para Llevar' " + "THEN 1 ELSE 0 END) AS pedidosParaLlevar "
				+ "FROM orders o " + "INNER JOIN dining_tables dt " + "ON o.table_id = dt.table_id "
				+ "WHERE o.status = 'Pagado' " + "AND DATE(o.order_date) BETWEEN ? AND ?";

		try (Connection cn = obtenerConexion(); PreparedStatement ps = cn.prepareStatement(sql)) {

			ps.setDate(1, Date.valueOf(fechaDesde));
			ps.setDate(2, Date.valueOf(fechaHasta));

			try (ResultSet rs = ps.executeQuery()) {

				if (rs.next()) {

					resumen.put("pedidosAtendidos", rs.getInt("pedidosAtendidos"));

					resumen.put("mesasAtendidas", rs.getInt("mesasAtendidas"));

					resumen.put("pedidosParaLlevar", rs.getInt("pedidosParaLlevar"));
				}
			}

		} catch (SQLException e) {
			throw new RuntimeException("Error al obtener el resumen de pedidos.", e);
		}

		return resumen;
	}

	@Override
	public List<Map<String, Object>> obtenerRankingPlatos(LocalDate fechaDesde, LocalDate fechaHasta) {

		List<Map<String, Object>> lista = new ArrayList<>();

		String sql = "{CALL sp_top_selling_dishes(?, ?)}";

		try (Connection cn = obtenerConexion(); CallableStatement cs = cn.prepareCall(sql)) {

			cs.setDate(1, Date.valueOf(fechaDesde));
			cs.setDate(2, Date.valueOf(fechaHasta));

			try (ResultSet rs = cs.executeQuery()) {

				while (rs.next()) {

					Map<String, Object> plato = new HashMap<>();

					plato.put("dish_name", rs.getString("dish_name"));

					plato.put("units_sold", rs.getInt("units_sold"));

					plato.put("total_revenue", rs.getBigDecimal("total_revenue"));

					lista.add(plato);
				}
			}

		} catch (SQLException e) {
			throw new RuntimeException("Error al obtener el ranking de platos vendidos.", e);
		}

		return lista;
	}

	@Override
	public List<Map<String, Object>> obtenerDetalleVentas(LocalDate fechaDesde, LocalDate fechaHasta) {

		List<Map<String, Object>> lista = new ArrayList<>();

		String sql = "{CALL sp_sales_by_date(?, ?)}";

		try (Connection cn = obtenerConexion(); CallableStatement cs = cn.prepareCall(sql)) {

			cs.setDate(1, Date.valueOf(fechaDesde));
			cs.setDate(2, Date.valueOf(fechaHasta));

			try (ResultSet rs = cs.executeQuery()) {

				while (rs.next()) {

					Map<String, Object> venta = new HashMap<>();

					venta.put("receipt_number", rs.getString("receipt_number"));

					venta.put("sale_time", rs.getString("sale_time"));

					venta.put("table_number", rs.getString("table_number"));

					venta.put("employee_name", rs.getString("employee_name"));

					venta.put("payment_method", rs.getString("payment_method"));

					venta.put("total_amount", rs.getBigDecimal("total_amount"));

					venta.put("status", rs.getString("status"));

					lista.add(venta);
				}
			}

		} catch (SQLException e) {
			throw new RuntimeException("Error al obtener el detalle de ventas.", e);
		}

		return lista;
	}
}