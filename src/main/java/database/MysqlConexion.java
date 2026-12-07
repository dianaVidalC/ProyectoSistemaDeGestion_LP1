package database;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class MysqlConexion {

	public static Connection getConexion() {
		
		Connection cn = null; 
		
		try {
			
			Class.forName("com.mysql.cj.jdbc.Driver").getConstructor().newInstance();
			String url = "jdbc:mysql://localhost:3307/la_mesa_db?userSSL=false&useTimezone=true&serverTimeZone=UTC";
			String usr = "root";
			String pws = "";
			cn = DriverManager.getConnection(url, usr, pws);
			
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (Exception e) {
			e.printStackTrace();
		}
		
		return cn;
	}
	
}