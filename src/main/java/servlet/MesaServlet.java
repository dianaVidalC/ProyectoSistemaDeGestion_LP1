package servlet;

import java.io.IOException;
import java.util.List;
import java.util.UUID;

import dao.DAOFactory;
import entidades.Mesa;
import interfaces.MesaInterface;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/mesas.jsp")
public class MesaServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private static final String TOKEN = "tokenMesas";
	private static final List<String> ESTADOS = List.of("Libre", "Ocupada", "Mantenimiento");

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		HttpSession sesion = autorizar(request, response);
		if (sesion == null) {
			return;
		}

		try {
			MesaInterface dao = dao();
			Integer id = idOpcional(request, "editar");
			Mesa formulario = null;

			if (id != null) {
				formulario = dao.obtenerPorId(id);

				if (formulario == null) {
					response.sendError(HttpServletResponse.SC_NOT_FOUND);
					return;
				}

				if (esParaLlevar(formulario)) {
					mostrar(request, response, sesion, dao, null, "No se puede modificar la opción Para Llevar.");
					return;
				}

			} else if ("1".equals(campo(request, "nuevo"))) {
				formulario = new Mesa();
				formulario.setEstado("Libre");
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

		MesaInterface dao = dao();
		Mesa formulario = null;

		try {
			Integer id = idOpcional(request, "id");
			Mesa anterior = id == null ? null : dao.obtenerPorId(id);

			if (id != null && anterior == null) {
				response.sendError(HttpServletResponse.SC_NOT_FOUND);
				return;
			}

			if (esParaLlevar(anterior)) {
				throw new IllegalArgumentException("No se puede modificar ni eliminar la opción Para Llevar.");
			}

			String accion = campo(request, "accion");

			switch (accion) {
			case "guardar":

				formulario = datosFormulario(request, id);
				validar(formulario, anterior);

				int resultado = id == null ? dao.registrar(formulario) : dao.actualizar(formulario);

				if (resultado <= 0) {
					throw new IllegalArgumentException("No se pudo guardar la mesa.");
				}

				sesion.setAttribute("mensajeMesa", "Mesa guardada correctamente.");
				break;

			case "eliminar":

				if (id == null) {
					throw new IllegalArgumentException("Selecciona una mesa.");
				}

				if ("Ocupada".equals(anterior.getEstado())) {
					throw new IllegalArgumentException("No se puede eliminar una mesa ocupada.");
				}

				if (dao.eliminar(id) == 0) {
					throw new IllegalArgumentException("La mesa ya no existe.");
				}

				sesion.setAttribute("mensajeMesa", "Mesa eliminada correctamente.");
				break;

			default:
				response.sendError(HttpServletResponse.SC_BAD_REQUEST);
				return;
			}

			response.sendRedirect(request.getContextPath() + "/mesas.jsp");

		} catch (IllegalArgumentException e) {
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
			MesaInterface dao, Mesa formulario, String error) throws ServletException, IOException {

		if (sesion.getAttribute(TOKEN) == null) {
			sesion.setAttribute(TOKEN, UUID.randomUUID().toString());
		}

		request.setAttribute("mesas", dao.listar());
		request.setAttribute("estados", ESTADOS);
		request.setAttribute("formularioMesa", formulario);
		request.setAttribute("errorMesa", error);
		request.setAttribute("mensajeMesa", sesion.getAttribute("mensajeMesa"));

		sesion.removeAttribute("mensajeMesa");

		request.getRequestDispatcher("/WEB-INF/vistas/mesas.jsp").forward(request, response);
	}

	private Mesa datosFormulario(HttpServletRequest request, Integer id) {
		Mesa mesa = new Mesa();

		mesa.setIdMesa(id == null ? 0 : id);
		mesa.setNumeroMesa(campo(request, "numeroMesa"));
		mesa.setEstado(campo(request, "estado"));

		try {
			mesa.setCapacidad(Integer.parseInt(campo(request, "capacidad")));
		} catch (NumberFormatException e) {
			mesa.setCapacidad(0);
		}

		return mesa;
	}

	private void validar(Mesa mesa, Mesa anterior) {

		if (mesa.getNumeroMesa().isEmpty() || mesa.getNumeroMesa().length() > 20) {
			throw new IllegalArgumentException("El número de mesa debe tener entre 1 y 20 caracteres.");
		}

		if (esParaLlevar(mesa)) {
			throw new IllegalArgumentException("Para Llevar es una opción reservada del sistema.");
		}

		if (mesa.getCapacidad() <= 0) {
			throw new IllegalArgumentException("La capacidad debe ser mayor a cero.");
		}

		if (!ESTADOS.contains(mesa.getEstado())) {
			throw new IllegalArgumentException("Selecciona un estado válido.");
		}

		boolean estabaOcupada = anterior != null && "Ocupada".equals(anterior.getEstado());

		boolean quedaOcupada = "Ocupada".equals(mesa.getEstado());

		if (estabaOcupada != quedaOcupada) {
			throw new IllegalArgumentException("El estado Ocupada se gestiona desde el módulo de pedidos.");
		}
	}

	private boolean esParaLlevar(Mesa mesa) {
		return mesa != null && "Para Llevar".equalsIgnoreCase(mesa.getNumeroMesa());
	}

	private MesaInterface dao() {
		return DAOFactory.getDaoFactory(DAOFactory.MYSQL).getMesaDAO();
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

	private String campo(HttpServletRequest request, String nombre) {
		String valor = request.getParameter(nombre);
		return valor == null ? "" : valor.trim();
	}

	private Integer idOpcional(HttpServletRequest request, String nombre) {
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
			throw new IllegalArgumentException("El identificador no es válido.", e);
		}

		throw new IllegalArgumentException("El identificador no es válido.");
	}

	private void errorDatos(HttpServletResponse response, IllegalStateException error) throws IOException {

		log("Error en mantenimiento de mesas", error);
		response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE, "No se pudo acceder a los datos de mesas.");
	}
}