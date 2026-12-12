<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
    import="java.util.List,entidades.Mesa" %>

<%!
    private String html(Object valor) {
        if (valor == null) {
            return "";
        }
        return valor.toString().replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }

    private String colorEstado(String estado) {
        switch (estado) {
        case "Libre":
            return "bg-success-container text-on-success-container";
        case "Ocupada":
            return "bg-error-container text-on-error-container";
        default:
            return "bg-warning-container text-on-warning-container";
        }
    }
%>

<%
    List<Mesa> mesas = (List<Mesa>) request.getAttribute("mesas");
    List<String> estados = (List<String>) request.getAttribute("estados");
    Mesa formulario = (Mesa) request.getAttribute("formularioMesa");

    String error = (String) request.getAttribute("errorMesa");
    String mensaje = (String) request.getAttribute("mensajeMesa");
    String titulo = "Mantenimiento de Mesas";
    String ruta = request.getContextPath();
    String token = html(session.getAttribute("tokenMesas"));

    boolean editar = formulario != null && formulario.getIdMesa() > 0;

    int libres = 0;
    int ocupadas = 0;

    for (Mesa mesa : mesas) {
        if ("Libre".equals(mesa.getEstado())) {
            libres++;
        } else if ("Ocupada".equals(mesa.getEstado())) {
            ocupadas++;
        }
    }

    String claseCampo = "w-full rounded bg-surface border border-outline-strong "
            + "px-3 py-2 text-body-md focus:border-primary focus:ring-1 focus:ring-primary";
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mantenimiento de Mesas - La Mesa POS</title>

    <jsp:include page="/includes/topbar.jsp">
        <jsp:param name="soloRecursos" value="true" />
    </jsp:include>

    <style>
        .fila-mesa[hidden], #sin-resultados[hidden] {
            display: none !important;
        }

        #modal-mesa {
            margin: auto;
            width: calc(100% - 2rem);
            max-height: calc(100dvh - 2rem);
        }

        #modal-mesa::backdrop {
            background-color: rgba(0, 0, 0, 0.45);
        }
    </style>
</head>

<body class="mesa-pagina bg-surface text-on-surface font-body antialiased">
    <div class="mesa-marco min-h-screen flex flex-col lg:flex-row">

        <jsp:include page="/includes/sidebar.jsp">
            <jsp:param name="activePage" value="mesas" />
        </jsp:include>

        <div class="flex-1 flex flex-col min-w-0">

            <jsp:include page="/includes/topbar.jsp">
                <jsp:param name="soloRecursos" value="false" />
                <jsp:param name="pageTitle" value="<%=titulo%>" />
            </jsp:include>

            <main class="flex-1 p-6 flex flex-col gap-5">

                <!-- Indicadores -->
                <section class="grid grid-cols-1 sm:grid-cols-3 gap-4">

                    <div class="bg-surface-card rounded-md border border-outline
                        shadow-sm p-4 flex items-center justify-between">
                        <div>
                            <p class="text-label-md text-on-surface-variant">Total de Mesas</p>
                            <p class="text-2xl font-bold mt-1"><%=mesas.size()%></p>
                        </div>
                        <div class="w-10 h-10 rounded bg-surface-muted
                            flex items-center justify-center">
                            <span class="material-symbols-outlined">table_restaurant</span>
                        </div>
                    </div>

                    <div class="bg-surface-card rounded-md border border-outline
                        shadow-sm p-4 flex items-center justify-between">
                        <div>
                            <p class="text-label-md text-on-surface-variant">Libres</p>
                            <p class="text-2xl font-bold text-success mt-1"><%=libres%></p>
                        </div>
                        <div class="w-10 h-10 rounded bg-success-container
                            text-on-success-container flex items-center justify-center">
                            <span class="material-symbols-outlined">check_circle</span>
                        </div>
                    </div>

                    <div class="bg-surface-card rounded-md border border-outline
                        shadow-sm p-4 flex items-center justify-between">
                        <div>
                            <p class="text-label-md text-on-surface-variant">Ocupadas</p>
                            <p class="text-2xl font-bold text-error mt-1"><%=ocupadas%></p>
                        </div>
                        <div class="w-10 h-10 rounded bg-error-container
                            text-on-error-container flex items-center justify-center">
                            <span class="material-symbols-outlined">restaurant</span>
                        </div>
                    </div>
                </section>

                <!-- Filtro y nueva mesa -->
                <section class="bg-surface-card rounded-md border border-outline
                    shadow-sm p-4 flex flex-wrap items-center justify-between gap-4">

                    <div class="flex items-center gap-2">
                        <label for="filtro-estado"
                            class="font-label text-label-md text-on-surface-variant">
                            Estado:
                        </label>

                        <select id="filtro-estado"
                            class="rounded bg-surface border border-outline-strong
                            px-3 py-2 text-body-md focus:border-primary focus:ring-primary">
                            <option value="">Todas</option>

                            <% for (String estado : estados) { %>
                                <option value="<%=html(estado)%>"><%=html(estado)%></option>
                            <% } %>
                        </select>
                    </div>

                    <a href="<%=ruta%>/mesas.jsp?nuevo=1"
                        class="inline-flex items-center justify-center gap-1.5 px-4 py-2.5
                        rounded bg-primary text-on-primary hover:bg-primary-hover shadow-sm">
                        <span class="material-symbols-outlined text-[18px]">add</span>
                        <span class="font-label text-label-lg">Nueva Mesa</span>
                    </a>
                </section>

                <!-- Mensajes -->
                <% if (mensaje != null) { %>
                    <p role="status" class="rounded bg-success-container
                        text-on-success-container p-3">
                        <%=html(mensaje)%>
                    </p>
                <% } %>

                <% if (error != null && formulario == null) { %>
                    <p role="alert" class="rounded bg-error-container
                        text-on-error-container p-3">
                        <%=html(error)%>
                    </p>
                <% } %>

                <!-- Listado de mesas -->
                <section class="bg-surface-card rounded-md border border-outline
                    shadow-sm overflow-hidden">

                    <div class="overflow-x-auto">
                        <table class="w-full text-left border-collapse">
                            <thead>
                                <tr class="bg-surface border-b border-outline
                                    font-label text-label-md text-on-surface-variant">
                                    <th scope="col" class="px-5 py-3.5">Número de Mesa</th>
                                    <th scope="col" class="px-5 py-3.5">Capacidad</th>
                                    <th scope="col" class="px-5 py-3.5">Estado</th>
                                    <th scope="col" class="px-5 py-3.5 text-right">Acciones</th>
                                </tr>
                            </thead>

                            <tbody class="divide-y divide-outline">

                                <% for (Mesa mesa : mesas) {
                                    boolean paraLlevar = "Para Llevar".equalsIgnoreCase(mesa.getNumeroMesa());
                                    boolean ocupada = "Ocupada".equals(mesa.getEstado());
                                %>

                                <tr class="fila-mesa hover:bg-surface"
                                    data-estado="<%=html(mesa.getEstado())%>">

                                    <td class="px-5 py-3.5 font-title text-title-md">
                                        <%=html(mesa.getNumeroMesa())%>
                                    </td>

                                    <td class="px-5 py-3.5 text-body-md text-on-surface-variant">
                                        <%=paraLlevar ? "Mostrador" : mesa.getCapacidad() + " personas"%>
                                    </td>

                                    <td class="px-5 py-3.5">
                                        <span class="inline-flex items-center px-2.5 py-0.5
                                            rounded-full font-label text-label-md
                                            <%=colorEstado(mesa.getEstado())%>">
                                            <%=html(mesa.getEstado())%>
                                        </span>
                                    </td>

                                    <td class="px-5 py-3.5 text-right">

                                        <% if (paraLlevar) { %>

                                            <span class="text-body-sm text-on-surface-variant">
                                                Registro del sistema
                                            </span>

                                        <% } else { %>

                                            <div class="inline-flex items-center gap-1.5">

                                                <a href="<%=ruta%>/mesas.jsp?editar=<%=mesa.getIdMesa()%>"
                                                    class="inline-flex items-center gap-1 px-2.5 py-1.5
                                                    rounded bg-surface-muted text-on-surface hover:bg-outline">
                                                    <span class="material-symbols-outlined text-[16px]">edit</span>
                                                    <span class="font-label text-label-md">Editar</span>
                                                </a>

                                                <form method="post" action="<%=ruta%>/mesas.jsp"
                                                    onsubmit="return confirm('¿Estás seguro de eliminar esta mesa?');">

                                                    <input type="hidden" name="token" value="<%=token%>">
                                                    <input type="hidden" name="id" value="<%=mesa.getIdMesa()%>">
                                                    <input type="hidden" name="accion" value="eliminar">

                                                    <button type="submit"
                                                        <%=ocupada ? "disabled" : ""%>
                                                        title="<%=ocupada ? "No se puede eliminar una mesa ocupada" : "Eliminar mesa"%>"
                                                        aria-label="Eliminar mesa"
                                                        class="inline-flex items-center justify-center w-8 h-8
                                                        rounded text-on-surface-variant hover:bg-error-container
                                                        hover:text-on-error-container disabled:opacity-40
                                                        disabled:cursor-not-allowed">
                                                        <span class="material-symbols-outlined text-[18px]">delete</span>
                                                    </button>
                                                </form>
                                            </div>

                                        <% } %>
                                    </td>
                                </tr>

                                <% } %>

                                <tr id="sin-resultados" <%=mesas.isEmpty() ? "" : "hidden"%>>
                                    <td colspan="4" class="px-5 py-8 text-center
                                        text-body-md text-on-surface-variant">
                                        No se encontraron mesas.
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>

                    <footer class="px-5 py-3 bg-surface border-t border-outline
                        flex flex-wrap items-center justify-between gap-2">
                        <span id="contador-mesas" class="text-body-sm text-on-surface-variant">
                            Mostrando <%=mesas.size()%> mesas
                        </span>
                        <span class="text-body-sm text-on-surface-variant">
                            Salón principal y barra
                        </span>
                    </footer>
                </section>
            </main>
        </div>
    </div>

    <!-- Modal de registro y edición -->
    <% if (formulario != null) {
        boolean mesaOcupada = editar && "Ocupada".equals(formulario.getEstado());
    %>

    <dialog id="modal-mesa" aria-labelledby="titulo-modal"
        class="max-w-md bg-surface-card text-on-surface rounded-md
        border border-outline shadow-lg overflow-y-auto">

        <header class="px-6 py-4 border-b border-outline
            flex items-center justify-between gap-4">

            <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded bg-primary-container text-on-primary-container
                    flex items-center justify-center">
                    <span class="material-symbols-outlined">table_restaurant</span>
                </div>

                <div class="flex flex-col">
                    <h2 id="titulo-modal" class="font-headline text-headline-md">
                        <%=editar ? "Editar Mesa" : "Registrar Mesa"%>
                    </h2>
                    <span class="text-body-sm text-on-surface-variant">
                        Define el identificador, aforo y estado actual
                    </span>
                </div>
            </div>

            <a href="<%=ruta%>/mesas.jsp" aria-label="Cerrar modal"
                class="w-8 h-8 rounded flex items-center justify-center hover:bg-surface-muted">
                <span class="material-symbols-outlined text-[20px]">close</span>
            </a>
        </header>

        <form method="post" action="<%=ruta%>/mesas.jsp" class="p-6 flex flex-col gap-4">

            <input type="hidden" name="token" value="<%=token%>">
            <input type="hidden" name="accion" value="guardar">

            <% if (editar) { %>
                <input type="hidden" name="id" value="<%=formulario.getIdMesa()%>">
            <% } %>

            <% if (error != null) { %>
                <p role="alert" class="rounded bg-error-container text-on-error-container p-3">
                    <%=html(error)%>
                </p>
            <% } %>

            <!-- Número de mesa -->
            <div class="flex flex-col gap-1.5">
                <label for="numeroMesa" class="font-label text-label-md">Número de Mesa</label>

                <input type="text" id="numeroMesa" name="numeroMesa"
                    maxlength="20" required placeholder="Mesa 08"
                    value="<%=html(formulario.getNumeroMesa())%>"
                    class="<%=claseCampo%>">
            </div>

            <!-- Capacidad y estado -->
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">

                <div class="flex flex-col gap-1.5">
                    <label for="capacidad" class="font-label text-label-md">Capacidad</label>

                    <input type="number" id="capacidad" name="capacidad"
                        min="1" max="2147483647" step="1" required placeholder="4"
                        value="<%=formulario.getCapacidad() > 0
                            ? String.valueOf(formulario.getCapacidad()) : ""%>"
                        class="<%=claseCampo%>">
                </div>

                <div class="flex flex-col gap-1.5">
                    <label for="estado" class="font-label text-label-md">Estado</label>

                    <select id="estado" name="estado" required class="<%=claseCampo%>">

                        <% for (String estado : estados) {
                            boolean seleccionado = estado.equals(formulario.getEstado());
                            boolean deshabilitado = mesaOcupada
                                    ? !"Ocupada".equals(estado)
                                    : "Ocupada".equals(estado);
                        %>

                            <option value="<%=html(estado)%>"
                                <%=seleccionado ? "selected" : ""%>
                                <%=deshabilitado ? "disabled" : ""%>>
                                <%=html(estado)%>
                            </option>

                        <% } %>
                    </select>
                </div>
            </div>

            <% if (mesaOcupada) { %>
                <p class="text-body-sm text-on-surface-variant">
                    El estado de ocupación se gestiona desde el módulo de pedidos.
                </p>
            <% } %>

            <!-- Botones -->
            <footer class="pt-4 mt-1 border-t border-outline
                flex items-center justify-end gap-3">

                <a href="<%=ruta%>/mesas.jsp"
                    class="px-5 py-2.5 rounded bg-surface-card border border-outline-strong
                    hover:bg-surface-muted font-label text-label-lg">
                    Cancelar
                </a>

                <button type="submit"
                    class="inline-flex items-center gap-1.5 px-5 py-2.5 rounded
                    bg-primary text-on-primary hover:bg-primary-hover shadow-sm">
                    <span class="material-symbols-outlined text-[18px]">save</span>
                    <span class="font-label text-label-lg">Guardar Mesa</span>
                </button>
            </footer>
        </form>
    </dialog>

    <% } %>

    <script type="text/javascript">
        const filtroEstado = document.getElementById("filtro-estado");
        const filas = document.querySelectorAll(".fila-mesa");
        const contador = document.getElementById("contador-mesas");
        const sinResultados = document.getElementById("sin-resultados");
        const modal = document.getElementById("modal-mesa");

        // Filtrar mesas por estado
        function filtrarMesas() {
            const estado = filtroEstado.value;
            let cantidad = 0;

            filas.forEach(function(fila) {
                fila.hidden = estado !== "" && fila.dataset.estado !== estado;

                if (!fila.hidden) {
                    cantidad++;
                }
            });

            contador.textContent = "Mostrando " + cantidad + " mesas";
            sinResultados.hidden = cantidad !== 0;
        }

        filtroEstado.addEventListener("change", filtrarMesas);

        // Abrir y cerrar modal
        if (modal) {
            modal.showModal();

            modal.addEventListener("cancel", function(evento) {
                evento.preventDefault();
                window.location.href = "mesas.jsp";
            });
        }
    </script>
</body>
</html>
