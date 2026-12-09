package interfaces;

import java.util.List;
import entidades.Empleado;
import entidades.Rol;

public interface EmpleadoInterface {
	List<Empleado> listar();

	List<Rol> listarRoles();

	Empleado obtenerPorId(int idEmpleado);

	int registrar(Empleado empleado);

	int actualizar(Empleado empleado);

	int eliminar(int idEmpleado);
}