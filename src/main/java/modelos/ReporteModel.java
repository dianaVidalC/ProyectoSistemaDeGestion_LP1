package modelos;

import java.sql.Date;
import java.util.ArrayList;
import java.util.List;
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
}