package interfaces;

import entidades.Usuario;

public interface LoginInterface {

	public Usuario verificarLogin(String username, String clave);
	
}