package modelos;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import database.MysqlConexion;
import entidades.Usuario;
import interfaces.LoginInterface;

public class LoginModel implements LoginInterface {

	@Override
	public Usuario verificarLogin(String username, String clave) {

		Usuario usuario = null; 
		PreparedStatement pmst = null; 
		Connection cn = null;
		ResultSet rs = null; 
		
		try {
			cn = MysqlConexion.getConexion();
			String mysql = "SELECT e.employee_id, e.username, e.first_name, e.last_name, r.name AS role_name "
					+ "FROM employees AS e "
					+ "INNER JOIN roles AS r ON e.role_id = r.role_id "
					+ "WHERE e.username = ? AND e.password = ? AND e.status = 'Activo'";
			
			pmst = cn.prepareStatement(mysql);
			pmst.setString(1, username);
			pmst.setString(2, clave);
			
			rs = pmst.executeQuery();
			
			if(rs.next()) {
				usuario = new Usuario();
				usuario.setId(rs.getInt("employee_id"));
				usuario.setNombre(rs.getString("first_name"));
				usuario.setApellidos(rs.getString("last_name"));
				usuario.setUsername(rs.getString("username"));
				usuario.setRolname(rs.getString("role_name"));
			}
			
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null) rs.close();
				if (pmst != null) pmst.close();
				if (cn != null) cn.close();
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
		
		return usuario;
	}

}