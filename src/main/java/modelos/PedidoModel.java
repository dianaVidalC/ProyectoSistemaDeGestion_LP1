package modelos;

import java.util.ArrayList;
import java.util.List;
import entidades.Comprobante;
import entidades.Mesa;
import entidades.Pedido;
import entidades.Plato;
import interfaces.PedidoInterface;

public class PedidoModel implements PedidoInterface {

	@Override
	public List<Plato> listarCartaDisponible() {
		return new ArrayList<>();
	}

	@Override
	public List<Mesa> listarMesasParaPedido() {
		return new ArrayList<>();
	}

	@Override
	public String registrarPedidoYComprobante(Pedido pedido, Comprobante comprobante) {
		return null;
	}

	@Override
	public int guardarPedidoEnAtencion(Pedido pedido) {
		return 0;
	}
}