package modelos;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

import database.MysqlConexion;
import entidades.Empleado;
import entidades.Rol;
import interfaces.EmpleadoInterface;

public class EmpleadoModel implements EmpleadoInterface {
	private static final String EMPLEADOS = """
			SELECT e.employee_id, e.dni, e.first_name, e.last_name,
			       e.username, e.shift, e.role_id, e.status, r.name AS role_name
			FROM employees e
			INNER JOIN roles r ON r.role_id = e.role_id
			WHERE (? IS NULL OR e.employee_id = ?)
			  AND (? IS NULL OR e.shift = ?)
			  AND (? IS NULL OR e.role_id = ?)
			ORDER BY e.last_name, e.first_name, e.employee_id
			""";

	@Override
	public List<Empleado> listar() {
		return consultar(null, null, null);
	}

	List<Empleado> listarPorTurno(String turno, Integer idRol) {
		return consultar(null, turno, idRol);
	}

	private List<Empleado> consultar(Integer idEmpleado, String turno, Integer idRol) {
		List<Empleado> empleados = new ArrayList<>();

		try (Connection conexion = conexion();
				PreparedStatement consulta = conexion.prepareStatement(EMPLEADOS)) {
			consulta.setObject(1, idEmpleado, Types.INTEGER);
			consulta.setObject(2, idEmpleado, Types.INTEGER);
			consulta.setString(3, turno);
			consulta.setString(4, turno);
			consulta.setObject(5, idRol, Types.INTEGER);
			consulta.setObject(6, idRol, Types.INTEGER);
			try (ResultSet filas = consulta.executeQuery()) {
				while (filas.next()) {
					Empleado empleado = new Empleado();
					empleado.setIdEmpleado(filas.getInt("employee_id"));
					empleado.setDni(filas.getString("dni"));
					empleado.setNombres(filas.getString("first_name"));
					empleado.setApellidos(filas.getString("last_name"));
					empleado.setUsuario(filas.getString("username"));
					empleado.setTurno(filas.getString("shift"));
					empleado.setIdRol(filas.getInt("role_id"));
					empleado.setNombreRol(filas.getString("role_name"));
					empleado.setEstado(filas.getString("status"));
					empleados.add(empleado);
				}
			}
		} catch (SQLException e) {
			throw new IllegalStateException("No se pudo consultar el listado de empleados.", e);
		}

		return empleados;
	}

	@Override
	public List<Rol> listarRoles() {
		List<Rol> roles = new ArrayList<>();
		try (Connection conexion = conexion();
				PreparedStatement consulta = conexion.prepareStatement("SELECT role_id, name FROM roles ORDER BY name");
				ResultSet filas = consulta.executeQuery()) {
			while (filas.next()) {
				roles.add(new Rol(filas.getInt("role_id"), filas.getString("name")));
			}
		} catch (SQLException e) {
			throw new IllegalStateException("No se pudieron consultar los roles.", e);
		}
		return roles;
	}

	@Override
	public Empleado obtenerPorId(int idEmpleado) {
		List<Empleado> empleados = consultar(idEmpleado, null, null);
		return empleados.isEmpty() ? null : empleados.getFirst();
	}

	@Override
	public int registrar(Empleado empleado) {
		return guardar(empleado, """
				INSERT INTO employees (dni, first_name, last_name, username, shift, role_id, status, password)
				VALUES (?, ?, ?, ?, ?, ?, ?, ?)
				""");
	}

	@Override
	public int actualizar(Empleado empleado) {
		return guardar(empleado, """
				UPDATE employees
				SET dni = ?, first_name = ?, last_name = ?, username = ?, shift = ?,
				    role_id = ?, status = ?, password = COALESCE(?, password)
				WHERE employee_id = ?
				""");
	}

	@Override
	public int eliminar(int idEmpleado) {
		try (Connection conexion = conexion();
				PreparedStatement consulta = conexion.prepareStatement(
						"UPDATE employees SET status = 'Inactivo' WHERE employee_id = ? AND status = 'Activo'")) {
			consulta.setInt(1, idEmpleado);
			return consulta.executeUpdate();
		} catch (SQLException e) {
			throw new IllegalStateException("No se pudo desactivar el empleado.", e);
		}
	}

	private int guardar(Empleado empleado, String sql) {
		try (Connection conexion = conexion();
				PreparedStatement consulta = conexion.prepareStatement(sql)) {
			consulta.setString(1, empleado.getDni());
			consulta.setString(2, empleado.getNombres());
			consulta.setString(3, empleado.getApellidos());
			consulta.setString(4, empleado.getUsuario());
			consulta.setString(5, empleado.getTurno());
			consulta.setInt(6, empleado.getIdRol());
			consulta.setString(7, empleado.getEstado());
			consulta.setString(8, empleado.getClave());
			if (empleado.getIdEmpleado() > 0) {
				consulta.setInt(9, empleado.getIdEmpleado());
			}
			return consulta.executeUpdate();
		} catch (SQLException e) {
			if (e.getErrorCode() == 1062) {
				throw new IllegalArgumentException("El DNI o el usuario ya está registrado.", e);
			}
			throw new IllegalStateException("No se pudo guardar el empleado.", e);
		}
	}

	private Connection conexion() {
		Connection conexion = MysqlConexion.getConexion();
		if (conexion == null) {
			throw new IllegalStateException("No se pudo conectar con la base de datos.");
		}
		return conexion;
	}
}
