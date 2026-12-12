package interfaces;

import java.util.List;
import entidades.Mesa;

public interface MesaInterface {
	List<Mesa> listar();

	Mesa obtenerPorId(int idMesa);

	int registrar(Mesa mesa);

	int actualizar(Mesa mesa);

	int eliminar(int idMesa);
}