package modelos;

import java.util.ArrayList;
import java.util.List;
import entidades.Empleado;
import entidades.Plato;
import interfaces.ConsultaInterface;

public class ConsultaModel implements ConsultaInterface {

	@Override
	public List<Plato> consultarPlatosPorCategoria(Integer idCategoria, String estado, Double precioMin,
			Double precioMax) {
		return new ArrayList<>();
	}

	@Override
	public List<Empleado> consultarEmpleadosPorTurno(String turno, Integer idRol) {
		return new ArrayList<>();
	}
}