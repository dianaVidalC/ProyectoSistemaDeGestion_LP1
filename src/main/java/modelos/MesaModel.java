package modelos;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import database.MysqlConexion;
import entidades.Mesa;
import interfaces.MesaInterface;

public class MesaModel implements MesaInterface {

	private static final String MESAS = """
			SELECT table_id, table_number, capacity, status
			FROM dining_tables
			""";

	@Override
	public List<Mesa> listar() {
		return consultar(MESAS + " ORDER BY table_id", null);
	}

	@Override
	public Mesa obtenerPorId(int idMesa) {
		List<Mesa> mesas = consultar(MESAS + " WHERE table_id = ?", idMesa);
		return mesas.isEmpty() ? null : mesas.get(0);
	}

	@Override
	public int registrar(Mesa mesa) {
		return guardar(mesa, """
				INSERT INTO dining_tables (table_number, capacity, status)
				VALUES (?, ?, ?)
				""", false);
	}

	@Override
	public int actualizar(Mesa mesa) {
		return guardar(mesa, """
				UPDATE dining_tables
				SET table_number = ?, capacity = ?, status = ?
				WHERE table_id = ?
				""", true);
	}

	@Override
	public int eliminar(int idMesa) {
		try (Connection conexion = conexion();
				PreparedStatement consulta = conexion
						.prepareStatement("DELETE FROM dining_tables WHERE table_id = ?")) {

			consulta.setInt(1, idMesa);
			return consulta.executeUpdate();

		} catch (SQLException e) {
			if (e.getErrorCode() == 1451) {
				throw new IllegalArgumentException("No se puede eliminar la mesa porque está asociada a pedidos.", e);
			}
			throw new IllegalStateException("No se pudo eliminar la mesa.", e);
		}
	}

	private List<Mesa> consultar(String sql, Integer idMesa) {
		List<Mesa> mesas = new ArrayList<>();

		try (Connection conexion = conexion(); PreparedStatement consulta = conexion.prepareStatement(sql)) {

			if (idMesa != null) {
				consulta.setInt(1, idMesa);
			}

			try (ResultSet filas = consulta.executeQuery()) {
				while (filas.next()) {
					Mesa mesa = new Mesa();
					mesa.setIdMesa(filas.getInt("table_id"));
					mesa.setNumeroMesa(filas.getString("table_number"));
					mesa.setCapacidad(filas.getInt("capacity"));
					mesa.setEstado(filas.getString("status"));
					mesas.add(mesa);
				}
			}

		} catch (SQLException e) {
			throw new IllegalStateException("No se pudieron consultar las mesas.", e);
		}

		return mesas;
	}

	private int guardar(Mesa mesa, String sql, boolean actualizar) {
		try (Connection conexion = conexion(); PreparedStatement consulta = conexion.prepareStatement(sql)) {

			consulta.setString(1, mesa.getNumeroMesa());
			consulta.setInt(2, mesa.getCapacidad());
			consulta.setString(3, mesa.getEstado());

			if (actualizar) {
				consulta.setInt(4, mesa.getIdMesa());
			}

			return consulta.executeUpdate();

		} catch (SQLException e) {
			if (e.getErrorCode() == 1062) {
				throw new IllegalArgumentException("El número de mesa ya está registrado.", e);
			}
			throw new IllegalStateException("No se pudo guardar la mesa.", e);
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
