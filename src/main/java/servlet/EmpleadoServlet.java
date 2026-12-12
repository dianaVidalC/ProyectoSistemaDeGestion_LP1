package servlet;

import java.io.IOException;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

import dao.DAOFactory;
import entidades.Empleado;
import entidades.Rol;
import interfaces.EmpleadoInterface;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/empleados.jsp")
public class EmpleadoServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	static final List<String> TURNOS = List.of("Mañana", "Tarde", "Noche");
	private static final List<String> ESTADOS = List.of("Activo", "Inactivo");
	private static final String TOKEN = "tokenEmpleados";

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession sesion = autorizar(request, response);
		if (sesion == null) {
			return;
		}
		try {
			EmpleadoInterface dao = dao();
			Integer editar = idOpcional(request, "editar");
			Empleado formulario = editar == null
					? ("1".equals(campo(request, "nuevo")) ? new Empleado() : null)
					: dao.obtenerPorId(editar);
			if (editar != null && formulario == null) {
				response.sendError(HttpServletResponse.SC_NOT_FOUND);
				return;
			}
			mostrar(request, response, sesion, dao, formulario, null);
		} catch (IllegalArgumentException e) {
			response.sendError(HttpServletResponse.SC_BAD_REQUEST, e.getMessage());
		} catch (IllegalStateException e) {
			errorDatos(response, e);
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		HttpSession sesion = autorizar(request, response);
		if (sesion == null) {
			return;
		}
		if (sesion.getAttribute(TOKEN) == null || !sesion.getAttribute(TOKEN).equals(request.getParameter("token"))) {
			response.sendError(HttpServletResponse.SC_FORBIDDEN);
			return;
		}

		EmpleadoInterface dao = dao();
		Empleado formulario = null;
		try {
			Integer id = idOpcional(request, "id");
			Empleado anterior = id == null ? null : dao.obtenerPorId(id);
			if (id != null && anterior == null) {
				response.sendError(HttpServletResponse.SC_NOT_FOUND);
				return;
			}

			boolean propiaCuenta = anterior != null && anterior.getUsuario().equals(sesion.getAttribute("username"));
			String accion = campo(request, "accion");
			if ("desactivar".equals(accion)) {
				if (id == null) {
					throw new IllegalArgumentException("Selecciona un empleado.");
				}
				if (propiaCuenta) {
					throw new IllegalArgumentException("No puedes desactivar tu propia cuenta.");
				}
				dao.eliminar(id);
			} else if ("guardar".equals(accion)) {
				formulario = datosFormulario(request, id);
				validar(formulario, dao.listarRoles());
				if (propiaCuenta && (anterior.getIdRol() != formulario.getIdRol()
						|| !anterior.getUsuario().equals(formulario.getUsuario())
						|| !"Activo".equals(formulario.getEstado()))) {
					throw new IllegalArgumentException("Tu cuenta debe conservar su usuario, rol y estado activo.");
				}
				if (id == null) {
					dao.registrar(formulario);
				} else {
					dao.actualizar(formulario);
				}
			} else {
				response.sendError(HttpServletResponse.SC_BAD_REQUEST);
				return;
			}
			sesion.setAttribute("mensajeEmpleado", "desactivar".equals(accion)
					? "Empleado desactivado." : "Empleado guardado.");
			response.sendRedirect(request.getContextPath() + "/empleados.jsp");
		} catch (IllegalArgumentException e) {
			if (formulario != null) {
				formulario.setClave(null);
			}
			response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
			try {
				mostrar(request, response, sesion, dao, formulario, e.getMessage());
			} catch (IllegalStateException fallo) {
				errorDatos(response, fallo);
			}
		} catch (IllegalStateException e) {
			errorDatos(response, e);
		}
	}

	private void mostrar(HttpServletRequest request, HttpServletResponse response, HttpSession sesion,
			EmpleadoInterface dao, Empleado formulario, String error) throws ServletException, IOException {
		String busqueda = campo(request, "buscar").toLowerCase(Locale.ROOT);
		Integer rol = idOpcional(request, "rol");
		String turno = campo(request, "turno");
		List<Empleado> empleados = dao.listar().stream()
				.filter(empleado -> (rol == null || empleado.getIdRol() == rol)
						&& (turno.isEmpty() || turno.equalsIgnoreCase(empleado.getTurno()))
						&& (empleado.getDni().contains(busqueda)
								|| empleado.getUsuario().toLowerCase(Locale.ROOT).contains(busqueda)
								|| empleado.getNombreCompleto().toLowerCase(Locale.ROOT).contains(busqueda)))
				.toList();
		if (sesion.getAttribute(TOKEN) == null) {
			sesion.setAttribute(TOKEN, UUID.randomUUID().toString());
		}
		request.setAttribute("empleados", empleados);
		request.setAttribute("roles", dao.listarRoles());
		request.setAttribute("turnos", TURNOS);
		request.setAttribute("formularioEmpleado", formulario);
		request.setAttribute("errorEmpleado", error);
		request.setAttribute("mensajeEmpleado", sesion.getAttribute("mensajeEmpleado"));
		sesion.removeAttribute("mensajeEmpleado");
		request.getRequestDispatcher("/WEB-INF/vistas/empleados.jsp").forward(request, response);
	}

	private Empleado datosFormulario(HttpServletRequest request, Integer id) {
		Empleado empleado = new Empleado();
		empleado.setIdEmpleado(id == null ? 0 : id);
		empleado.setDni(campo(request, "dni"));
		empleado.setNombres(campo(request, "nombres"));
		empleado.setApellidos(campo(request, "apellidos"));
		empleado.setUsuario(campo(request, "usuario"));
		String clave = request.getParameter("clave");
		empleado.setClave(clave == null || clave.isBlank() ? null : clave);
		empleado.setTurno(campo(request, "turnoEmpleado"));
		empleado.setEstado(campo(request, "estado"));
		try {
			empleado.setIdRol(Integer.parseInt(campo(request, "rolEmpleado")));
		} catch (NumberFormatException e) {
			empleado.setIdRol(0);
		}
		return empleado;
	}

	private void validar(Empleado empleado, List<Rol> roles) {
		if (!empleado.getDni().matches("[0-9]{8}")) {
			throw new IllegalArgumentException("El DNI debe tener ocho dígitos.");
		}
		if (!longitudValida(empleado.getNombres(), 60) || !longitudValida(empleado.getApellidos(), 60)
				|| !longitudValida(empleado.getUsuario(), 30)) {
			throw new IllegalArgumentException("Completa los nombres, apellidos y usuario dentro de sus límites.");
		}
		if (empleado.getClave() == null ? empleado.getIdEmpleado() == 0 : empleado.getClave().length() > 100) {
			throw new IllegalArgumentException("Indica una contraseña de hasta 100 caracteres para el registro.");
		}
		if (!TURNOS.contains(empleado.getTurno()) || !ESTADOS.contains(empleado.getEstado())
				|| roles.stream().noneMatch(rol -> rol.getIdRol() == empleado.getIdRol())) {
			throw new IllegalArgumentException("Selecciona un rol, turno y estado válidos.");
		}
	}

	private boolean longitudValida(String valor, int maximo) {
		return !valor.isEmpty() && valor.length() <= maximo;
	}

	private EmpleadoInterface dao() {
		return DAOFactory.getDaoFactory(DAOFactory.MYSQL).getEmpleadoDAO();
	}

	private HttpSession autorizar(HttpServletRequest request, HttpServletResponse response) throws IOException {
		response.setHeader("Cache-Control", "no-store");
		HttpSession sesion = request.getSession(false);
		if (sesion == null || sesion.getAttribute("username") == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return null;
		}
		if (!"Administrador".equalsIgnoreCase(String.valueOf(sesion.getAttribute("rol")))) {
			response.sendError(HttpServletResponse.SC_FORBIDDEN);
			return null;
		}
		return sesion;
	}

	private void errorDatos(HttpServletResponse response, IllegalStateException error) throws IOException {
		log("Error en mantenimiento de empleados", error);
		response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE, "No se pudo acceder a los datos de empleados.");
	}

	static String campo(HttpServletRequest request, String nombre) {
		String valor = request.getParameter(nombre);
		return valor == null ? "" : valor.strip();
	}

	static Integer idOpcional(HttpServletRequest request, String nombre) {
		String valor = campo(request, nombre);
		if (valor.isEmpty()) {
			return null;
		}
		try {
			int id = Integer.parseInt(valor);
			if (id > 0) {
				return id;
			}
		} catch (NumberFormatException e) {
			throw new IllegalArgumentException("El identificador indicado no es válido.", e);
		}
		throw new IllegalArgumentException("El identificador indicado no es válido.");
	}
}
