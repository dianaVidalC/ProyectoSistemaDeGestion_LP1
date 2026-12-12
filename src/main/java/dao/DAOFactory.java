package dao;

import interfaces.ConsultaInterface;
import interfaces.EmpleadoInterface;
import interfaces.LoginInterface;
import interfaces.MesaInterface;
import interfaces.PedidoInterface;
import interfaces.PlatoInterface;
import interfaces.ReporteInterface;

public abstract class DAOFactory {
	
	public static final int MYSQL = 1;
	public static final int SQLSERVER = 2;
	public static final int ORACLE = 3;
	public static final int AZURE_COSMOS = 4;
	
	public abstract LoginInterface getLogin();
	public abstract PlatoInterface getPlatoDAO();
    public abstract MesaInterface getMesaDAO();
    public abstract EmpleadoInterface getEmpleadoDAO();
    public abstract ConsultaInterface getConsultaDAO();
    public abstract PedidoInterface getPedidoDAO();
    public abstract ReporteInterface getReporteDAO();
	
    public abstract ReportesInterface getReportes();
	
	public static DAOFactory getDaoFactory(int tipo) {
		switch (tipo) {
		case MYSQL: return new MySQLDAOFactory();
		case SQLSERVER: return null;
		case ORACLE: return null;
		case AZURE_COSMOS: return null;
		default: return null;
		}
	}
	

}
