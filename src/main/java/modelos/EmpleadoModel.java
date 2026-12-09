package modelos;

import java.util.ArrayList;
import java.util.List;
import entidades.Empleado;
import entidades.Rol;
import interfaces.EmpleadoInterface;

public class EmpleadoModel implements EmpleadoInterface {

	@Override
	public List<Empleado> listar() {
		return new ArrayList<>();
	}

	@Override
	public List<Rol> listarRoles() {
		return new ArrayList<>();
	}

	@Override
	public Empleado obtenerPorId(int idEmpleado) {
		return null;
	}

	@Override
	public int registrar(Empleado empleado) {
		return 0;
	}

	@Override
	public int actualizar(Empleado empleado) {
		return 0;
	}

	@Override
	public int eliminar(int idEmpleado) {
		return 0;
	}
}