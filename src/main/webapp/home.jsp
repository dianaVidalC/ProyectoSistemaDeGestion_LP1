<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String nombre = java.util.Objects.toString(session.getAttribute("name"), "")
            .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    String rol = java.util.Objects.toString(session.getAttribute("rol"), "");
    boolean administrador = "Administrador".equalsIgnoreCase(rol);
    boolean cajero = "Cajero".equalsIgnoreCase(rol);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inicio | La Mesa</title>
    <jsp:include page="/includes/topbar.jsp">
        <jsp:param name="soloRecursos" value="true" />
    </jsp:include>
</head>
<body class="mesa-pagina bg-surface text-on-surface font-body antialiased">
  <div class="mesa-marco min-h-screen flex flex-col lg:flex-row">
    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activePage" value="home" />
    </jsp:include>
    <div class="flex-1 flex flex-col min-w-0">
      <jsp:include page="/includes/topbar.jsp">
          <jsp:param name="soloRecursos" value="false" />
          <jsp:param name="pageTitle" value="Panel Principal" />
      </jsp:include>
      <main class="flex-1 p-6 flex flex-col gap-5">
        <div class="flex flex-col gap-1">
          <h2 class="font-headline text-headline-lg">Bienvenido, <%= nombre %></h2>
          <p class="text-body-md text-on-surface-variant">Selecciona un módulo para comenzar a trabajar en el sistema.</p>
        </div>
        <div class="grid gap-4 md:grid-cols-2 xl:grid-cols-3">
          <section class="bg-surface-card rounded-md border border-outline shadow-sm p-4 flex flex-col gap-4">
            <h2 class="font-title text-title-md flex items-center gap-3">
              <span class="material-symbols-outlined rounded bg-primary-container text-on-primary-container p-2" aria-hidden="true">receipt_long</span>
              Registro de Pedido
            </h2>
            <p class="text-body-md text-on-surface-variant">Toma pedidos por mesa, calcula IGV y genera comprobantes de pago.</p>
            <a href="<%= request.getContextPath() %>/pedido.jsp" class="self-start mt-auto rounded bg-primary text-on-primary hover:bg-primary-hover px-4 py-2 font-label text-label-lg no-underline">Ir al POS</a>
          </section>
          <% if (administrador) { %>
          <section class="bg-surface-card rounded-md border border-outline shadow-sm p-4 flex flex-col gap-4">
            <h2 class="font-title text-title-md flex items-center gap-3">
              <span class="material-symbols-outlined rounded bg-primary-container text-on-primary-container p-2" aria-hidden="true">lunch_dining</span>
              Mantenimiento de Platos
            </h2>
            <p class="text-body-md text-on-surface-variant">Administra la carta, precios, categorías y disponibilidad de platos.</p>
            <a href="<%= request.getContextPath() %>/platos.jsp" class="self-start mt-auto rounded bg-primary text-on-primary hover:bg-primary-hover px-4 py-2 font-label text-label-lg no-underline">Gestionar Platos</a>
          </section>
          <% } %>
          <% if (administrador || cajero) { %>
          <section class="bg-surface-card rounded-md border border-outline shadow-sm p-4 flex flex-col gap-4">
            <h2 class="font-title text-title-md flex items-center gap-3">
              <span class="material-symbols-outlined rounded bg-primary-container text-on-primary-container p-2" aria-hidden="true">bar_chart</span>
              Reportes de Ventas
            </h2>
            <p class="text-body-md text-on-surface-variant">Consulta ingresos por rango de fechas y los platos más vendidos.</p>
            <a href="<%= request.getContextPath() %>/reportes.jsp" class="self-start mt-auto rounded bg-primary text-on-primary hover:bg-primary-hover px-4 py-2 font-label text-label-lg no-underline">Ver Reportes</a>
          </section>
          <% } %>
        </div>
      </main>
    </div>
  </div>
</body>
</html>
