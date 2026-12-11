
package interfaces;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

public interface ReportesInterface {

	BigDecimal obtenerVentasPeriodo(LocalDate fechaDesde, LocalDate fechaHasta);

	Map<String, Object> obtenerResumenPedidos(LocalDate fechaDesde, LocalDate fechaHasta);

	List<Map<String, Object>> obtenerRankingPlatos(LocalDate fechaDesde, LocalDate fechaHasta);

	List<Map<String, Object>> obtenerDetalleVentas(LocalDate fechaDesde, LocalDate fechaHasta);
}
