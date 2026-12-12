package modelos;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import database.MysqlConexion;
import entidades.Categoria;
import entidades.Plato;
import interfaces.PlatoInterface;

public class PlatoModel implements PlatoInterface {

	private static final String PLATOS = """
			SELECT d.dish_id, d.code, d.name, d.category_id,
			       d.price, d.image_url, d.status, c.name AS category_name
			FROM dishes d
			INNER JOIN categories c ON d.category_id = c.category_id
			""";

	@Override
	public List<Plato> listar() {
		return consultar(PLATOS + " ORDER BY d.dish_id", null);
	}

	@Override
	public List<Plato> listarDisponibles() {
		return consultar(PLATOS + " WHERE d.status = 'Disponible' ORDER BY d.dish_id", null);
	}

	@Override
	public List<Categoria> listarCategorias() {
		List<Categoria> categorias = new ArrayList<>();

		try (Connection conexion = conexion();
				PreparedStatement consulta = conexion
						.prepareStatement("SELECT category_id, name FROM categories ORDER BY name");
				ResultSet filas = consulta.executeQuery()) {
			while (filas.next()) {
				categorias.add(new Categoria(filas.getInt("category_id"), filas.getString("name")));
			}
		} catch (SQLException e) {
			throw new IllegalStateException("No se pudieron listar las categorías.", e);
		}

		return categorias;
	}

	@Override
	public Plato obtenerPorId(int idPlato) {
		List<Plato> platos = consultar(PLATOS + " WHERE d.dish_id = ?", idPlato);
		return platos.isEmpty() ? null : platos.get(0);
	}

	@Override
	public int registrar(Plato plato) {
		return guardar(plato, """
				INSERT INTO dishes (code, name, category_id, price, image_url, status)
				VALUES (?, ?, ?, ?, ?, ?)
				""", false);
	}

	@Override
	public int actualizar(Plato plato) {
		return guardar(plato, """
				UPDATE dishes
				SET code = ?, name = ?, category_id = ?, price = ?,
				    image_url = COALESCE(?, image_url), status = ?
				WHERE dish_id = ?
				""", true);
	}

	@Override
	public int eliminar(int idPlato) {
		try (Connection conexion = conexion();
				PreparedStatement consulta = conexion.prepareStatement("DELETE FROM dishes WHERE dish_id = ?")) {
			consulta.setInt(1, idPlato);
			return consulta.executeUpdate();
		} catch (SQLException e) {
			if (e.getErrorCode() == 1451) {
				throw new IllegalArgumentException("No se puede eliminar el plato porque está asociado a pedidos.", e);
			}
			throw new IllegalStateException("No se pudo eliminar el plato.", e);
		}
	}

	private List<Plato> consultar(String sql, Integer idPlato) {
		List<Plato> platos = new ArrayList<>();

		try (Connection conexion = conexion(); PreparedStatement consulta = conexion.prepareStatement(sql)) {
			if (idPlato != null) {
				consulta.setInt(1, idPlato);
			}

			try (ResultSet filas = consulta.executeQuery()) {
				while (filas.next()) {
					Plato plato = new Plato();
					plato.setIdPlato(filas.getInt("dish_id"));
					plato.setCodigo(filas.getString("code"));
					plato.setNombre(filas.getString("name"));
					plato.setIdCategoria(filas.getInt("category_id"));
					plato.setPrecio(filas.getDouble("price"));
					plato.setImagenUrl(filas.getString("image_url"));
					plato.setEstado(filas.getString("status"));
					plato.setNombreCategoria(filas.getString("category_name"));
					platos.add(plato);
				}
			}
		} catch (SQLException e) {
			throw new IllegalStateException("No se pudieron consultar los platos.", e);
		}

		return platos;
	}

	private int guardar(Plato plato, String sql, boolean actualizar) {
		try (Connection conexion = conexion(); PreparedStatement consulta = conexion.prepareStatement(sql)) {
			String imagen = plato.getImagenUrl();

			if (imagen == null || imagen.isBlank()) {
				imagen = actualizar ? null : "default_dish.jpg";
			}

			consulta.setString(1, plato.getCodigo());
			consulta.setString(2, plato.getNombre());
			consulta.setInt(3, plato.getIdCategoria());
			consulta.setDouble(4, plato.getPrecio());
			consulta.setString(5, imagen);
			consulta.setString(6, plato.getEstado());

			if (actualizar) {
				consulta.setInt(7, plato.getIdPlato());
			}

			return consulta.executeUpdate();
		} catch (SQLException e) {
			if (e.getErrorCode() == 1062) {
				throw new IllegalArgumentException("El código del plato ya está registrado.", e);
			}
			if (e.getErrorCode() == 1452) {
				throw new IllegalArgumentException("La categoría seleccionada no existe.", e);
			}
			throw new IllegalStateException("No se pudo guardar el plato.", e);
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