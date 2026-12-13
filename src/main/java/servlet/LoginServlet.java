package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

import dao.DAOFactory;
import entidades.Usuario;
import interfaces.LoginInterface;

/**
 * Servlet implementation class LoginServlet
 */
@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public LoginServlet() {
        super();
    }

	/**
	 * Si alguien entra escribiendo /LoginServlet en la URL, lo mandamos al login.
	 */
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		response.sendRedirect("login.jsp");
	}

	/**
	 * Recibe los datos del formulario (usuario y password) y valida contra la BD.
	 */
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		
		request.setCharacterEncoding("UTF-8");
		
		String username = request.getParameter("usuario");
		String password = request.getParameter("password");
		
		if (username != null) username = username.trim();

		DAOFactory dao = DAOFactory.getDaoFactory(DAOFactory.MYSQL);
		LoginInterface loginInterface = dao.getLogin();
		
		Usuario usuario = loginInterface.verificarLogin(username, password);
		
		if(usuario != null) {
			
			HttpSession session = request.getSession();
			
			session.setAttribute("name", usuario.getNombre());
			session.setAttribute("lastname", usuario.getApellidos());
			session.setAttribute("rol", usuario.getRolname());
			session.setAttribute("username", usuario.getUsername());
			session.setMaxInactiveInterval(1800);
			
			request.getRequestDispatcher("home.jsp").forward(request, response);
		} else {
			request.setAttribute("mensaje", "Verifique sus credenciales");
			request.getRequestDispatcher("login.jsp").forward(request, response);
		}
		
	}

}
