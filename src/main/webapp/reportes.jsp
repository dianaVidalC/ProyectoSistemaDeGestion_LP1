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

<title>Reportes de Ventas | La Mesa</title>
	
<jsp:include page="/includes/topbar.jsp">
    <jsp:param name="soloRecursos" value="true" />
</jsp:include>

<style>
.main-content {
	min-width: 0;
	flex: 1;
}

.page-content {
	padding: 25px;
}

.filter-card, .kpi-card, .report-card {
	background: white;
	border: 1px solid #edf0f2;
	border-radius: 13px;
	box-shadow: 0 2px 7px rgba(0, 0, 0, .04);
}

.filter-card {
	padding: 18px;
}

.kpi-card {
	padding: 20px;
	height: 100%;
}

.kpi-title {
	font-size: 12px;
	color: #64748b;
	margin-bottom: 18px;
}

.kpi-value {
	font-size: 27px;
	font-weight: 750;
	color: #172337;
}

.kpi-icon {
	width: 38px;
	height: 38px;
	border-radius: 9px;
	display: flex;
	align-items: center;
	justify-content: center;
	font-size: 18px;
}

.icon-red {
	background: #fce8e8;
	color: #b91c22;
}

.icon-yellow {
	background: #fff3cd;
	color: #a87900;
}

.report-card {
	overflow: hidden;
	margin-bottom: 22px;
}

.report-header {
	padding: 20px 18px 12px;
	display: flex;
	justify-content: space-between;
	align-items: center;
	flex-wrap: wrap;
}

.report-title {
	font-size: 17px;
	font-weight: 700;
}

.report-subtitle {
	font-size: 12px;
	color: #64748b;
}

.ranking-body {
	padding: 10px 18px 20px;
}

.ranking-item {
	margin-bottom: 15px;
}

.ranking-info {
	display: flex;
	justify-content: space-between;
	gap: 10px;
	margin-bottom: 7px;
	font-size: 12px;
}

.ranking-name {
	font-weight: 600;
}

.progress {
	height: 11px;
	background: #edf0f2;
	border-radius: 20px;
}

.progress-bar {
	background: linear-gradient(90deg, #b91c22, #df5555);
	border-radius: 20px;
}

.table {
	margin-bottom: 0;
}

.table thead th {
	background: #f8fafc;
	color: #64748b;
	font-size: 11px;
	padding: 13px 15px;
	white-space: nowrap;
}

.table tbody td {
	font-size: 12px;
	padding: 15px;
	vertical-align: middle;
	white-space: nowrap;
}

.btn-red {
	background: #b91c22;
	color: white;
	border: none;
}

.btn-red:hover {
	background: #991b1b;
	color: white;
}

.badge-pagado {
	background: #dcfce7;
	color: #15803d;
	padding: 5px 11px;
	border-radius: 20px;
	font-size: 10px;
	font-weight: bold;
}

.badge-pendiente {
	background: #fff3cd;
	color: #946200;
	padding: 5px 11px;
	border-radius: 20px;
	font-size: 10px;
	font-weight: bold;
}

@media ( max-width :768px) {
	.page-content {
		padding: 14px;
	}
	.kpi-value {
		font-size: 22px;
	}
	.ranking-info {
		flex-direction: column;
	}
}

@media print {
	.no-print {
		display: none !important;
	}
}
</style>
</head>

<body class="mesa-pagina bg-surface text-on-surface font-body antialiased">

	<div class="mesa-marco min-h-screen flex flex-col lg:flex-row">

		<!-- SIDEBAR -->
		<jsp:include page="/includes/sidebar.jsp">
			<jsp:param name="activePage" value="reportes" />
		</jsp:include>

		<div class="main-content flex-1 flex flex-col min-w-0">

			<!-- TOPBAR -->
			<jsp:include page="/includes/topbar.jsp">
				<jsp:param name="soloRecursos" value="false" />
				<jsp:param name="pageTitle" value="Reportes de Ventas" />
			</jsp:include>

			<main class="page-content flex-1">

				<!-- FILTROS -->
				<section class="filter-card mb-4 no-print">

					<form action="ReportesServlet" method="get"
						class="row g-3 align-items-end">

						<div class="col-md-3">
							<label class="form-label small fw-semibold"> Desde: </label> <input
								type="date" name="fechaDesde"
								class="form-control form-control-sm"
								value="<%= escapar(fechaDesde) %>" required>
						</div>

						<div class="col-md-3">
							<label class="form-label small fw-semibold"> Hasta: </label> <input
								type="date" name="fechaHasta"
								class="form-control form-control-sm"
								value="<%= escapar(fechaHasta) %>" required>
						</div>

						<div class="col-md-2">
							<button class="btn btn-outline-secondary btn-sm w-100"
								type="submit">
								<i class="bi bi-funnel"></i> Aplicar
							</button>
						</div>

						<div class="col-md-4 text-md-end">

							<a
								href="ReportesServlet?exportar=pdf&fechaDesde=<%= escapar(fechaDesde) %>&fechaHasta=<%= escapar(fechaHasta) %>"
								class="btn btn-red btn-sm"> <i class="bi bi-file-pdf"></i>
								Exportar PDF

							</a>

						</div>
						
						<div>
							<%
						    String errorReporte = (String) request.getAttribute("errorReporte");
						    if (errorReporte != null) {
						%>
												<div class="col-12">
													<div class="alert alert-danger alert-dismissible fade show"
														role="alert">
														<i class="bi bi-exclamation-triangle-fill"></i>
														<%= errorReporte %>
						
														<button type="button" class="btn-close" data-bs-dismiss="alert"
															aria-label="Cerrar"></button>
													</div>
												</div>
												<%
						    }
						%>
							
						</div>
					</form>
				</section>


				<section class="row g-3 mb-4">

					<div class="col-lg-4 col-md-6">
						<div class="kpi-card">

							<div class="d-flex justify-content-between">
								<span class="kpi-title">Ventas del Día (S/.)</span>
								<div class="kpi-icon icon-red">
									<i class="bi bi-cash-stack"></i>
								</div>
							</div>

							<div class="kpi-value">
								S/.
								<%= moneda(ventasDia) %>
							</div>

						</div>
					</div>

					<div class="col-lg-4 col-md-6">
						<div class="kpi-card">

							<div class="d-flex justify-content-between">
								<span class="kpi-title">Pedidos Atendidos</span>
								<div class="kpi-icon icon-red">
									<i class="bi bi-receipt"></i>
								</div>
							</div>

							<div class="d-flex justify-content-between align-items-end">

								<div class="kpi-value">
									<%= pedidosAtendidos == null ? 0 : pedidosAtendidos %>
								</div>

								<small class="text-muted"> <%= mesasAtendidas == null ? 0 : mesasAtendidas %>
									mesas • <%= pedidosParaLlevar == null ? 0 : pedidosParaLlevar %>
									para llevar
								</small>

							</div>
						</div>
					</div>

					<div class="col-lg-4 col-md-12">
						<div class="kpi-card">

							<div class="d-flex justify-content-between">
								<span class="kpi-title">Plato Más Vendido</span>
								<div class="kpi-icon icon-yellow">
									<i class="bi bi-award"></i>
								</div>
							</div>

							<h5 class="fw-bold mb-1">
								<%= nombrePlato %>
							</h5>

							<small class="text-muted"> <%= escapar(unidadesPlato) %>
								unidades • S/. <%= moneda(totalPlato) %>
							</small>

						</div>
					</div>

				</section>

				<!-- RANKING -->
				<section class="report-card">

					<div class="report-header">
						<div>
							<h5 class="report-title">Ranking de Platos Más Vendidos</h5>
							<p class="report-subtitle">Unidades vendidas y monto
								acumulado en Soles</p>
						</div>

						<span class="text-danger small fw-semibold"> Top 5 de la
							carta </span>
					</div>

					<div class="ranking-body">

						<%
                        if (rankingPlatos.isEmpty()) {
                    %>

						<div class="text-center text-muted py-4">No existen ventas
							registradas.</div>

						<%
                        } else {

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