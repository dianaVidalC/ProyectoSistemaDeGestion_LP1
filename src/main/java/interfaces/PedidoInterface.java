package interfaces;

import java.util.List;
import entidades.Comprobante;
import entidades.Mesa;
import entidades.Pedido;
import entidades.Plato;

public interface PedidoInterface {
	List<Plato> listarCartaDisponible();

	List<Mesa> listarMesasParaPedido();

	String registrarPedidoYComprobante(Pedido pedido, Comprobante comprobante);

	int guardarPedidoEnAtencion(Pedido pedido);
	
	int obtenerIdEmpleadoPorUsername(String username);
}