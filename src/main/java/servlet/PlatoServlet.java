package servlet;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Iterator;
import java.util.List;
import java.util.UUID;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;

import dao.DAOFactory;
import entidades.Categoria;
import entidades.Plato;
import interfaces.PlatoInterface;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet({ "/platos.jsp", "/img/platos/*" })
@MultipartConfig(maxFileSize = 2 * 1024 * 1024, maxRequestSize = 3 * 1024 * 1024)
public class PlatoServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;
	private static final String TOKEN = "tokenPlatos";
	private static final Path CARPETA_IMAGENES = Paths.get(System.getProperty("user.home"), "la-mesa", "platos");

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		if ("/img/platos".equals(request.getServletPath())) {
			mostrarImagen(request, response);
			return;
		}

		HttpSession sesion = autorizar(request, response);
		if (sesion == null) {
			return;
		}

		try {
			PlatoInterface dao = dao();
			Integer id = idOpcional(request, "editar");
			Plato formulario = null;

			if (id != null) {
				formulario = dao.obtenerPorId(id);
				if (formulario == null) {
					response.sendError(HttpServletResponse.SC_NOT_FOUND);
					return;
				}
			} else if ("1".equals(campo(request, "nuevo"))) {
				formulario = new Plato();
				formulario.setEstado("Disponible");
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

		if ("/img/platos".equals(request.getServletPath())) {
			response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
			return;
		}

		request.setCharacterEncoding("UTF-8");

		HttpSession sesion = autorizar(request, response);
		if (sesion == null) {
			return;
		}

		if (esMultipart(request)) {
			try {
				request.getParts();
			} catch (IllegalStateException e) {
				response.sendError(HttpServletResponse.SC_REQUEST_ENTITY_TOO_LARGE,
						"La imagen supera el tamaño permitido.");
				return;
			} catch (ServletException e) {
				response.sendError(HttpServletResponse.SC_BAD_REQUEST, "No se pudo procesar el archivo.");
				return;
			}
		}

		if (sesion.getAttribute(TOKEN) == null || !sesion.getAttribute(TOKEN).equals(request.getParameter("token"))) {
			response.sendError(HttpServletResponse.SC_FORBIDDEN);
			return;
		}

		PlatoInterface dao = dao();
		Plato formulario = null;
		String imagenNueva = null;
		String imagenAnterior = null;

		try {
			Integer id = idOpcional(request, "id");
			Plato anterior = id == null ? null : dao.obtenerPorId(id);

			if (id != null && anterior == null) {
				response.sendError(HttpServletResponse.SC_NOT_FOUND);
				return;
			}

			String accion = campo(request, "accion");

			switch (accion) {
			case "guardar":

				formulario = new Plato();
				imagenAnterior = anterior == null ? null : anterior.getImagenUrl();

				formulario.setIdPlato(id == null ? 0 : id);
				formulario.setCodigo(campo(request, "codigo"));
				formulario.setNombre(campo(request, "nombre"));
				formulario.setEstado(campo(request, "estado"));
				formulario.setImagenUrl(imagenAnterior);

				try {
					formulario.setIdCategoria(Integer.parseInt(campo(request, "categoria")));
				} catch (NumberFormatException e) {
					formulario.setIdCategoria(0);
				}

				String precio = campo(request, "precio");

				if (!precio.matches("[0-9]{1,8}(\\.[0-9]{1,2})?")) {
					throw new IllegalArgumentException("Ingresa un precio válido con hasta dos decimales.");
				}

				formulario.setPrecio(Double.parseDouble(precio));
				validar(formulario, dao.listarCategorias());

				imagenNueva = guardarImagen(request);

				if (imagenNueva != null) {
					formulario.setImagenUrl(imagenNueva);
				}

				int resultado = id == null ? dao.registrar(formulario) : dao.actualizar(formulario);

				if (resultado <= 0) {
					throw new IllegalArgumentException("No se pudo guardar el plato.");
				}

				imagenNueva = null;
				sesion.setAttribute("mensajePlato", "Plato guardado correctamente.");
				break;

			case "eliminar":

				if (id == null) {
					throw new IllegalArgumentException("Selecciona un plato.");
				}

				if (dao.eliminar(id) == 0) {
					throw new IllegalArgumentException("El plato ya no existe.");
				}

				sesion.setAttribute("mensajePlato", "Plato eliminado correctamente.");
				break;

			default:
				response.sendError(HttpServletResponse.SC_BAD_REQUEST);
				return;
			}

			response.sendRedirect(request.getContextPath() + "/platos.jsp");

		} catch (IllegalArgumentException e) {
			response.setStatus(HttpServletResponse.SC_BAD_REQUEST);

			if (formulario != null && imagenNueva != null) {
				formulario.setImagenUrl(imagenAnterior);
			}

			try {
				mostrar(request, response, sesion, dao, formulario, e.getMessage());
			} catch (IllegalStateException fallo) {
				errorDatos(response, fallo);
			}

		} catch (IllegalStateException e) {
			errorDatos(response, e);
		} finally {
			if (imagenNueva != null) {
				eliminarImagenTemporal(CARPETA_IMAGENES.resolve(imagenNueva.substring("platos/".length())));
			}
		}
	}

	private void mostrar(HttpServletRequest request, HttpServletResponse response, HttpSession sesion,
			PlatoInterface dao, Plato formulario, String error) throws ServletException, IOException {

		if (sesion.getAttribute(TOKEN) == null) {
			sesion.setAttribute(TOKEN, UUID.randomUUID().toString());
		}

		request.setAttribute("platos", dao.listar());
		request.setAttribute("categorias", dao.listarCategorias());
		request.setAttribute("formularioPlato", formulario);
		request.setAttribute("errorPlato", error);
		request.setAttribute("mensajePlato", sesion.getAttribute("mensajePlato"));

		sesion.removeAttribute("mensajePlato");
		request.getRequestDispatcher("/WEB-INF/vistas/platos.jsp").forward(request, response);
	}

	private void validar(Plato plato, List<Categoria> categorias) {

		if (plato.getCodigo().isEmpty() || plato.getCodigo().length() > 15) {
			throw new IllegalArgumentException("El código debe tener entre 1 y 15 caracteres.");
		}

		if (plato.getNombre().isEmpty() || plato.getNombre().length() > 100) {
			throw new IllegalArgumentException("El nombre debe tener entre 1 y 100 caracteres.");
		}

		if (plato.getPrecio() <= 0) {
			throw new IllegalArgumentException("El precio debe ser mayor a cero.");
		}

		if (!"Disponible".equals(plato.getEstado()) && !"Agotado".equals(plato.getEstado())) {
			throw new IllegalArgumentException("Selecciona un estado válido.");
		}

		for (Categoria categoria : categorias) {
			if (categoria.getIdCategoria() == plato.getIdCategoria()) {
				return;
			}
		}

		throw new IllegalArgumentException("Selecciona una categoría válida.");
	}

	private String guardarImagen(HttpServletRequest request) throws IOException, ServletException {

		if (!esMultipart(request)) {
			return null;
		}

		Part archivo = request.getPart("imagen");

		if (archivo == null || archivo.getSize() == 0) {
			return null;
		}

		if (archivo.getSize() > 2 * 1024 * 1024) {
			throw new IllegalArgumentException("La imagen no debe superar los 2 MB.");
		}

		String extension = validarImagen(archivo);
		String nombre = UUID.randomUUID().toString() + extension;
		Path destino = CARPETA_IMAGENES.resolve(nombre);

		try {
			Files.createDirectories(CARPETA_IMAGENES);

			try (InputStream entrada = archivo.getInputStream()) {
				Files.copy(entrada, destino);
			}

			return "platos/" + nombre;

		} catch (IOException e) {
			eliminarImagenTemporal(destino);
			throw new IllegalStateException("No se pudo guardar la imagen del plato.", e);
		}
	}

	private String validarImagen(Part archivo) {

		try (InputStream entrada = archivo.getInputStream();
				ImageInputStream imagen = ImageIO.createImageInputStream(entrada)) {

			if (imagen == null) {
				throw new IllegalArgumentException("La imagen seleccionada no es válida.");
			}

			Iterator<ImageReader> lectores = ImageIO.getImageReaders(imagen);

			if (!lectores.hasNext()) {
				throw new IllegalArgumentException("La imagen seleccionada no es válida.");
			}

			ImageReader lector = lectores.next();

			try {
				lector.setInput(imagen);
				String formato = lector.getFormatName();
				String extension;

				if ("JPEG".equalsIgnoreCase(formato)) {
					extension = ".jpg";
				} else if ("PNG".equalsIgnoreCase(formato)) {
					extension = ".png";
				} else {
					throw new IllegalArgumentException("Solo se permiten imágenes JPG o PNG.");
				}

				if (lector.getWidth(0) > 4096 || lector.getHeight(0) > 4096) {
					throw new IllegalArgumentException("La imagen no debe superar los 4096 píxeles por lado.");
				}

				lector.read(0);
				return extension;

			} finally {
				lector.dispose();
			}

		} catch (IOException e) {
			throw new IllegalArgumentException("No se pudo leer la imagen seleccionada.", e);
		}
	}

	private void mostrarImagen(HttpServletRequest request, HttpServletResponse response) throws IOException {

		HttpSession sesion = request.getSession(false);

		if (sesion == null || sesion.getAttribute("username") == null) {
			response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
			return;
		}

		String ruta = request.getPathInfo();

		if (ruta == null || !ruta.matches("/[a-f0-9-]{36}\\.(jpg|png)")) {
			response.sendError(HttpServletResponse.SC_NOT_FOUND);
			return;
		}

		Path imagen = CARPETA_IMAGENES.resolve(ruta.substring(1));

		if (!Files.isRegularFile(imagen)) {
			response.sendError(HttpServletResponse.SC_NOT_FOUND);
			return;
		}

		response.setContentType(ruta.endsWith(".png") ? "image/png" : "image/jpeg");
		response.setHeader("X-Content-Type-Options", "nosniff");
		response.setHeader("Cache-Control", "private");
		response.setContentLengthLong(Files.size(imagen));

		Files.copy(imagen, response.getOutputStream());
	}

	private void eliminarImagenTemporal(Path imagen) {
		try {
			Files.deleteIfExists(imagen);
		} catch (IOException e) {
			log("No se pudo eliminar la imagen temporal.", e);
		}
	}

	private boolean esMultipart(HttpServletRequest request) {
		return request.getContentType() != null && request.getContentType().startsWith("multipart/form-data");
	}

	private PlatoInterface dao() {
		return DAOFactory.getDaoFactory(DAOFactory.MYSQL).getPlatoDAO();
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

		log("Error en mantenimiento de platos", error);
		response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE, "No se pudo acceder a los datos de platos.");
	}
}