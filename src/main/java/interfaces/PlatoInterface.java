package interfaces;

import java.util.List;
import entidades.Categoria;
import entidades.Plato;

public interface PlatoInterface {
	List<Plato> listar();

	List<Plato> listarDisponibles();

	List<Categoria> listarCategorias();

	Plato obtenerPorId(int idPlato);

	int registrar(Plato plato);

	int actualizar(Plato plato);

	int eliminar(int idPlato);
}