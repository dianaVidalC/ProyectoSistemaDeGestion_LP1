<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*"%>
<%@ page import="java.text.DecimalFormat"%>

<%!
    // Formato monetario
    public String moneda(Object valor) {
        if (valor == null) return "0.00";
        try {
            return new DecimalFormat("#,##0.00")
                .format(Double.parseDouble(valor.toString()));
        } catch (Exception e) {
            return "0.00";
        }
    }

    // Evitar que los datos se interpreten como HTML
    public String escapar(Object valor) {
        if (valor == null) return "";
        return valor.toString()
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }

    public double numero(Object valor) {
        try {
            return Double.parseDouble(valor.toString());
        } catch (Exception e) {
            return 0;
        }
    }
%>

<%
    // VALIDACIÓN DE SESIÓN
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // RECUPERAR INFORMACIÓN DEL SERVLET
    Object ventasDia = request.getAttribute("ventasDia");
    Object pedidosAtendidos = request.getAttribute("pedidosAtendidos");
    Object mesasAtendidas = request.getAttribute("mesasAtendidas");
    Object pedidosParaLlevar = request.getAttribute("pedidosParaLlevar");

    Map<String, Object> platoMasVendido =
        (Map<String, Object>) request.getAttribute("platoMasVendido");

    List<Map<String, Object>> rankingPlatos =
        (List<Map<String, Object>>) request.getAttribute("rankingPlatos");

    List<Map<String, Object>> detalleVentas =
        (List<Map<String, Object>>) request.getAttribute("detalleVentas");

    String fechaDesde = request.getAttribute("fechaDesde") != null
        ? request.getAttribute("fechaDesde").toString() : "";

    String fechaHasta = request.getAttribute("fechaHasta") != null
        ? request.getAttribute("fechaHasta").toString() : "";

    if (rankingPlatos == null) rankingPlatos = new ArrayList<>();
    if (detalleVentas == null) detalleVentas = new ArrayList<>();

    String nombrePlato = "Sin registros";
    Object unidadesPlato = 0;
    Object totalPlato = 0;

    if (platoMasVendido != null) {
        nombrePlato = escapar(platoMasVendido.get("dish_name"));
        unidadesPlato = platoMasVendido.get("units_sold");
        totalPlato = platoMasVendido.get("total_revenue");
    }

    String errorReporte = (String) request.getAttribute("errorReporte");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reportes de Ventas - La Mesa POS</title>
    <jsp:include page="/includes/topbar.jsp">
        <jsp:param name="soloRecursos" value="true" />
    </jsp:include>
</head>

<body class="mesa-pagina bg-surface text-on-surface font-body antialiased">
<div class="mesa-marco min-h-screen flex flex-col lg:flex-row">

    <!-- SIDEBAR -->
    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activePage" value="reportes" />
    </jsp:include>

    <div class="flex-1 flex flex-col min-w-0">

        <!-- TOPBAR -->
        <jsp:include page="/includes/topbar.jsp">
            <jsp:param name="soloRecursos" value="false" />
            <jsp:param name="pageTitle" value="Reportes de Ventas" />
        </jsp:include>

        <main class="flex-1 p-6 flex flex-col gap-5">

            <!-- FILTROS -->
            <section class="bg-surface-card rounded-md border border-outline shadow-sm p-4 no-print">
                <form action="ReportesServlet" method="get"
                      class="flex flex-wrap items-end gap-4"
                      aria-label="Filtros de reportes de ventas">

                    <div class="flex flex-col gap-1.5 flex-1 min-w-[180px]">
                        <label for="fechaDesde" class="font-label text-label-md text-on-surface-variant">Desde:</label>
                        <input id="fechaDesde" type="date" name="fechaDesde"
                               value="<%= escapar(fechaDesde) %>" required
                               class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                    </div>

                    <div class="flex flex-col gap-1.5 flex-1 min-w-[180px]">
                        <label for="fechaHasta" class="font-label text-label-md text-on-surface-variant">Hasta:</label>
                        <input id="fechaHasta" type="date" name="fechaHasta"
                               value="<%= escapar(fechaHasta) %>" required
                               class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                    </div>

                    <div class="flex flex-wrap items-center gap-2">
                        <button type="submit"
                                class="inline-flex items-center justify-center gap-1.5 px-4 py-2.5 rounded bg-surface-card text-on-surface border border-outline-strong hover:bg-surface-muted transition-colors shadow-sm">
                            <span class="material-symbols-outlined text-[18px]" aria-hidden="true">filter_alt</span>
                            <span class="font-label text-label-lg">Aplicar</span>
                        </button>

                        <a href="ReportesServlet?exportar=pdf&amp;fechaDesde=<%= escapar(fechaDesde) %>&amp;fechaHasta=<%= escapar(fechaHasta) %>"
                           class="inline-flex items-center justify-center gap-1.5 px-4 py-2.5 rounded bg-primary text-on-primary hover:bg-primary-hover transition-colors shadow-sm">
                            <span class="material-symbols-outlined text-[18px]" aria-hidden="true">picture_as_pdf</span>
                            <span class="font-label text-label-lg">Exportar PDF</span>
                        </a>
                    </div>
                </form>

                <% if (errorReporte != null) { %>
                    <div role="alert" class="mt-4 rounded bg-error-container text-on-error-container p-3">
                        <span class="material-symbols-outlined align-middle mr-1" aria-hidden="true">error</span>
                        <%= escapar(errorReporte) %>
                    </div>
                <% } %>
            </section>

            <!-- INDICADORES -->
            <section class="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">

                <article class="bg-surface-card rounded-md border border-outline shadow-sm p-5">
                    <div class="flex items-center justify-between gap-3">
                        <span class="font-label text-label-md text-on-surface-variant">Ventas del Día (S/.)</span>
                        <span class="w-10 h-10 rounded bg-primary-container text-on-primary-container flex items-center justify-center">
                            <span class="material-symbols-outlined" aria-hidden="true">payments</span>
                        </span>
                    </div>
                    <p class="mt-4 font-headline text-headline-lg text-on-surface tabular-nums">
                        S/. <%= moneda(ventasDia) %>
                    </p>
                </article>

                <article class="bg-surface-card rounded-md border border-outline shadow-sm p-5">
                    <div class="flex items-center justify-between gap-3">
                        <span class="font-label text-label-md text-on-surface-variant">Pedidos Atendidos</span>
                        <span class="w-10 h-10 rounded bg-primary-container text-on-primary-container flex items-center justify-center">
                            <span class="material-symbols-outlined" aria-hidden="true">receipt_long</span>
                        </span>
                    </div>
                    <p class="mt-4 font-headline text-headline-lg text-on-surface tabular-nums">
                        <%= pedidosAtendidos == null ? 0 : pedidosAtendidos %>
                    </p>
                    <p class="mt-1 font-body text-body-sm text-on-surface-variant">
                        <%= mesasAtendidas == null ? 0 : mesasAtendidas %> mesas
                        <span aria-hidden="true">•</span>
                        <%= pedidosParaLlevar == null ? 0 : pedidosParaLlevar %> para llevar
                    </p>
                </article>

                <article class="bg-surface-card rounded-md border border-outline shadow-sm p-5">
                    <div class="flex items-center justify-between gap-3">
                        <span class="font-label text-label-md text-on-surface-variant">Plato Más Vendido</span>
                        <span class="w-10 h-10 rounded bg-warning-container text-on-warning-container flex items-center justify-center">
                            <span class="material-symbols-outlined" aria-hidden="true">emoji_events</span>
                        </span>
                    </div>
                    <h2 class="mt-4 font-title text-title-lg text-on-surface"><%= nombrePlato %></h2>
                    <p class="mt-1 font-body text-body-sm text-on-surface-variant">
                        <%= escapar(unidadesPlato) %> unidades
                        <span aria-hidden="true">•</span>
                        S/. <%= moneda(totalPlato) %>
                    </p>
                </article>
            </section>

            <!-- RANKING DE PLATOS -->
            <section class="bg-surface-card rounded-md border border-outline shadow-sm overflow-hidden">
                <header class="px-5 py-4 border-b border-outline flex flex-wrap items-center justify-between gap-3">
                    <div>
                        <h2 class="font-title text-title-lg text-on-surface">Ranking de Platos Más Vendidos</h2>
                        <p class="font-body text-body-sm text-on-surface-variant mt-1">
                            Unidades vendidas y monto acumulado en Soles
                        </p>
                    </div>
                    <span class="inline-flex items-center px-2.5 py-1 rounded-full bg-primary-container text-on-primary-container font-label text-label-sm">
                        Top 5 de la carta
                    </span>
                </header>

                <div class="p-5 flex flex-col gap-5">
                    <% if (rankingPlatos.isEmpty()) { %>
                        <p class="py-5 text-center font-body text-body-md text-on-surface-variant">
                            No existen ventas registradas.
                        </p>
                    <% } else {
                        int posicion = 1;
                        for (Map<String, Object> plato : rankingPlatos) {
                            String nombre = escapar(plato.get("dish_name"));
                            Object unidades = plato.get("units_sold");
                            Object total = plato.get("total_revenue");
                            double porcentaje = numero(plato.get("porcentaje"));
                            porcentaje = Math.max(0, Math.min(100, porcentaje));
                    %>
                        <div class="flex flex-col gap-2">
                            <div class="flex flex-wrap items-center justify-between gap-2">
                                <span class="font-label text-label-md text-on-surface"><%= posicion %>. <%= nombre %></span>
                                <span class="font-body text-body-sm text-on-surface-variant tabular-nums">
                                    <%= escapar(unidades) %> unid. <span aria-hidden="true">•</span> S/. <%= moneda(total) %>
                                </span>
                            </div>
                            <div class="w-full h-2 rounded-full bg-surface-muted overflow-hidden">
                                <div class="h-full rounded-full bg-primary" style="width: <%= porcentaje %>%"></div>
                            </div>
                        </div>
                    <%
                            posicion++;
                        }
                    } %>
                </div>
            </section>

            <!-- DETALLE DE VENTAS -->
            <section class="bg-surface-card rounded-md border border-outline shadow-sm overflow-hidden">
                <header class="px-5 py-4 border-b border-outline flex flex-wrap items-center justify-between gap-3">
                    <div>
                        <h2 class="font-title text-title-lg text-on-surface">Detalle de Ventas</h2>
                        <p class="font-body text-body-sm text-on-surface-variant mt-1">Últimos comprobantes emitidos</p>
                    </div>
                </header>

                <div class="overflow-x-auto">
                    <table class="w-full text-left border-collapse">
                        <thead>
                            <tr class="bg-surface border-b border-outline">
                                <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant">Comprobante</th>
                                <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant">Hora</th>
                                <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant">Mesa</th>
                                <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant">Mozo / Cajero</th>
                                <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant">Método de Pago</th>
                                <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant text-right">Total (S/.)</th>
                                <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant text-center">Estado</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-outline">
                            <% if (detalleVentas.isEmpty()) { %>
                                <tr>
                                    <td colspan="7" class="px-5 py-8 text-center font-body text-body-md text-on-surface-variant">
                                        No hay comprobantes para mostrar.
                                    </td>
                                </tr>
                            <% } else {
                                for (Map<String, Object> venta : detalleVentas) {
                                    String estado = venta.get("status") == null
                                        ? "" : venta.get("status").toString();
                                    boolean pagado = estado.equalsIgnoreCase("Pagado");
                                    String claseEstado = pagado
                                        ? "bg-success-container text-on-success-container"
                                        : "bg-surface-muted text-on-surface-muted";
                            %>
                                <tr class="hover:bg-surface transition-colors">
                                    <td class="px-5 py-3.5 font-label text-label-md text-on-surface tabular-nums">
                                        <%= escapar(venta.get("receipt_number")) %>
                                    </td>
                                    <td class="px-5 py-3.5 font-body text-body-md text-on-surface-variant">
                                        <%= escapar(venta.get("sale_time")) %>
                                    </td>
                                    <td class="px-5 py-3.5 font-body text-body-md text-on-surface">
                                        <%= escapar(venta.get("table_number")) %>
                                    </td>
                                    <td class="px-5 py-3.5 font-body text-body-md text-on-surface">
                                        <%= escapar(venta.get("employee_name")) %>
                                    </td>
                                    <td class="px-5 py-3.5 font-body text-body-md text-on-surface">
                                        <%= escapar(venta.get("payment_method")) %>
                                    </td>
                                    <td class="px-5 py-3.5 text-right font-label text-label-md text-on-surface tabular-nums">
                                        S/. <%= moneda(venta.get("total_amount")) %>
                                    </td>
                                    <td class="px-5 py-3.5 text-center">
                                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full font-label text-label-sm <%= claseEstado %>">
                                            <%= escapar(estado) %>
                                        </span>
                                    </td>
                                </tr>
                            <%
                                }
                            } %>
                        </tbody>
                    </table>
                </div>
            </section>

        </main>
    </div>
</div>
</body>
</html>