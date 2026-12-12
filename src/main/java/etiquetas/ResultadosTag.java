package etiquetas;

import java.io.IOException;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.TagSupport;

public class ResultadosTag extends TagSupport {
	private static final long serialVersionUID = 1L;
	private int cantidad;

	public void setCantidad(int cantidad) {
		this.cantidad = cantidad;
	}

	@Override
	public int doStartTag() throws JspException {
		String mensaje = switch (cantidad) {
		case 0 -> "Sin resultados";
		case 1 -> "1 resultado encontrado";
		default -> cantidad + " resultados encontrados";
		};
		try {
			pageContext.getOut().write("<span class=\"inline-flex items-center px-3 py-1 rounded-full "
					+ "bg-surface-muted text-on-surface font-label text-label-md tabular-nums\">"
					+ mensaje + "</span>");
		} catch (IOException e) {
			throw new JspException("No se pudo mostrar el contador de resultados.", e);
		}
		return SKIP_BODY;
	}
}
