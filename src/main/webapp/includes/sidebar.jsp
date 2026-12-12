<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%!
    private String textoMenu(String valor) {
        return valor.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }

    private String enlaceMenu(String activa, String pagina) {
        return "flex items-center gap-3 px-3 py-2.5 rounded transition-colors duration-state-change ease-state-change "
                + (pagina.equals(activa) ? "bg-primary text-on-primary" : "text-on-sidebar hover:bg-sidebar-hover");
    }

    private String paginaActual(String activa, String pagina) {
        return pagina.equals(activa) ? " aria-current=\"page\"" : "";
    }
%>
<% if (request.getAttribute("mesaEstilosCargados") == null) { %>
    <jsp:include page="/includes/topbar.jsp">
        <jsp:param name="soloRecursos" value="true" />
        <jsp:param name="modoLegacy" value="true" />
    </jsp:include>
<% }
	String activa = request.getParameter("activePage");
	if ("home".equals(activa) || "pos".equals(activa)) {
	    activa = "pedido";
	}
	String rutaInicio = application.getResource("/pedido.jsp") != null
	        ? "/pedido.jsp" : "/home.jsp";
    String rolMenu = java.util.Objects.toString(session.getAttribute("rol"), "");
    boolean adminMenu = "Administrador".equalsIgnoreCase(rolMenu);
    boolean cajeroMenu = "Cajero".equalsIgnoreCase(rolMenu);
%>
<aside class="mesa-sidebar w-full lg:w-64 lg:shrink-0 bg-sidebar text-on-sidebar lg:min-h-screen flex flex-col justify-between border-r border-outline">
      <div class="flex flex-col">
        <div class="px-5 py-5 border-b border-sidebar-hover flex items-center gap-3">
          <div class="w-10 h-10 rounded bg-primary text-on-primary flex items-center justify-center shrink-0">
            <span class="material-symbols-outlined text-[22px]" aria-hidden="true">restaurant_menu</span>
          </div>
          <div class="flex flex-col">
            <span class="font-headline text-headline-md text-on-sidebar" data-design-text-token="headline-md">La Mesa</span>
            <span class="font-body text-body-sm text-sidebar-muted" data-design-text-token="body-sm">Restaurante &amp; Caja</span>
          </div>
        </div>

        <div class="px-5 pt-4 pb-2">
          <!-- COMPONENT: badge-status -->
          <span data-component-id="badge-status" data-component-type="badge" data-component-variant="status" role="status" class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-secondary text-on-secondary">
            <span class="material-symbols-outlined text-[16px]" aria-hidden="true">badge</span>
            <span class="font-label text-label-md" data-design-text-token="label-md"><%= textoMenu(rolMenu) %></span>
          </span>
        </div>

        <nav aria-label="Menú principal" class="px-3 py-3 flex flex-col gap-1">
		<a href="<%= request.getContextPath() + rutaInicio %>"
		   class="<%= enlaceMenu(activa, "pedido") %>"<%= paginaActual(activa, "pedido") %>>
		    <span class="material-symbols-outlined text-[20px]" aria-hidden="true">receipt_long</span>
		    <span class="font-body text-body-md">Inicio / Pedidos</span>
		</a>
          <% if (adminMenu) { %>
          <a href="<%= request.getContextPath() %>/mesas.jsp" class="<%= enlaceMenu(activa, "mesas") %>"<%= paginaActual(activa, "mesas") %>>
            <span class="material-symbols-outlined text-[20px] text-sidebar-muted" aria-hidden="true">table_restaurant</span>
            <span class="font-body text-body-md" data-design-text-token="body-md">Mesas</span>
          </a>
          <a href="<%= request.getContextPath() %>/platos.jsp" class="<%= enlaceMenu(activa, "platos") %>"<%= paginaActual(activa, "platos") %>>
            <span class="material-symbols-outlined text-[20px] text-sidebar-muted" aria-hidden="true">lunch_dining</span>
            <span class="font-body text-body-md" data-design-text-token="body-md">Mantenimiento de Platos</span>
          </a>
          <a href="<%= request.getContextPath() %>/empleados.jsp" class="<%= enlaceMenu(activa, "empleados") %>"<%= paginaActual(activa, "empleados") %>>
            <span class="material-symbols-outlined text-[20px]" aria-hidden="true">group</span>
            <span class="font-label text-label-lg" data-design-text-token="label-lg">Empleados</span>
          </a>
          <% } %>
          <a href="<%= request.getContextPath() %>/consultas.jsp" class="<%= enlaceMenu(activa, "consultas") %>"<%= paginaActual(activa, "consultas") %>>
            <span class="material-symbols-outlined text-[20px] text-sidebar-muted" aria-hidden="true">manage_search</span>
            <span class="font-body text-body-md" data-design-text-token="body-md">Consultas</span>
          </a>
          <% if (adminMenu || cajeroMenu) { %>
          <a href="<%= request.getContextPath() %>/reportes.jsp" class="<%= enlaceMenu(activa, "reportes") %>"<%= paginaActual(activa, "reportes") %>>
            <span class="material-symbols-outlined text-[20px] text-sidebar-muted" aria-hidden="true">bar_chart</span>
            <span class="font-body text-body-md" data-design-text-token="body-md">Reportes</span>
          </a>
          <% } %>
        </nav>
      </div>

      <div class="px-3 py-4 border-t border-sidebar-hover">
        <a href="<%= request.getContextPath() %>/LogoutServlet" class="flex items-center gap-3 px-3 py-2.5 rounded text-sidebar-muted hover:bg-sidebar-hover hover:text-on-sidebar transition-colors duration-state-change ease-state-change">
          <span class="material-symbols-outlined text-[20px]" aria-hidden="true">logout</span>
          <span class="font-body text-body-md" data-design-text-token="body-md">Cerrar sesión</span>
        </a>
      </div>
    </aside>
