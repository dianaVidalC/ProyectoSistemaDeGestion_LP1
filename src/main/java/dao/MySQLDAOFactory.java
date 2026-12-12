package dao;

import interfaces.ConsultaInterface;
import interfaces.EmpleadoInterface;
import interfaces.LoginInterface;
import interfaces.MesaInterface;
import interfaces.PedidoInterface;
import interfaces.PlatoInterface;
import interfaces.ReporteInterface;
import modelos.ConsultaModel;
import modelos.EmpleadoModel;
import modelos.LoginModel;
import modelos.MesaModel;
import modelos.PedidoModel;
import modelos.PlatoModel;
import modelos.ReporteModel;

public class MySQLDAOFactory extends DAOFactory {

	@Override
	public LoginInterface getLogin() {
		return new LoginModel();
	}

	@Override
	public PlatoInterface getPlatoDAO() {
		return new PlatoModel();
	}

	@Override
	public MesaInterface getMesaDAO() {
		return new MesaModel();
	}

	@Override
	public EmpleadoInterface getEmpleadoDAO() {
		return new EmpleadoModel();
	}

	@Override
	public ConsultaInterface getConsultaDAO() {
		return new ConsultaModel();
	}

	@Override
	public PedidoInterface getPedidoDAO() {
		return new PedidoModel();
	}

	@Override
	public ReporteInterface getReporteDAO() {
		return new ReporteModel();
	}

}