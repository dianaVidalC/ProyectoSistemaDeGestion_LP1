package servlet;

import java.io.IOException;

import dao.DAOFactory;
import interfaces.ConsultaInterface;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/consultas.jsp")
public class ConsultaServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		response.setHeader("Cache-Control", "no-store");
		HttpSession sesion = request.getSession(false);
		if (sesion == null || sesion.getAttribute("username") == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
		String rol = String.valueOf(sesion.getAttribute("rol"));
		boolean administrador = "Administrador".equalsIgnoreCase(rol);
		boolean personal = "empleados".equals(EmpleadoServlet.campo(request, "vista"));
		if ((!administrador && personal) || (!administrador && !"Cajero".equalsIgnoreCase(rol)
				&& !"Mozo".equalsIgnoreCase(rol))) {
			response.sendError(HttpServletResponse.SC_FORBIDDEN);
			return;
		}

		DAOFactory fabrica = DAOFactory.getDaoFactory(DAOFactory.MYSQL);
		ConsultaInterface dao = fabrica.getConsultaDAO();
		request.setAttribute("administrador", administrador);
		request.setAttribute("vistaPersonal", personal);
		try {
			request.setAttribute("categorias", dao.listarCategorias());
			boolean primeraConsulta = request.getParameter("vista") == null
					&& request.getParameter("categoria") == null && request.getParameter("estado") == null
					&& request.getParameter("minimo") == null && request.getParameter("maximo") == null;
			request.setAttribute("precioMinimo", primeraConsulta ? "0" : EmpleadoServlet.campo(request, "minimo"));
			request.setAttribute("precioMaximo", primeraConsulta ? "100" : EmpleadoServlet.campo(request, "maximo"));
			if (administrador) {
				request.setAttribute("turnos", EmpleadoServlet.TURNOS);
				request.setAttribute("roles", fabrica.getEmpleadoDAO().listarRoles());
				if (!personal) {
					request.setAttribute("personas", dao.consultarEmpleadosPorTurno(null, null));
				}
			}
			if (personal) {
				request.setAttribute("precioMinimo", "0");
				request.setAttribute("precioMaximo", "100");
				request.setAttribute("platos", dao.consultarPlatosPorCategoria(null, null, 0.0, 100.0));
				String turno = EmpleadoServlet.campo(request, "turno");
				if (!turno.isEmpty() && !EmpleadoServlet.TURNOS.contains(turno)) {
					throw new IllegalArgumentException("Selecciona un turno válido.");
				}
				request.setAttribute("personas", dao.consultarEmpleadosPorTurno(
						turno.isEmpty() ? null : turno, EmpleadoServlet.idOpcional(request, "rol")));
			} else {
				String estado = EmpleadoServlet.campo(request, "estado");
				Double minimo = primeraConsulta ? Double.valueOf(0) : precio(request, "minimo");
				Double maximo = primeraConsulta ? Double.valueOf(100) : precio(request, "maximo");
				if (!estado.isEmpty() && !"Disponible".equals(estado) && !"Agotado".equals(estado)) {
					throw new IllegalArgumentException("Selecciona un estado válido.");
				}
				if (minimo != null && maximo != null && minimo > maximo) {
					throw new IllegalArgumentException("El precio mínimo debe ser menor o igual al máximo.");
				}
				request.setAttribute("platos", dao.consultarPlatosPorCategoria(
						EmpleadoServlet.idOpcional(request, "categoria"), estado.isEmpty() ? null : estado,
						minimo, maximo));
			}
		} catch (IllegalArgumentException e) {
			response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
			request.setAttribute("errorConsulta", e.getMessage());
		} catch (IllegalStateException e) {
			log("Error al ejecutar una consulta operativa", e);
			response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE, "No se pudo ejecutar la consulta.");
			return;
		}
		request.getRequestDispatcher("/WEB-INF/vistas/consultas.jsp").forward(request, response);
	}

	private Double precio(HttpServletRequest request, String nombre) {
		String valor = EmpleadoServlet.campo(request, nombre);
		if (valor.isEmpty()) {
			return null;
		}
		if (!valor.matches("[0-9]{1,8}([.,][0-9]{1,2})?")) {
			throw new IllegalArgumentException("Escribe un precio válido con hasta dos decimales.");
		}
		return Double.valueOf(valor.replace(',', '.'));
	}
}
