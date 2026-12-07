package dao;

import interfaces.LoginInterface;
import modelos.LoginModel;

public class MySQLDAOFactory extends DAOFactory {

	@Override
	public LoginInterface getLogin() {
		return new LoginModel();
	}

}