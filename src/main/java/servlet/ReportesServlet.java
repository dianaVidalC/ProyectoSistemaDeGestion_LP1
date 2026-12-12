
package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import util.ReportePDF;

import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import dao.DAOFactory;
import interfaces.ReportesInterface;

@WebServlet("/ReportesServlet")

public class ReportesServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		request.setCharacterEncoding("UTF-8");

		HttpSession session = request.getSession(false);

		if (session == null || session.getAttribute("username") == null) {

			response.sendRedirect("login.jsp");
			return;
		}

		DAOFactory dao = DAOFactory.getDaoFactory(DAOFactory.MYSQL);

		if (dao == null) {
			throw new ServletException("No se pudo obtener DAOFactory.");
		}

		ReportesInterface reportesInterface = dao.getReportes();

		try {

			String desde = request.getParameter("fechaDesde");
			String hasta = request.getParameter("fechaHasta");

			LocalDate fechaDesde;
			LocalDate fechaHasta;

			if (desde == null || desde.trim().isEmpty()) {
				fechaDesde = LocalDate.now();
			} else {
				fechaDesde = LocalDate.parse(desde);
			}

			if (hasta == null || hasta.trim().isEmpty()) {
				fechaHasta = LocalDate.now();
			} else {
				fechaHasta = LocalDate.parse(hasta);
			}

			if (fechaDesde.isAfter(fechaHasta)) {

				request.setAttribute("errorReporte", "La fecha inicial no puede ser mayor que la fecha final.");

				cargarDatosVacios(request, fechaDesde, fechaHasta);

				request.getRequestDispatcher("reportes.jsp").forward(request, response);

				return;
			}

			BigDecimal ventasDia = reportesInterface.obtenerVentasPeriodo(fechaDesde, fechaHasta);

			if (ventasDia == null) {
				ventasDia = BigDecimal.ZERO;
			}

			Map<String, Object> resumen = reportesInterface.obtenerResumenPedidos(fechaDesde, fechaHasta);

			if (resumen == null) {
				resumen = new HashMap<>();
			}

			Object pedidosAtendidos = resumen.getOrDefault("pedidosAtendidos", 0);

			Object mesasAtendidas = resumen.getOrDefault("mesasAtendidas", 0);

			Object pedidosParaLlevar = resumen.getOrDefault("pedidosParaLlevar", 0);

			request.setAttribute("pedidosAtendidos", pedidosAtendidos);

			request.setAttribute("mesasAtendidas", mesasAtendidas);

			request.setAttribute("pedidosParaLlevar", pedidosParaLlevar);

			List<Map<String, Object>> ranking = reportesInterface.obtenerRankingPlatos(fechaDesde, fechaHasta);

			if (ranking == null) {
				ranking = new ArrayList<>();
			}

			int mayorCantidad = 0;

			for (Map<String, Object> plato : ranking) {

				Object cantidad = plato.get("units_sold");

				int unidades = cantidad == null ? 0 : Integer.parseInt(cantidad.toString());

				if (unidades > mayorCantidad) {
					mayorCantidad = unidades;
				}
			}

			for (Map<String, Object> plato : ranking) {

				Object cantidad = plato.get("units_sold");

				int unidades = cantidad == null ? 0 : Integer.parseInt(cantidad.toString());

				double porcentaje = mayorCantidad > 0 ? (unidades * 100.0 / mayorCantidad) : 0;

				plato.put("porcentaje", porcentaje);
			}

			request.setAttribute("rankingPlatos", ranking);

			Map<String, Object> platoMasVendido = ranking.isEmpty() ? null : ranking.get(0);

			request.setAttribute("platoMasVendido", platoMasVendido);

			List<Map<String, Object>> detalleVentas = reportesInterface.obtenerDetalleVentas(fechaDesde, fechaHasta);

			if (detalleVentas == null) {
				detalleVentas = new ArrayList<>();
			}

			request.setAttribute("detalleVentas", detalleVentas);

			request.setAttribute("fechaDesde", fechaDesde.toString());

			request.setAttribute("fechaHasta", fechaHasta.toString());

			request.setAttribute("ventasDia", ventasDia);

			String exportar = request.getParameter("exportar");

			if ("pdf".equalsIgnoreCase(exportar)) {

				byte[] archivoPDF = ReportePDF.generar(fechaDesde, fechaHasta, ventasDia, resumen, ranking,
						detalleVentas);

				response.reset();

				response.setContentType("application/pdf");

				response.setHeader("Content-Disposition", "attachment; filename=\"Reporte_Ventas_La_Mesa.pdf\"");

				response.setContentLength(archivoPDF.length);

				response.getOutputStream().write(archivoPDF);
				response.getOutputStream().flush();

				return;
			}

			request.getRequestDispatcher("reportes.jsp").forward(request, response);

		} catch (DateTimeParseException e) {

			request.setAttribute("errorReporte", "El formato de fecha no es válido.");

			cargarDatosVacios(request, LocalDate.now(), LocalDate.now());

			request.getRequestDispatcher("reportes.jsp").forward(request, response);

		} catch (Exception e) {

			log("Error al generar reportes de ventas", e);

			throw new ServletException("Error al consultar los reportes de ventas.", e);
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		doGet(request, response);
	}

	private void cargarDatosVacios(HttpServletRequest request, LocalDate fechaDesde, LocalDate fechaHasta) {

		request.setAttribute("ventasDia", BigDecimal.ZERO);

		request.setAttribute("pedidosAtendidos", 0);

		request.setAttribute("mesasAtendidas", 0);

		request.setAttribute("pedidosParaLlevar", 0);

		request.setAttribute("platoMasVendido", null);

		request.setAttribute("rankingPlatos", new ArrayList<Map<String, Object>>());

		request.setAttribute("detalleVentas", new ArrayList<Map<String, Object>>());

		request.setAttribute("fechaDesde", fechaDesde.toString());

		request.setAttribute("fechaHasta", fechaHasta.toString());
	}

}
