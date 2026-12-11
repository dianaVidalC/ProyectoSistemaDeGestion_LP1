package dao;

import interfaces.LoginInterface;
import interfaces.ReportesInterface;
import modelos.LoginModel;
import modelos.ReportesModel;

public class MySQLDAOFactory extends DAOFactory {

	@Override
	public LoginInterface getLogin() {
		return new LoginModel();
	}

	@Override
	public ReportesInterface getReportes() {
		return new ReportesModel();
	}
}