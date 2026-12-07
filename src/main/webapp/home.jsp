<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("username") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inicio | La Mesa</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="d-flex">
    <!-- Sidebar compartido -->
    <jsp:include page="includes/sidebar.jsp">
        <jsp:param name="activePage" value="home" />
    </jsp:include>

    <!-- Contenido principal -->
    <div class="flex-grow-1 d-flex flex-column min-vh-100">
        <!-- Topbar compartido -->
        <jsp:include page="includes/topbar.jsp">
            <jsp:param name="pageTitle" value="Panel Principal" />
        </jsp:include>

        <main class="p-4">
            <div class="mb-4">
                <h4 class="fw-bold mb-1">Bienvenido, <%= session.getAttribute("name") %></h4>
                <p class="text-muted mb-0">Selecciona un módulo para comenzar a trabajar en el sistema.</p>
            </div>

            <div class="row g-4">
                <!-- Card POS -->
                <div class="col-md-4">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <div class="d-flex align-items-center mb-3">
                                <div class="bg-warning bg-opacity-25 text-warning p-3 rounded-3 me-3">
                                    <i class="bi bi-receipt fs-4"></i>
                                </div>
                                <h5 class="card-title mb-0 fw-semibold">Registro de Pedido</h5>
                            </div>
                            <p class="card-text text-muted small">Toma pedidos por mesa, calcula IGV y genera comprobantes de pago.</p>
                            <a href="pos.jsp" class="btn btn-dark btn-sm">Ir al POS</a>
                        </div>
                    </div>
                </div>

                <!-- Card Platos -->
                <div class="col-md-4">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <div class="d-flex align-items-center mb-3">
                                <div class="bg-primary bg-opacity-10 text-primary p-3 rounded-3 me-3">
                                    <i class="bi bi-egg-fried fs-4"></i>
                                </div>
                                <h5 class="card-title mb-0 fw-semibold">Mantenimiento de Platos</h5>
                            </div>
                            <p class="card-text text-muted small">Administra la carta, precios, categorías y disponibilidad de platos.</p>
                            <a href="platos.jsp" class="btn btn-dark btn-sm">Gestionar Platos</a>
                        </div>
                    </div>
                </div>

                <!-- Card Reportes -->
                <div class="col-md-4">
                    <div class="card border-0 shadow-sm h-100">
                        <div class="card-body">
                            <div class="d-flex align-items-center mb-3">
                                <div class="bg-success bg-opacity-10 text-success p-3 rounded-3 me-3">
                                    <i class="bi bi-bar-chart-line fs-4"></i>
                                </div>
                                <h5 class="card-title mb-0 fw-semibold">Reportes de Ventas</h5>
                            </div>
                            <p class="card-text text-muted small">Consulta ingresos por rango de fechas y los platos más vendidos.</p>
                            <a href="reportes.jsp" class="btn btn-dark btn-sm">Ver Reportes</a>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>