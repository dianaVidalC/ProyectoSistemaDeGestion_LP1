<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String activePage = request.getParameter("activePage");
    if (activePage == null) activePage = "";
    String rol = (String) session.getAttribute("rol");
    if (rol == null) rol = "";
%>

<aside class="d-flex flex-column flex-shrink-0 p-3 text-bg-dark" style="width: 250px; min-height: 100vh;">
    <a href="home.jsp" class="d-flex align-items-center mb-3 mb-md-0 me-md-auto text-white text-decoration-none">
        <i class="bi bi-shop fs-4 me-2 text-warning"></i>
        <span class="fs-5 fw-bold">La Mesa</span>
    </a>
    <hr>
    <ul class="nav nav-pills flex-column mb-auto gap-1">
        <li class="nav-item">
            <a href="home.jsp" class="nav-link <%= "home".equals(activePage) ? "active bg-warning text-dark fw-semibold" : "text-white" %>">
                <i class="bi bi-house-door me-2"></i> Inicio
            </a>
        </li>

        <li>
            <a href="pos.jsp" class="nav-link <%= "pos".equals(activePage) ? "active bg-warning text-dark fw-semibold" : "text-white" %>">
                <i class="bi bi-receipt me-2"></i> Registro de Pedido (POS)
            </a>
        </li>

        <% if ("Administrador".equalsIgnoreCase(rol)) { %>
        <li>
            <a href="platos.jsp" class="nav-link <%= "platos".equals(activePage) ? "active bg-warning text-dark fw-semibold" : "text-white" %>">
                <i class="bi bi-egg-fried me-2"></i> Mantenimiento de Platos
            </a>
        </li>
        <li>
            <a href="empleados.jsp" class="nav-link <%= "empleados".equals(activePage) ? "active bg-warning text-dark fw-semibold" : "text-white" %>">
                <i class="bi bi-people me-2"></i> Empleados
            </a>
        </li>
        <% } %>

        <% if ("Administrador".equalsIgnoreCase(rol) || "Cajero".equalsIgnoreCase(rol)) { %>
        <li>
            <a href="reportes.jsp" class="nav-link <%= "reportes".equals(activePage) ? "active bg-warning text-dark fw-semibold" : "text-white" %>">
                <i class="bi bi-bar-chart-line me-2"></i> Reportes de Ventas
            </a>
        </li>
        <% } %>
    </ul>
    <hr>
    <a href="LogoutServlet" class="btn btn-outline-light btn-sm w-100">
        <i class="bi bi-box-arrow-left me-1"></i> Cerrar sesión
    </a>
</aside>