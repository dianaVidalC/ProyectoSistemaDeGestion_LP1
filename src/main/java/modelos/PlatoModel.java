package modelos;

import java.util.ArrayList;
import java.util.List;
import entidades.Categoria;
import entidades.Plato;
import interfaces.PlatoInterface;

public class PlatoModel implements PlatoInterface {

	@Override
	public List<Plato> listar() {
		return new ArrayList<>();
	}

	@Override
	public List<Plato> listarDisponibles() {
		return new ArrayList<>();
	}

	@Override
	public List<Categoria> listarCategorias() {
		return new ArrayList<>();
	}

	@Override
	public Plato obtenerPorId(int idPlato) {
		return null;
	}

	@Override
	public int registrar(Plato plato) {
		return 0;
	}

	@Override
	public int actualizar(Plato plato) {
		return 0;
	}

	@Override
	public int eliminar(int idPlato) {
		return 0;
	}
}