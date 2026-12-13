package interfaces;

import java.math.BigDecimal;
import java.sql.Date;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

import entidades.ReporteRankingPlato;
import entidades.ReporteVenta;

public interface ReporteInterface {
	List<ReporteVenta> reporteVentasPorFecha(Date fechaInicio, Date fechaFin);

	List<ReporteRankingPlato> reporteRankingPlatos(Date fechaInicio, Date fechaFin);
	
	BigDecimal obtenerVentasPeriodo(LocalDate fechaDesde, LocalDate fechaHasta);

	Map<String, Object> obtenerResumenPedidos(LocalDate fechaDesde, LocalDate fechaHasta);

	List<Map<String, Object>> obtenerRankingPlatos(LocalDate fechaDesde, LocalDate fechaHasta);

	List<Map<String, Object>> obtenerDetalleVentas(LocalDate fechaDesde, LocalDate fechaHasta);
}