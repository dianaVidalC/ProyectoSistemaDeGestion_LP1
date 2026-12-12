package interfaces;

import java.util.List;
import entidades.Categoria;
import entidades.Empleado;
import entidades.Plato;

public interface ConsultaInterface {
	List<Categoria> listarCategorias();
	List<Plato> consultarPlatosPorCategoria(Integer idCategoria, String estado, Double precioMin, Double precioMax);

	List<Empleado> consultarEmpleadosPorTurno(String turno, Integer idRol);
}
