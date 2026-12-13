<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Locale"%>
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

<jsp:include page="/includes/topbar.jsp">
	<jsp:param name="soloRecursos" value="true" />
</jsp:include>

<style>
.plato-img {
	height: 130px;
	width: 100%;
	object-fit: cover;
	background-color: #f1f3f5;
}

.carrito-lista {
	max-height: 280px;
	overflow-y: auto;
}
</style>
</head>
<body
	class="mesa-pagina bg-surface text-on-surface font-body antialiased">
	<div class="mesa-marco min-h-screen flex flex-col lg:flex-row">
		<jsp:include page="/includes/sidebar.jsp">
			<jsp:param name="activePage" value="pos" />
		</jsp:include>

		<div class="flex-1 flex flex-col min-w-0">
			<jsp:include page="/includes/topbar.jsp">
				<jsp:param name="soloRecursos" value="false" />
				<jsp:param name="pageTitle" value="Registro de Pedido (POS)" />
			</jsp:include>

			<main class="flex-1 p-6 flex flex-col gap-5">
				<!-- Contenedor de alertas AJAX -->
				<div id="alertaPos"
					class="hidden rounded p-3 flex items-center justify-between gap-3"
					role="alert">
					<span id="alertaPosTexto" class="text-body-md"></span>
					<button type="button" onclick="ocultarAlerta()"
						class="p-1 rounded hover:bg-black/10" aria-label="Cerrar">
						<span class="material-symbols-outlined text-[18px]">close</span>
					</button>
				</div>

				<div class="grid grid-cols-1 lg:grid-cols-12 gap-5 items-start">
					<!-- COLUMNA IZQUIERDA: CARTA DE PLATOS -->
					<div class="lg:col-span-8 flex flex-col gap-4">
						<!-- Buscador y filtros -->
						<section
							class="bg-surface-card rounded-md border border-outline shadow-sm p-4 flex flex-col md:flex-row md:items-center justify-between gap-3">
							<div class="relative flex items-center w-full md:w-64">
								<span
									class="material-symbols-outlined text-[20px] text-on-surface-variant absolute left-3 pointer-events-none">search</span>
								<input type="text" id="txtBuscarPlato"
									placeholder="Buscar plato o bebida..." onkeyup="filtrarCarta()"
									class="w-full pl-10 pr-4 py-2 rounded bg-surface border border-outline-strong text-body-md focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
							</div>

							<div class="flex flex-wrap gap-1.5" id="filtrosCategoria">
								<button type="button"
									class="px-3 py-1.5 rounded text-label-md font-label bg-sidebar text-on-sidebar transition-colors"
									onclick="seleccionarCategoria('Todas', this)">Todas</button>
								<button type="button"
									class="px-3 py-1.5 rounded text-label-md font-label bg-surface border border-outline-strong text-on-surface-variant hover:bg-surface-muted transition-colors"
									onclick="seleccionarCategoria('Entradas', this)">Entradas</button>
								<button type="button"
									class="px-3 py-1.5 rounded text-label-md font-label bg-surface border border-outline-strong text-on-surface-variant hover:bg-surface-muted transition-colors"
									onclick="seleccionarCategoria('Platos de Fondo', this)">Platos
									de Fondo</button>
								<button type="button"
									class="px-3 py-1.5 rounded text-label-md font-label bg-surface border border-outline-strong text-on-surface-variant hover:bg-surface-muted transition-colors"
									onclick="seleccionarCategoria('Bebidas', this)">Bebidas</button>
								<button type="button"
									class="px-3 py-1.5 rounded text-label-md font-label bg-surface border border-outline-strong text-on-surface-variant hover:bg-surface-muted transition-colors"
									onclick="seleccionarCategoria('Postres', this)">Postres</button>
							</div>
						</section>

						<!-- Grilla de platos -->
						<div class="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-4"
							id="grillaPlatos">
							<%
							for (Plato p : listaPlatos) {
							%>
							<div
								class="item-plato bg-surface-card rounded-md border border-outline shadow-sm overflow-hidden flex flex-col"
								data-nombre="<%=p.getNombre().toLowerCase()%>"
								data-categoria="<%=p.getNombreCategoria()%>">
								<img src="img/<%=p.getImagenUrl()%>" class="plato-img"
									alt="<%=p.getNombre()%>"
									onerror="this.onerror=null; this.src='https://placehold.co/400x260?text=La+Mesa';">
								<div class="p-4 flex flex-col flex-1 gap-2">
									<span
										class="self-start px-2.5 py-0.5 rounded-full text-label-sm font-label bg-surface-muted text-on-surface-variant border border-outline">
										<%=p.getNombreCategoria()%>
									</span>
									<h3 class="font-title text-title-md text-on-surface"><%=p.getNombre()%></h3>
									<div
										class="mt-auto pt-2 flex items-center justify-between gap-2">
										<span
											class="font-title text-title-md text-primary tabular-nums">
											S/. <%=String.format(Locale.US, "%.2f", p.getPrecio())%>
										</span>
										<button type="button"
											class="inline-flex items-center gap-1 px-3 py-1.5 rounded bg-primary text-on-primary hover:bg-primary-hover text-label-md font-label shadow-sm transition-colors"
											onclick="agregarAlCarrito(<%=p.getIdPlato()%>, '<%=p.getNombre().replace("'", "\\'")%>', <%=p.getPrecio()%>)">
											<span class="material-symbols-outlined text-[16px]">add</span>
											Agregar
										</button>
									</div>
								</div>
							</div>
							<%
							}
							%>
						</div>
					</div>

					<!-- COLUMNA DERECHA: RESUMEN DEL PEDIDO Y COBRO -->
					<aside
						class="lg:col-span-4 bg-surface-card rounded-md border border-outline shadow-sm overflow-hidden">
						<header
							class="px-5 py-4 border-b border-outline flex items-center justify-between gap-2">
							<h2
								class="font-headline text-headline-md flex items-center gap-2">
								<span class="material-symbols-outlined text-primary">receipt_long</span>
								Resumen del Pedido
							</h2>
							<span
								class="px-2.5 py-0.5 rounded-full text-label-md font-label bg-success-container text-on-success-container"
								id="contadorItems">0 ítems</span>
						</header>

						<div class="p-5 flex flex-col gap-4">
							<!-- Mesa y Empleado -->
							<div class="grid grid-cols-2 gap-3">
								<div class="flex flex-col gap-1">
									<label for="cboMesa"
										class="font-label text-label-md text-on-surface-variant">Mesa</label>
									<select id="cboMesa"
										class="w-full rounded bg-surface border border-outline-strong px-2.5 py-1.5 text-body-sm focus:border-primary focus:ring-1 focus:ring-primary">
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
								<div class="flex flex-col gap-1">
									<label class="font-label text-label-md text-on-surface-variant">Atiende</label>
									<input type="text" readonly value="<%=nombreCompleto.trim()%>"
										class="w-full rounded bg-surface-muted border border-outline px-2.5 py-1.5 text-body-sm text-on-surface-variant">
								</div>
							</div>

							<hr class="border-outline">

							<!-- Lista dinámica del carrito -->
							<div id="carritoContenedor" class="carrito-lista">
								<div
									class="text-center text-on-surface-variant py-6 flex flex-col items-center gap-1">
									<span class="material-symbols-outlined text-[32px] opacity-60">shopping_cart</span>
									<span class="text-body-sm">Aún no hay platos en el
										pedido.</span>
								</div>
							</div>

							<hr class="border-outline">

							<!-- Totales -->
							<div
								class="bg-surface rounded p-4 border border-outline flex flex-col gap-1.5">
								<div
									class="flex justify-between text-body-sm text-on-surface-variant">
									<span>Subtotal</span> <span id="lblSubtotal"
										class="tabular-nums">S/. 0.00</span>
								</div>
								<div
									class="flex justify-between text-body-sm text-on-surface-variant">
									<span>IGV (18%)</span> <span id="lblIgv" class="tabular-nums">S/.
										0.00</span>
								</div>
								<div
									class="flex justify-between items-center font-headline text-headline-md border-t border-outline pt-2 mt-1">
									<span>Total a Pagar</span> <span
										class="text-primary tabular-nums" id="lblTotal">S/.
										0.00</span>
								</div>
							</div>

							<!-- Datos de comprobante -->
							<div class="grid grid-cols-2 gap-3">
								<div class="flex flex-col gap-1">
									<label for="cboComprobante"
										class="font-label text-label-md text-on-surface-variant">Comprobante</label>
									<select id="cboComprobante"
										class="w-full rounded bg-surface border border-outline-strong px-2.5 py-1.5 text-body-sm focus:border-primary focus:ring-1 focus:ring-primary">
										<option value="Boleta">Boleta</option>
										<option value="Factura">Factura</option>
									</select>
								</div>
								<div class="flex flex-col gap-1">
									<label for="cboMetodoPago"
										class="font-label text-label-md text-on-surface-variant">Método
										de Pago</label> <select id="cboMetodoPago"
										class="w-full rounded bg-surface border border-outline-strong px-2.5 py-1.5 text-body-sm focus:border-primary focus:ring-1 focus:ring-primary">
										<option value="Efectivo">Efectivo</option>
										<option value="Yape / Plin">Yape / Plin</option>
										<option value="Tarjeta Visa">Tarjeta Visa</option>
									</select>
								</div>
							</div>

							<!-- Botones de acción -->
							<div class="flex flex-col gap-2 pt-1">
								<button type="button" id="btnCobrar"
									class="w-full inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded bg-primary text-on-primary hover:bg-primary-hover font-label text-label-lg shadow-sm disabled:opacity-50 transition-colors"
									onclick="enviarPedido('cobrar')">
									<span class="material-symbols-outlined text-[20px]">payments</span>
									Cobrar y Emitir Comprobante
								</button>
								<button type="button" id="btnGuardar"
									class="w-full inline-flex items-center justify-center gap-2 px-4 py-2 rounded bg-surface-card border border-outline-strong text-on-surface hover:bg-surface-muted font-label text-label-md disabled:opacity-50 transition-colors"
									onclick="enviarPedido('guardar')">
									<span class="material-symbols-outlined text-[18px]">save</span>
									Guardar Pedido (En Atención)
								</button>
							</div>
						</div>
					</aside>
				</div>
			</main>
		</div>
	</div>

	<script>
    let carrito = [];
    let categoriaActual = 'Todas';

    const CLASE_ACTIVA = 'px-3 py-1.5 rounded text-label-md font-label bg-sidebar text-on-sidebar transition-colors';
    const CLASE_INACTIVA = 'px-3 py-1.5 rounded text-label-md font-label bg-surface border border-outline-strong text-on-surface-variant hover:bg-surface-muted transition-colors';

    function seleccionarCategoria(categoria, btn) {
        categoriaActual = categoria;
        const botones = document.querySelectorAll('#filtrosCategoria button');
        botones.forEach(b => b.className = CLASE_INACTIVA);
        btn.className = CLASE_ACTIVA;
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
                <div class="text-center text-on-surface-variant py-6 flex flex-col items-center gap-1">
                    <span class="material-symbols-outlined text-[32px] opacity-60">shopping_cart</span>
                    <span class="text-body-sm">Aún no hay platos en el pedido.</span>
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
                <div class="flex justify-between items-center border-b border-outline py-2.5 gap-2">
                    <div class="min-w-0">
                        <div class="font-title text-body-sm text-on-surface truncate">\${item.nombre}</div>
                        <div class="text-label-sm text-on-surface-variant">S/. \${item.precio.toFixed(2)} c/u</div>
                    </div>
                    <div class="flex items-center gap-1.5 shrink-0">
                        <button type="button"
                            class="w-7 h-7 rounded border border-outline-strong bg-surface-muted text-on-surface hover:bg-outline font-bold text-base leading-none flex items-center justify-center transition-colors"
                            onclick="cambiarCantidad(\${item.idPlato}, -1)" title="Disminuir">−</button>
                        <span class="font-title text-body-sm w-6 text-center tabular-nums">\${item.cantidad}</span>
                        <button type="button"
                            class="w-7 h-7 rounded border border-outline-strong bg-surface-muted text-on-surface hover:bg-outline font-bold text-base leading-none flex items-center justify-center transition-colors"
                            onclick="cambiarCantidad(\${item.idPlato}, 1)" title="Aumentar">+</button>
                        <span class="font-title text-body-sm tabular-nums text-right" style="min-width: 64px;">S/. \${importe.toFixed(2)}</span>
                        <button type="button"
                            class="w-7 h-7 rounded text-error hover:bg-error-container flex items-center justify-center transition-colors"
                            onclick="eliminarItem(\${item.idPlato})" title="Quitar">
                            <span class="material-symbols-outlined text-[18px]">delete</span>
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
        const estilos = {
            success: 'bg-success-container text-on-success-container',
            warning: 'bg-warning-container text-on-warning-container',
            danger:  'bg-error-container text-on-error-container'
        };
        alerta.className = 'rounded p-3 flex items-center justify-between gap-3 ' + (estilos[tipo] || estilos.danger);
        texto.innerHTML = mensaje;
    }

    function ocultarAlerta() {
        document.getElementById('alertaPos').classList.add('hidden');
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