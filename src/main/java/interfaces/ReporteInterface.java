package interfaces;

import java.sql.Date;
import java.util.List;
import entidades.ReporteRankingPlato;
import entidades.ReporteVenta;

public interface ReporteInterface {
	List<ReporteVenta> reporteVentasPorFecha(Date fechaInicio, Date fechaFin);

	List<ReporteRankingPlato> reporteRankingPlatos(Date fechaInicio, Date fechaFin);
}