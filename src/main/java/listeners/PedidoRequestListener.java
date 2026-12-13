package listeners;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.Map;

import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletRequestEvent;
import jakarta.servlet.ServletRequestListener;
import jakarta.servlet.annotation.WebListener;
import jakarta.servlet.http.HttpServletRequest;

@WebListener
public class PedidoRequestListener implements ServletRequestListener {

    private static final DateTimeFormatter FORMATO_HORA = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    public PedidoRequestListener() {
    }

    @Override
    public void requestInitialized(ServletRequestEvent sre) {
        ServletRequest req = sre.getServletRequest();

        try {
            req.setCharacterEncoding("UTF-8");
        } catch (Exception e) {
            e.printStackTrace();
        }

        if (req instanceof HttpServletRequest) {
            HttpServletRequest httpReq = (HttpServletRequest) req;
            String uri = httpReq.getRequestURI();

            if (uri != null && uri.contains("PedidoServlet")) {
                String fechaHora = LocalDateTime.now().format(FORMATO_HORA);

                System.out.println("=========================================");
                System.out.println("[POS-LISTENER] " + fechaHora);
                System.out.println("  Protocolo : " + req.getProtocol());
                System.out.println("  Servidor  : " + req.getServerName() + ":" + req.getServerPort());
                System.out.println("  Petición  : " + httpReq.getMethod() + " " + uri);

                Map<String, String[]> parametros = req.getParameterMap();
                if (parametros.isEmpty()) {
                    System.out.println("  Parámetros: (carga inicial del POS)");
                } else {
                    for (Map.Entry<String, String[]> entry : parametros.entrySet()) {
                        System.out.println("  -> " + entry.getKey() + " = " + Arrays.toString(entry.getValue()));
                    }
                }
                System.out.println("=========================================");
            }
        }
    }

    @Override
    public void requestDestroyed(ServletRequestEvent sre) {
        ServletRequest req = sre.getServletRequest();
        if (req instanceof HttpServletRequest) {
            String uri = ((HttpServletRequest) req).getRequestURI();
            if (uri != null && uri.contains("PedidoServlet")) {
                System.out.println("[POS-LISTENER] Petición finalizada: " + uri);
            }
        }
    }
}