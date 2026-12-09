package modelos;

import java.util.ArrayList;
import java.util.List;
import entidades.Mesa;
import interfaces.MesaInterface;

public class MesaModel implements MesaInterface {

	@Override
	public List<Mesa> listar() {
		return new ArrayList<>();
	}

	@Override
	public Mesa obtenerPorId(int idMesa) {
		return null;
	}

	@Override
	public int registrar(Mesa mesa) {
		return 0;
	}

	@Override
	public int actualizar(Mesa mesa) {
		return 0;
	}

	@Override
	public int eliminar(int idMesa) {
		return 0;
	}
}