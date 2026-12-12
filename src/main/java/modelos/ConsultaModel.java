package modelos;

import java.util.ArrayList;
import java.util.List;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.math.BigDecimal;

import database.MysqlConexion;
import entidades.Categoria;
import entidades.Empleado;
import entidades.Plato;
import interfaces.ConsultaInterface;

public class ConsultaModel implements ConsultaInterface {

	@Override
	public List<Categoria> listarCategorias() {
		List<Categoria> categorias = new ArrayList<>();
		try (Connection conexion = conexion();
				PreparedStatement consulta = conexion.prepareStatement(
						"SELECT category_id, name FROM categories ORDER BY name");
				ResultSet filas = consulta.executeQuery()) {
			while (filas.next()) {
				categorias.add(new Categoria(filas.getInt("category_id"), filas.getString("name")));
			}
		} catch (SQLException e) {
			throw new IllegalStateException("No se pudieron consultar las categorías.", e);
		}
		return categorias;
	}

	@Override
	public List<Plato> consultarPlatosPorCategoria(Integer idCategoria, String estado, Double precioMin,
			Double precioMax) {
		String sql = """
				SELECT d.dish_id, d.code, d.name, d.category_id, d.price, d.status, c.name AS category_name
				FROM dishes d INNER JOIN categories c ON c.category_id = d.category_id
				WHERE (? IS NULL OR d.category_id = ?) AND (? IS NULL OR d.status = ?)
				  AND (? IS NULL OR d.price >= ?) AND (? IS NULL OR d.price <= ?)
				ORDER BY c.name, d.name, d.dish_id
				""";
		List<Plato> platos = new ArrayList<>();
		try (Connection conexion = conexion(); PreparedStatement consulta = conexion.prepareStatement(sql)) {
			consulta.setObject(1, idCategoria, Types.INTEGER);
			consulta.setObject(2, idCategoria, Types.INTEGER);
			consulta.setString(3, estado);
			consulta.setString(4, estado);
			BigDecimal minimo = precioMin == null ? null : BigDecimal.valueOf(precioMin);
			BigDecimal maximo = precioMax == null ? null : BigDecimal.valueOf(precioMax);
			consulta.setBigDecimal(5, minimo);
			consulta.setBigDecimal(6, minimo);
			consulta.setBigDecimal(7, maximo);
			consulta.setBigDecimal(8, maximo);
			try (ResultSet filas = consulta.executeQuery()) {
				while (filas.next()) {
					Plato plato = new Plato();
					plato.setIdPlato(filas.getInt("dish_id"));
					plato.setCodigo(filas.getString("code"));
					plato.setNombre(filas.getString("name"));
					plato.setIdCategoria(filas.getInt("category_id"));
					plato.setNombreCategoria(filas.getString("category_name"));
					plato.setPrecio(filas.getDouble("price"));
					plato.setEstado(filas.getString("status"));
					platos.add(plato);
				}
			}
		} catch (SQLException e) {
			throw new IllegalStateException("No se pudieron consultar los platos.", e);
		}
		return platos;
	}

	@Override
	public List<Empleado> consultarEmpleadosPorTurno(String turno, Integer idRol) {
		return new EmpleadoModel().listarPorTurno(turno, idRol);
	}

	private Connection conexion() {
		Connection conexion = MysqlConexion.getConexion();
		if (conexion == null) {
			throw new IllegalStateException("No se pudo conectar con la base de datos.");
		}
		return conexion;
	}
}
