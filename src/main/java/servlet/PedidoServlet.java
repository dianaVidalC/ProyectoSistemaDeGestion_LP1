package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.List;

import dao.DAOFactory;
import entidades.Comprobante;
import entidades.DetallePedido;
import entidades.Mesa;
import entidades.Pedido;
import entidades.Plato;
import interfaces.PedidoInterface;

/**
 * Servlet implementation class PedidoServlet
 */
@WebServlet("/PedidoServlet")
public class PedidoServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
	private PedidoInterface pedidoDAO;

	/**
	 * @see HttpServlet#HttpServlet()
	 */
	public PedidoServlet() {
		super();
		// TODO Auto-generated constructor stub
	}

	@Override
    public void init() throws ServletException {
        DAOFactory factory = DAOFactory.getDaoFactory(DAOFactory.MYSQL);
        pedidoDAO = factory.getPedidoDAO();
    }
	
	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse
	 *      response)
	 */
	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		HttpSession session = request.getSession(false);
		if (session == null || session.getAttribute("username") == null) {
			response.sendRedirect("login.jsp");
			return;
		}

		List<Plato> listaPlatos = pedidoDAO.listarCartaDisponible();
		List<Mesa> listaMesas = pedidoDAO.listarMesasParaPedido();

		request.setAttribute("listaPlatos", listaPlatos);
		request.setAttribute("listaMesas", listaMesas);
		request.getRequestDispatcher("pedido.jsp").forward(request, response);
	}

	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse
	 *      response)
	 */
	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		request.setCharacterEncoding("UTF-8");
		response.setContentType("application/json; charset=UTF-8");
		PrintWriter out = response.getWriter();

		HttpSession session = request.getSession(false);
		if (session == null || session.getAttribute("username") == null) {
			out.print("{\"ok\":false,\"mensaje\":\"Sesión expirada. Vuelve a iniciar sesión.\"}");
			return;
		}

		try {
			String username = (String) session.getAttribute("username");
			int idEmpleado = pedidoDAO.obtenerIdEmpleadoPorUsername(username);

			if (idEmpleado <= 0) {
				out.print("{\"ok\":false,\"mensaje\":\"No se encontró el empleado activo en la base de datos.\"}");
				return;
			}

			String accion = request.getParameter("accion");
			int idMesa = Integer.parseInt(request.getParameter("idMesa"));

			String[] idsPlato = request.getParameterValues("idPlato");
			String[] cantidades = request.getParameterValues("cantidad");
			String[] precios = request.getParameterValues("precio");

			if (idsPlato == null || idsPlato.length == 0) {
				out.print("{\"ok\":false,\"mensaje\":\"Agrega al menos un plato antes de continuar.\"}");
				return;
			}

			List<DetallePedido> detalles = new ArrayList<>();
			double total = 0.0;

			for (int i = 0; i < idsPlato.length; i++) {
				int idPlato = Integer.parseInt(idsPlato[i]);
				int cant = Integer.parseInt(cantidades[i]);
				double precio = Double.parseDouble(precios[i]);
				double importe = Math.round((cant * precio) * 100.0) / 100.0;

				DetallePedido det = new DetallePedido();
				det.setIdPlato(idPlato);
				det.setCantidad(cant);
				det.setPrecioUnitario(precio);
				det.setImporte(importe);
				detalles.add(det);

				total += importe;
			}

			total = Math.round(total * 100.0) / 100.0;
			double subtotal = Math.round((total / 1.18) * 100.0) / 100.0;
			double igv = Math.round((total - subtotal) * 100.0) / 100.0;

			Pedido pedido = new Pedido();
			pedido.setIdMesa(idMesa);
			pedido.setIdEmpleado(idEmpleado);
			pedido.setSubtotal(subtotal);
			pedido.setIgv(igv);
			pedido.setTotal(total);
			pedido.setDetalles(detalles);

			if ("cobrar".equalsIgnoreCase(accion)) {
				String tipoComprobante = request.getParameter("tipoComprobante");
				String metodoPago = request.getParameter("metodoPago");

				Comprobante comp = new Comprobante();
				comp.setTipoComprobante(tipoComprobante);
				comp.setMetodoPago(metodoPago);
				comp.setMontoTotal(total);

				String numeroComprobante = pedidoDAO.registrarPedidoYComprobante(pedido, comp);

				if (numeroComprobante != null) {
					out.print("{\"ok\":true,\"mensaje\":\"Pedido cobrado y comprobante emitido correctamente.\","
							+ "\"comprobante\":\"" + numeroComprobante + "\"}");
				} else {
					out.print(
							"{\"ok\":false,\"mensaje\":\"Error en la transacción. Se ejecutó rollback para proteger los datos.\"}");
				}

			} else if ("guardar".equalsIgnoreCase(accion)) {
				int idPedido = pedidoDAO.guardarPedidoEnAtencion(pedido);

				if (idPedido > 0) {
					out.print("{\"ok\":true,\"mensaje\":\"Pedido #" + idPedido + " guardado En Atención.\","
							+ "\"idPedido\":" + idPedido + "}");
				} else {
					out.print("{\"ok\":false,\"mensaje\":\"No se pudo guardar el pedido. Se revirtió la operación.\"}");
				}

			} else {
				out.print("{\"ok\":false,\"mensaje\":\"Acción no reconocida.\"}");
			}

		} catch (Exception e) {
			e.printStackTrace();
			out.print("{\"ok\":false,\"mensaje\":\"Ocurrió un error al procesar el pedido.\"}");
		}
	}

}
