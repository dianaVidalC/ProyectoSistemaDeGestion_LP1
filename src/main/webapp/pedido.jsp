<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="entidades.Plato"%>
<%@ page import="entidades.Mesa"%>
<%
if (session.getAttribute("username") == null) {
	response.sendRedirect("login.jsp");
	return;
}

List<Plato> listaPlatos = (List<Plato>) request.getAttribute("listaPlatos");
List<Mesa> listaMesas = (List<Mesa>) request.getAttribute("listaMesas");

if (listaPlatos == null || listaMesas == null) {
	response.sendRedirect("PedidoServlet");
	return;
}

String nombreUsuario = (String) session.getAttribute("name");
String apellidoUsuario = (String) session.getAttribute("lastname");
String nombreCompleto = (nombreUsuario != null ? nombreUsuario : "") + " "
		+ (apellidoUsuario != null ? apellidoUsuario : "");
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Registro de Pedido (POS) | La Mesa</title>
<link
	href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
	rel="stylesheet">
<link
	href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css"
	rel="stylesheet">
<style>
.plato-img {
	height: 130px;
	object-fit: cover;
	background-color: #f1f3f5;
}

.carrito-lista {
	max-height: 280px;
	overflow-y: auto;
}
</style>
</head>
<body class="bg-light">

	<div class="d-flex">
		<!-- Sidebar compartido -->
		<jsp:include page="includes/sidebar.jsp">
			<jsp:param name="activePage" value="pos" />
		</jsp:include>

		<!-- Contenido principal -->
		<div class="flex-grow-1 d-flex flex-column min-vh-100">
			<!-- Topbar compartido -->
			<jsp:include page="includes/topbar.jsp">
				<jsp:param name="pageTitle" value="Registro de Pedido (POS)" />
			</jsp:include>

			<main class="p-4">
				<!-- Contenedor de alertas AJAX -->
				<div id="alertaPos" class="alert d-none alert-dismissible fade show"
					role="alert">
					<span id="alertaPosTexto"></span>
					<button type="button" class="btn-close" onclick="ocultarAlerta()"></button>
				</div>

				<div class="row g-4">
					<!-- COLUMNA IZQUIERDA: CARTA DE PLATOS -->
					<div class="col-lg-8">
						<div class="card border-0 shadow-sm mb-3">
							<div class="card-body">
								<div class="row g-2 align-items-center">
									<div class="col-md-5">
										<div class="input-group">
											<span class="input-group-text bg-white"><i
												class="bi bi-search"></i></span> <input type="text"
												id="txtBuscarPlato" class="form-control"
												placeholder="Buscar plato o bebida..."
												onkeyup="filtrarCarta()">
										</div>
									</div>
									<div class="col-md-7">
										<div class="d-flex flex-wrap gap-1 justify-content-md-end"
											id="filtrosCategoria">
											<button type="button" class="btn btn-dark btn-sm"
												onclick="seleccionarCategoria('Todas', this)">Todas</button>
											<button type="button"
												class="btn btn-outline-secondary btn-sm"
												onclick="seleccionarCategoria('Entradas', this)">Entradas</button>
											<button type="button"
												class="btn btn-outline-secondary btn-sm"
												onclick="seleccionarCategoria('Platos de Fondo', this)">Platos
												de Fondo</button>
											<button type="button"
												class="btn btn-outline-secondary btn-sm"
												onclick="seleccionarCategoria('Bebidas', this)">Bebidas</button>
											<button type="button"
												class="btn btn-outline-secondary btn-sm"
												onclick="seleccionarCategoria('Postres', this)">Postres</button>
										</div>
									</div>
								</div>
							</div>
						</div>

						<!-- Grilla de platos -->
						<div class="row g-3" id="grillaPlatos">
							<%
							for (Plato p : listaPlatos) {
							%>
							<div class="col-sm-6 col-md-4 item-plato"
								data-nombre="<%=p.getNombre().toLowerCase()%>"
								data-categoria="<%=p.getNombreCategoria()%>">
								<div class="card border-0 shadow-sm h-100">
									<img src="img/<%=p.getImagenUrl()%>"
										class="card-img-top plato-img" alt="<%=p.getNombre()%>"
										onerror="this.onerror=null; this.src='https://placehold.co/400x260?text=La+Mesa';">
									<div class="card-body d-flex flex-column">
										<span
											class="badge bg-light text-secondary border align-self-start mb-1">
											<%=p.getNombreCategoria()%>
										</span>
										<h6 class="card-title fw-bold mb-1"><%=p.getNombre()%></h6>
										<div
											class="mt-auto pt-2 d-flex justify-content-between align-items-center">
											<span class="fw-bold text-danger fs-6"> S/. <%=String.format(java.util.Locale.US, "%.2f", p.getPrecio())%>
											</span>
											<button type="button" class="btn btn-danger btn-sm"
												onclick="agregarAlCarrito(<%=p.getIdPlato()%>, '<%=p.getNombre().replace("'", "\\'")%>', <%=p.getPrecio()%>)">
												<i class="bi bi-plus-lg"></i> Agregar
											</button>
										</div>
									</div>
								</div>
							</div>
							<%
							}
							%>
						</div>
					</div>

					<!-- COLUMNA DERECHA: RESUMEN DEL PEDIDO Y COBRO -->
					<div class="col-lg-4">
						<div class="card border-0 shadow-sm">
							<div
								class="card-header bg-white py-3 d-flex justify-content-between align-items-center">
								<h5 class="mb-0 fw-bold">
									<i class="bi bi-receipt me-2 text-danger"></i>Resumen del
									Pedido
								</h5>
								<span class="badge bg-success bg-opacity-10 text-success"
									id="contadorItems">0 ítems</span>
							</div>
							<div class="card-body">
								<!-- Mesa y Empleado -->
								<div class="row g-2 mb-3">
									<div class="col-6">
										<label for="cboMesa" class="form-label small fw-semibold mb-1">Mesa</label>
										<select id="cboMesa" class="form-select form-select-sm">
											<%
											for (Mesa m : listaMesas) {
											%>
											<option value="<%=m.getIdMesa()%>">
												<%=m.getNumeroMesa()%> (<%=m.getEstado()%>)
											</option>
											<%
											}
											%>
										</select>
									</div>
									<div class="col-6">
										<label class="form-label small fw-semibold mb-1">Atiende</label>
										<input type="text"
											class="form-control form-control-sm bg-light"
											value="<%=nombreCompleto.trim()%>" readonly>
									</div>
								</div>

								<hr class="my-2">

								<!-- Lista dinámica del carrito -->
								<div id="carritoContenedor" class="carrito-lista mb-3">
									<div class="text-center text-muted py-4 small">
										<i class="bi bi-cart3 fs-3 d-block mb-1"></i> Aún no hay
										platos en el pedido.
									</div>
								</div>

								<hr class="my-2">

								<!-- Totales -->
								<div class="bg-light rounded p-3 mb-3">
									<div
										class="d-flex justify-content-between small text-muted mb-1">
										<span>Subtotal</span> <span id="lblSubtotal">S/. 0.00</span>
									</div>
									<div
										class="d-flex justify-content-between small text-muted mb-2">
										<span>IGV (18%)</span> <span id="lblIgv">S/. 0.00</span>
									</div>
									<div
										class="d-flex justify-content-between align-items-center fw-bold fs-5 border-top pt-2">
										<span>Total a Pagar</span> <span class="text-danger"
											id="lblTotal">S/. 0.00</span>
									</div>
								</div>

								<!-- Datos de comprobante -->
								<div class="row g-2 mb-3">
									<div class="col-6">
										<label for="cboComprobante"
											class="form-label small fw-semibold mb-1">Comprobante</label>
										<select id="cboComprobante" class="form-select form-select-sm">
											<option value="Boleta">Boleta</option>
											<option value="Factura">Factura</option>
										</select>
									</div>
									<div class="col-6">
										<label for="cboMetodoPago"
											class="form-label small fw-semibold mb-1">Método de
											Pago</label> <select id="cboMetodoPago"
											class="form-select form-select-sm">
											<option value="Efectivo">Efectivo</option>
											<option value="Yape / Plin">Yape / Plin</option>
											<option value="Tarjeta Visa">Tarjeta Visa</option>
										</select>
									</div>
								</div>

								<!-- Botones de acción -->
								<div class="d-grid gap-2">
									<button type="button" id="btnCobrar"
										class="btn btn-danger fw-semibold"
										onclick="enviarPedido('cobrar')">
										<i class="bi bi-cash-coin me-1"></i> Cobrar y Emitir
										Comprobante
									</button>
									<button type="button" id="btnGuardar"
										class="btn btn-outline-dark btn-sm"
										onclick="enviarPedido('guardar')">
										<i class="bi bi-save me-1"></i> Guardar Pedido (En Atención)
									</button>
								</div>
							</div>
						</div>
					</div>
				</div>
			</main>
		</div>
	</div>

	<script
		src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
	<script>
    let carrito = [];
    let categoriaActual = 'Todas';

    function seleccionarCategoria(categoria, btn) {
        categoriaActual = categoria;
        const botones = document.querySelectorAll('#filtrosCategoria button');
        botones.forEach(b => {
            b.classList.remove('btn-dark');
            b.classList.add('btn-outline-secondary');
        });
        btn.classList.remove('btn-outline-secondary');
        btn.classList.add('btn-dark');
        filtrarCarta();
    }

    function filtrarCarta() {
        const texto = document.getElementById('txtBuscarPlato').value.trim().toLowerCase();
        const items = document.querySelectorAll('.item-plato');

        items.forEach(item => {
            const nombre = item.getAttribute('data-nombre');
            const categoria = item.getAttribute('data-categoria');
            const coincideTexto = nombre.includes(texto);
            const coincideCat = (categoriaActual === 'Todas' || categoria === categoriaActual);
            item.style.display = (coincideTexto && coincideCat) ? '' : 'none';
        });
    }

    function agregarAlCarrito(idPlato, nombre, precio) {
        const existente = carrito.find(item => item.idPlato === idPlato);
        if (existente) {
            existente.cantidad += 1;
        } else {
            carrito.push({ idPlato, nombre, precio, cantidad: 1 });
        }
        renderizarCarrito();
    }

    function cambiarCantidad(idPlato, delta) {
        const item = carrito.find(i => i.idPlato === idPlato);
        if (!item) return;
        item.cantidad += delta;
        if (item.cantidad <= 0) {
            carrito = carrito.filter(i => i.idPlato !== idPlato);
        }
        renderizarCarrito();
    }

    function eliminarItem(idPlato) {
        carrito = carrito.filter(i => i.idPlato !== idPlato);
        renderizarCarrito();
    }

    function renderizarCarrito() {
        const contenedor = document.getElementById('carritoContenedor');
        const contador = document.getElementById('contadorItems');

        if (carrito.length === 0) {
            contenedor.innerHTML = `
                <div class="text-center text-muted py-4 small">
                    <i class="bi bi-cart3 fs-3 d-block mb-1"></i>
                    Aún no hay platos en el pedido.
                </div>`;
            contador.textContent = '0 ítems';
            actualizarTotales(0);
            return;
        }

        let html = '';
        let total = 0;
        let totalUnidades = 0;

        carrito.forEach(item => {
            const importe = item.precio * item.cantidad;
            total += importe;
            totalUnidades += item.cantidad;

            html += `
                <div class="d-flex justify-content-between align-items-center border-bottom py-2">
                    <div class="me-2">
                        <div class="fw-semibold small">\${item.nombre}</div>
                        <div class="text-muted" style="font-size: 0.78rem;">S/. \${item.precio.toFixed(2)} c/u</div>
                    </div>
                    <div class="d-flex align-items-center gap-1">
                        <button type="button" class="btn btn-outline-secondary btn-sm px-2 py-0" onclick="cambiarCantidad(\${item.idPlato}, -1)">-</button>
                        <span class="fw-semibold px-1 small">\${item.cantidad}</span>
                        <button type="button" class="btn btn-outline-secondary btn-sm px-2 py-0" onclick="cambiarCantidad(\${item.idPlato}, 1)">+</button>
                        <span class="fw-bold small ms-2" style="min-width: 62px; text-align: right;">S/. \${importe.toFixed(2)}</span>
                        <button type="button" class="btn btn-link text-danger p-0 ms-1" onclick="eliminarItem(\${item.idPlato})">
                            <i class="bi bi-trash"></i>
                        </button>
                    </div>
                </div>`;
        });

        contenedor.innerHTML = html;
        contador.textContent = totalUnidades + (totalUnidades === 1 ? ' ítem' : ' ítems');
        actualizarTotales(total);
    }

    function actualizarTotales(total) {
        const subtotal = total / 1.18;
        const igv = total - subtotal;
        document.getElementById('lblSubtotal').textContent = 'S/. ' + subtotal.toFixed(2);
        document.getElementById('lblIgv').textContent = 'S/. ' + igv.toFixed(2);
        document.getElementById('lblTotal').textContent = 'S/. ' + total.toFixed(2);
    }

    function mostrarAlerta(tipo, mensaje) {
        const alerta = document.getElementById('alertaPos');
        const texto = document.getElementById('alertaPosTexto');
        alerta.className = 'alert alert-' + tipo + ' alert-dismissible fade show';
        texto.innerHTML = mensaje;
    }

    function ocultarAlerta() {
        document.getElementById('alertaPos').classList.add('d-none');
    }

    async function enviarPedido(accion) {
        if (carrito.length === 0) {
            mostrarAlerta('warning', 'Agrega al menos un plato antes de continuar.');
            return;
        }

        const params = new URLSearchParams();
        params.append('accion', accion);
        params.append('idMesa', document.getElementById('cboMesa').value);
        params.append('tipoComprobante', document.getElementById('cboComprobante').value);
        params.append('metodoPago', document.getElementById('cboMetodoPago').value);

        carrito.forEach(item => {
            params.append('idPlato', item.idPlato);
            params.append('cantidad', item.cantidad);
            params.append('precio', item.precio);
        });

        const btnCobrar = document.getElementById('btnCobrar');
        const btnGuardar = document.getElementById('btnGuardar');
        btnCobrar.disabled = true;
        btnGuardar.disabled = true;

        try {
            const response = await fetch('PedidoServlet', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
                body: params.toString()
            });

            const data = await response.json();

            if (data.ok) {
                let msg = data.mensaje;
                if (data.comprobante) {
                    msg += ' <strong>N.° Comprobante: ' + data.comprobante + '</strong>';
                }
                mostrarAlerta('success', msg);
                carrito = [];
                renderizarCarrito();
            } else {
                mostrarAlerta('danger', data.mensaje || 'No se pudo procesar el pedido.');
            }
        } catch (err) {
            console.error(err);
            mostrarAlerta('danger', 'Error de comunicación con el servidor.');
        } finally {
            btnCobrar.disabled = false;
            btnGuardar.disabled = false;
        }
    }
</script>
</body>
</html>