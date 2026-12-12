package modelos;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import database.MysqlConexion;
import entidades.Comprobante;
import entidades.DetallePedido;
import entidades.Mesa;
import entidades.Pedido;
import entidades.Plato;
import interfaces.PedidoInterface;

public class PedidoModel implements PedidoInterface {

	@Override
	public List<Plato> listarCartaDisponible() {
		List<Plato> lista = new ArrayList<>();
		String sql = "SELECT d.dish_id, d.code, d.name, d.category_id, c.name AS category_name, "
				+ "d.price, d.image_url, d.status " + "FROM dishes d "
				+ "INNER JOIN categories c ON d.category_id = c.category_id " + "WHERE d.status = 'Disponible' "
				+ "ORDER BY c.category_id, d.name";

		try (Connection con = MysqlConexion.getConexion();
				PreparedStatement ps = con.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			while (rs.next()) {
				Plato p = new Plato();
				p.setIdPlato(rs.getInt("dish_id"));
				p.setCodigo(rs.getString("code"));
				p.setNombre(rs.getString("name"));
				p.setIdCategoria(rs.getInt("category_id"));
				p.setNombreCategoria(rs.getString("category_name"));
				p.setPrecio(rs.getDouble("price"));
				p.setImagenUrl(rs.getString("image_url"));
				p.setEstado(rs.getString("status"));
				lista.add(p);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return lista;
	}

	@Override
	public List<Mesa> listarMesasParaPedido() {
		List<Mesa> lista = new ArrayList<>();
		String sql = "SELECT table_id, table_number, capacity, status FROM dining_tables "
				+ "WHERE status <> 'Mantenimiento' " + "ORDER BY table_id";

		try (Connection con = MysqlConexion.getConexion();
				PreparedStatement ps = con.prepareStatement(sql);
				ResultSet rs = ps.executeQuery()) {

			while (rs.next()) {
				Mesa m = new Mesa();
				m.setIdMesa(rs.getInt("table_id"));
				m.setNumeroMesa(rs.getString("table_number"));
				m.setCapacidad(rs.getInt("capacity"));
				m.setEstado(rs.getString("status"));
				lista.add(m);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return lista;
	}

	@Override
	public String registrarPedidoYComprobante(Pedido pedido, Comprobante comprobante) {
		Connection con = null;
		PreparedStatement psOrder = null;
		PreparedStatement psDetail = null;
		PreparedStatement psReceipt = null;
		PreparedStatement psTable = null;
		ResultSet rsKeys = null;
		String numeroGenerado = null;

		String sqlOrder = "INSERT INTO orders (table_id, employee_id, subtotal, tax, total, status) "
				+ "VALUES (?, ?, ?, ?, ?, 'Pagado')";
		String sqlDetail = "INSERT INTO order_details (order_id, dish_id, quantity, unit_price, line_total) "
				+ "VALUES (?, ?, ?, ?, ?)";
		String sqlReceipt = "INSERT INTO receipts (order_id, receipt_type, receipt_number, payment_method, total_amount, status) "
				+ "VALUES (?, ?, ?, ?, ?, 'Pagado')";
		String sqlTable = "UPDATE dining_tables SET status = 'Libre' WHERE table_id = ?";

		try {
			con = MysqlConexion.getConexion();
			con.setAutoCommit(false);

			psOrder = con.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS);
			psOrder.setInt(1, pedido.getIdMesa());
			psOrder.setInt(2, pedido.getIdEmpleado());
			psOrder.setDouble(3, pedido.getSubtotal());
			psOrder.setDouble(4, pedido.getIgv());
			psOrder.setDouble(5, pedido.getTotal());
			psOrder.executeUpdate();

			rsKeys = psOrder.getGeneratedKeys();
			int idPedidoGenerado = 0;
			if (rsKeys.next()) {
				idPedidoGenerado = rsKeys.getInt(1);
			} else {
				throw new SQLException("No se pudo obtener el ID del pedido generado.");
			}

			psDetail = con.prepareStatement(sqlDetail);
			for (DetallePedido det : pedido.getDetalles()) {
				psDetail.setInt(1, idPedidoGenerado);
				psDetail.setInt(2, det.getIdPlato());
				psDetail.setInt(3, det.getCantidad());
				psDetail.setDouble(4, det.getPrecioUnitario());
				psDetail.setDouble(5, det.getImporte());
				psDetail.addBatch();
			}
			psDetail.executeBatch();

			numeroGenerado = generarSiguienteCorrelativo(con, comprobante.getTipoComprobante());
			psReceipt = con.prepareStatement(sqlReceipt);
			psReceipt.setInt(1, idPedidoGenerado);
			psReceipt.setString(2, comprobante.getTipoComprobante());
			psReceipt.setString(3, numeroGenerado);
			psReceipt.setString(4, comprobante.getMetodoPago());
			psReceipt.setDouble(5, pedido.getTotal());
			psReceipt.executeUpdate();

			psTable = con.prepareStatement(sqlTable);
			psTable.setInt(1, pedido.getIdMesa());
			psTable.executeUpdate();

			con.commit();
		} catch (SQLException e) {
			numeroGenerado = null;
			if (con != null) {
				try {
					con.rollback();
				} catch (SQLException ex) {
					ex.printStackTrace();
				}
			}
			e.printStackTrace();
		} finally {
			cerrarRecursos(rsKeys, psOrder, psDetail, psReceipt, psTable, con);
		}

		return numeroGenerado;
	}

	@Override
	public int guardarPedidoEnAtencion(Pedido pedido) {
		Connection con = null;
		PreparedStatement psOrder = null;
		PreparedStatement psDetail = null;
		PreparedStatement psTable = null;
		ResultSet rsKeys = null;
		int idPedidoGenerado = 0;

		String sqlOrder = "INSERT INTO orders (table_id, employee_id, subtotal, tax, total, status) "
				+ "VALUES (?, ?, ?, ?, ?, 'En Atención')";
		String sqlDetail = "INSERT INTO order_details (order_id, dish_id, quantity, unit_price, line_total) "
				+ "VALUES (?, ?, ?, ?, ?)";
		String sqlTable = "UPDATE dining_tables SET status = 'Ocupada' "
				+ "WHERE table_id = ? AND table_number <> 'Para Llevar'";

		try {
			con = MysqlConexion.getConexion();
			con.setAutoCommit(false);

			psOrder = con.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS);
			psOrder.setInt(1, pedido.getIdMesa());
			psOrder.setInt(2, pedido.getIdEmpleado());
			psOrder.setDouble(3, pedido.getSubtotal());
			psOrder.setDouble(4, pedido.getIgv());
			psOrder.setDouble(5, pedido.getTotal());
			psOrder.executeUpdate();

			rsKeys = psOrder.getGeneratedKeys();
			if (rsKeys.next()) {
				idPedidoGenerado = rsKeys.getInt(1);
			} else {
				throw new SQLException("No se pudo generar el pedido.");
			}

			psDetail = con.prepareStatement(sqlDetail);
			for (DetallePedido det : pedido.getDetalles()) {
				psDetail.setInt(1, idPedidoGenerado);
				psDetail.setInt(2, det.getIdPlato());
				psDetail.setInt(3, det.getCantidad());
				psDetail.setDouble(4, det.getPrecioUnitario());
				psDetail.setDouble(5, det.getImporte());
				psDetail.addBatch();
			}
			psDetail.executeBatch();

			psTable = con.prepareStatement(sqlTable);
			psTable.setInt(1, pedido.getIdMesa());
			psTable.executeUpdate();

			con.commit();
		} catch (SQLException e) {
			idPedidoGenerado = 0;
			if (con != null) {
				try {
					con.rollback();
				} catch (SQLException ex) {
					ex.printStackTrace();
				}
			}
			e.printStackTrace();
		} finally {
			cerrarRecursos(rsKeys, psOrder, psDetail, null, psTable, con);
		}

		return idPedidoGenerado;
	}

	private String generarSiguienteCorrelativo(Connection con, String tipoComprobante) throws SQLException {
		String prefijo = "Factura".equalsIgnoreCase(tipoComprobante) ? "F001-" : "B001-";
		String sql = "SELECT MAX(receipt_number) FROM receipts WHERE receipt_number LIKE ?";
		int siguiente = 1;

		try (PreparedStatement ps = con.prepareStatement(sql)) {
			ps.setString(1, prefijo + "%");
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next() && rs.getString(1) != null) {
					String ultimo = rs.getString(1);
					String parteNum = ultimo.substring(ultimo.indexOf('-') + 1);
					siguiente = Integer.parseInt(parteNum) + 1;
				}
			}
		}
		return String.format("%s%04d", prefijo, siguiente);
	}

	private void cerrarRecursos(ResultSet rs, PreparedStatement ps1, PreparedStatement ps2, PreparedStatement ps3,
			PreparedStatement ps4, Connection con) {
		try {
			if (rs != null)
				rs.close();
		} catch (SQLException ignored) {
		}
		try {
			if (ps1 != null)
				ps1.close();
		} catch (SQLException ignored) {
		}
		try {
			if (ps2 != null)
				ps2.close();
		} catch (SQLException ignored) {
		}
		try {
			if (ps3 != null)
				ps3.close();
		} catch (SQLException ignored) {
		}
		try {
			if (ps4 != null)
				ps4.close();
		} catch (SQLException ignored) {
		}
		if (con != null) {
			try {
				con.setAutoCommit(true);
				con.close();
			} catch (SQLException ignored) {
			}
		}
	}

	@Override
	public int obtenerIdEmpleadoPorUsername(String username) {
		int idEmpleado = 0;
		String sql = "SELECT employee_id FROM employees WHERE username = ? AND status = 'Activo'";

		try (Connection con = MysqlConexion.getConexion(); PreparedStatement ps = con.prepareStatement(sql)) {
			ps.setString(1, username);
			try (ResultSet rs = ps.executeQuery()) {
				if (rs.next()) {
					idEmpleado = rs.getInt("employee_id");
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		}
		return idEmpleado;
	}
}