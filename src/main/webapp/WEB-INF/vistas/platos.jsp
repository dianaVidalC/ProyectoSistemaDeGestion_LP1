<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
    import="java.util.List,java.util.Locale,entidades.Plato,entidades.Categoria" %>

<%!
    private String html(Object valor) {
        if (valor == null) {
            return "";
        }
        return valor.toString().replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }

    private String seleccionado(Object actual, Object opcion) {
        return String.valueOf(opcion).equals(String.valueOf(actual)) ? " selected" : "";
    }

    private String imagen(String nombre) {
        if (nombre == null || !nombre.matches("(platos/)?[a-zA-Z0-9_-]+\\.(jpg|jpeg|png|webp)")) {
            return "default_dish.jpg";
        }
        return nombre;
    }
%>

<%
    List<Plato> platos = (List<Plato>) request.getAttribute("platos");
    List<Categoria> categorias = (List<Categoria>) request.getAttribute("categorias");
    Plato formulario = (Plato) request.getAttribute("formularioPlato");

    String error = (String) request.getAttribute("errorPlato");
    String mensaje = (String) request.getAttribute("mensajePlato");
    String titulo = "Mantenimiento de Platos";
    String ruta = request.getContextPath();
    String token = html(session.getAttribute("tokenPlatos"));

    boolean editar = formulario != null && formulario.getIdPlato() > 0;

    String claseCampo = "w-full rounded bg-surface border border-outline-strong "
            + "px-3 py-2 text-body-md focus:border-primary focus:ring-1 focus:ring-primary";
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mantenimiento de Platos - La Mesa POS</title>

    <jsp:include page="/includes/topbar.jsp">
        <jsp:param name="soloRecursos" value="true" />
    </jsp:include>

    <style>
        .fila-plato[hidden], .fila-plato [hidden],
        #sin-resultados[hidden], #modal-plato [hidden] {
            display: none !important;
        }

        #modal-plato {
            margin: auto;
            width: calc(100% - 2rem);
            max-height: calc(100dvh - 2rem);
        }

        #modal-plato::backdrop {
            background-color: rgba(0, 0, 0, 0.45);
        }
    </style>
</head>

<body class="mesa-pagina bg-surface text-on-surface font-body antialiased">
    <div class="mesa-marco min-h-screen flex flex-col lg:flex-row">

        <jsp:include page="/includes/sidebar.jsp">
            <jsp:param name="activePage" value="platos" />
        </jsp:include>

        <div class="flex-1 flex flex-col min-w-0">

            <jsp:include page="/includes/topbar.jsp">
                <jsp:param name="soloRecursos" value="false" />
                <jsp:param name="pageTitle" value="<%=titulo%>" />
            </jsp:include>

            <main class="flex-1 p-6 flex flex-col gap-5">

                <!-- Filtros -->
                <section class="bg-surface-card rounded-md border border-outline shadow-sm
                    p-4 flex flex-wrap items-center justify-between gap-4">

                    <div class="flex flex-wrap items-center gap-3">

                        <div class="relative flex items-center w-full sm:w-64">
                            <span class="material-symbols-outlined text-[20px] text-on-surface-variant
                                absolute left-3 pointer-events-none">search</span>

                            <input type="search" id="buscar-plato"
                                placeholder="Buscar código o nombre..." maxlength="100"
                                class="w-full pl-10 pr-4 py-2 rounded bg-surface border
                                border-outline-strong text-body-md focus:border-primary
                                focus:ring-1 focus:ring-primary focus:outline-none">
                        </div>

                        <div class="flex items-center gap-2">
                            <label for="filtro-categoria"
                                class="font-label text-label-md text-on-surface-variant">Categoría:</label>

                            <select id="filtro-categoria"
                                class="rounded bg-surface border border-outline-strong px-3 py-2
                                text-body-md focus:border-primary focus:ring-1 focus:ring-primary">

                                <option value="">Todas las categorías</option>

                                <% for (Categoria categoria : categorias) { %>
                                    <option value="<%=categoria.getIdCategoria()%>">
                                        <%=html(categoria.getNombre())%>
                                    </option>
                                <% } %>
                            </select>
                        </div>
                    </div>

                    <a href="<%=ruta%>/platos.jsp?nuevo=1"
                        class="inline-flex items-center justify-center gap-1.5 px-4 py-2.5
                        rounded bg-primary text-on-primary hover:bg-primary-hover shadow-sm">
                        <span class="material-symbols-outlined text-[18px]">add</span>
                        <span class="font-label text-label-lg">Nuevo Plato</span>
                    </a>
                </section>

                <!-- Mensajes -->
                <% if (mensaje != null) { %>
                    <p role="status" class="rounded bg-success-container text-on-success-container p-3">
                        <%=html(mensaje)%>
                    </p>
                <% } %>

                <% if (error != null && formulario == null) { %>
                    <p role="alert" class="rounded bg-error-container text-on-error-container p-3">
                        <%=html(error)%>
                    </p>
                <% } %>

                <!-- Listado de platos -->
                <section class="bg-surface-card rounded-md border border-outline shadow-sm overflow-hidden">
                    <div class="overflow-x-auto">
                        <table class="w-full text-left border-collapse">
                            <thead>
                                <tr class="bg-surface border-b border-outline
                                    font-label text-label-md text-on-surface-variant">

                                    <th scope="col" class="px-5 py-3.5">Código</th>
                                    <th scope="col" class="px-5 py-3.5">Nombre</th>
                                    <th scope="col" class="px-5 py-3.5">Categoría</th>
                                    <th scope="col" class="px-5 py-3.5">Precio (S/.)</th>
                                    <th scope="col" class="px-5 py-3.5">Estado</th>
                                    <th scope="col" class="px-5 py-3.5 text-right">Acciones</th>
                                </tr>
                            </thead>

                            <tbody id="tabla-platos" class="divide-y divide-outline">

                                <% for (Plato plato : platos) {
                                    String colorEstado = "Disponible".equals(plato.getEstado())
                                            ? "bg-success-container text-on-success-container"
                                            : "bg-error-container text-on-error-container";
                                %>

                                <tr class="fila-plato hover:bg-surface"
                                    data-codigo="<%=html(plato.getCodigo())%>"
                                    data-nombre="<%=html(plato.getNombre())%>"
                                    data-categoria="<%=plato.getIdCategoria()%>">

                                    <td class="px-5 py-3.5 font-label text-label-md text-on-surface-variant">
                                        <%=html(plato.getCodigo())%>
                                    </td>

                                    <td class="px-5 py-3.5">
                                        <div class="flex items-center gap-3">
                                            <img src="<%=ruta%>/img/<%=imagen(plato.getImagenUrl())%>"
                                                alt="<%=html(plato.getNombre())%>"
                                                class="w-11 h-11 rounded object-cover border border-outline"
                                                onerror="this.hidden=true; this.nextElementSibling.hidden=false;">

                                            <span hidden class="w-11 h-11 rounded bg-surface-muted
                                                flex items-center justify-center">
                                                <span class="material-symbols-outlined
                                                    text-on-surface-variant">restaurant</span>
                                            </span>

                                            <span class="font-title text-title-md">
                                                <%=html(plato.getNombre())%>
                                            </span>
                                        </div>
                                    </td>

                                    <td class="px-5 py-3.5 text-body-md text-on-surface-variant">
                                        <%=html(plato.getNombreCategoria())%>
                                    </td>

                                    <td class="px-5 py-3.5 font-title text-title-md tabular-nums">
                                        S/ <%=String.format(Locale.US, "%.2f", plato.getPrecio())%>
                                    </td>

                                    <td class="px-5 py-3.5">
                                        <span class="inline-flex items-center px-2.5 py-0.5 rounded-full
                                            font-label text-label-md <%=colorEstado%>">
                                            <%=html(plato.getEstado())%>
                                        </span>
                                    </td>

                                    <td class="px-5 py-3.5 text-right">
                                        <div class="inline-flex items-center gap-1.5">

                                            <a href="<%=ruta%>/platos.jsp?editar=<%=plato.getIdPlato()%>"
                                                class="inline-flex items-center gap-1 px-2.5 py-1.5
                                                rounded bg-surface-muted text-on-surface hover:bg-outline">
                                                <span class="material-symbols-outlined text-[16px]">edit</span>
                                                <span class="font-label text-label-md">Editar</span>
                                            </a>

                                            <form method="post" action="<%=ruta%>/platos.jsp"
                                                onsubmit="return confirm('¿Estás seguro de eliminar este plato?');">

                                                <input type="hidden" name="token" value="<%=token%>">
                                                <input type="hidden" name="id" value="<%=plato.getIdPlato()%>">
                                                <input type="hidden" name="accion" value="eliminar">

                                                <button type="submit" title="Eliminar plato"
                                                    aria-label="Eliminar plato"
                                                    class="inline-flex items-center justify-center w-8 h-8
                                                    rounded text-on-surface-variant hover:bg-error-container
                                                    hover:text-on-error-container">
                                                    <span class="material-symbols-outlined text-[18px]">delete</span>
                                                </button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>

                                <% } %>

                                <tr id="sin-resultados" <%=platos.isEmpty() ? "" : "hidden"%>>
                                    <td colspan="6" class="px-5 py-8 text-center
                                        text-body-md text-on-surface-variant">
                                        No se encontraron platos.
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>

                    <footer class="px-5 py-3 bg-surface border-t border-outline
                        flex flex-wrap items-center justify-between gap-2">
                        <span id="contador-platos" class="text-body-sm text-on-surface-variant">
                            Mostrando <%=platos.size()%> platos
                        </span>
                        <span class="text-body-sm text-on-surface-variant">
                            Carta vigente • Precios incluyen IGV
                        </span>
                    </footer>
                </section>
            </main>
        </div>
    </div>

    <!-- Modal de registro y edición -->
    <% if (formulario != null) { %>

    <dialog id="modal-plato" aria-labelledby="titulo-modal"
        class="max-w-lg bg-surface-card text-on-surface rounded-md
        border border-outline shadow-lg overflow-y-auto">

        <header class="px-6 py-4 border-b border-outline flex items-center justify-between gap-4">
            <div class="flex items-center gap-2.5">
                <div class="w-9 h-9 rounded bg-primary-container text-on-primary-container
                    flex items-center justify-center">
                    <span class="material-symbols-outlined">lunch_dining</span>
                </div>

                <div class="flex flex-col">
                    <h2 id="titulo-modal" class="font-headline text-headline-md">
                        <%=editar ? "Editar Plato" : "Registrar Plato"%>
                    </h2>
                    <span class="text-body-sm text-on-surface-variant">
                        Completa los datos del plato para la carta del día
                    </span>
                </div>
            </div>

            <a href="<%=ruta%>/platos.jsp" aria-label="Cerrar modal"
                class="w-8 h-8 rounded flex items-center justify-center hover:bg-surface-muted">
                <span class="material-symbols-outlined text-[20px]">close</span>
            </a>
        </header>

        <form id="form-plato" method="post" action="<%=ruta%>/platos.jsp"
            enctype="multipart/form-data" class="p-6 flex flex-col gap-4">

            <input type="hidden" name="token" value="<%=token%>">
            <input type="hidden" name="accion" value="guardar">

            <% if (editar) { %>
                <input type="hidden" name="id" value="<%=formulario.getIdPlato()%>">
            <% } %>

            <% if (error != null) { %>
                <p role="alert" class="rounded bg-error-container text-on-error-container p-3">
                    <%=html(error)%>
                </p>
            <% } %>

            <!-- Código y estado -->
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div class="flex flex-col gap-1.5">
                    <label for="codigo" class="font-label text-label-md">Código</label>
                    <input type="text" id="codigo" name="codigo" maxlength="15" required
                        placeholder="PLT-001" value="<%=html(formulario.getCodigo())%>"
                        class="<%=claseCampo%>">
                </div>

                <div class="flex flex-col gap-1.5">
                    <label for="estado" class="font-label text-label-md">Estado</label>
                    <select id="estado" name="estado" required class="<%=claseCampo%>">
                        <option value="Disponible" <%=seleccionado(formulario.getEstado(), "Disponible")%>>
                            Disponible
                        </option>
                        <option value="Agotado" <%=seleccionado(formulario.getEstado(), "Agotado")%>>
                            Agotado
                        </option>
                    </select>
                </div>
            </div>

            <!-- Nombre -->
            <div class="flex flex-col gap-1.5">
                <label for="nombre" class="font-label text-label-md">Nombre del Plato</label>
                <input type="text" id="nombre" name="nombre" maxlength="100" required
                    placeholder="Nombre del plato" value="<%=html(formulario.getNombre())%>"
                    class="<%=claseCampo%>">
            </div>

            <!-- Categoría y precio -->
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div class="flex flex-col gap-1.5">
                    <label for="categoria" class="font-label text-label-md">Categoría</label>
                    <select id="categoria" name="categoria" required class="<%=claseCampo%>">
                        <option value="">Seleccionar categoría</option>

                        <% for (Categoria categoria : categorias) { %>
                            <option value="<%=categoria.getIdCategoria()%>"
                                <%=seleccionado(formulario.getIdCategoria(), categoria.getIdCategoria())%>>
                                <%=html(categoria.getNombre())%>
                            </option>
                        <% } %>
                    </select>
                </div>

                <div class="flex flex-col gap-1.5">
                    <label for="precio" class="font-label text-label-md">Precio (S/.)</label>
                    <input type="number" id="precio" name="precio" min="0.01" max="99999999.99"
                        step="0.01" required placeholder="0.00"
                        value="<%=formulario.getPrecio() > 0
                            ? String.format(Locale.US, "%.2f", formulario.getPrecio()) : ""%>"
                        class="<%=claseCampo%>">
                </div>
            </div>

            <!-- Imagen -->
            <div class="flex flex-col gap-1.5">
                <label for="imagen" class="font-label text-label-md">Imagen del Plato</label>

                <div class="flex items-center gap-3 p-3 rounded bg-surface border border-outline">

                    <img id="imagen-preview" src="<%=ruta%>/img/<%=imagen(formulario.getImagenUrl())%>"
                        alt="Imagen del plato" class="w-16 h-16 rounded object-cover"
                        onerror="this.hidden=true; this.nextElementSibling.hidden=false;">

                    <span id="imagen-respaldo" hidden class="w-16 h-16 rounded
                        bg-surface-muted flex items-center justify-center">
                        <span class="material-symbols-outlined text-[28px] text-on-surface-variant">
                            restaurant
                        </span>
                    </span>

                    <div class="flex-1 flex flex-col min-w-0">
                        <span id="nombre-imagen" class="text-body-sm break-all">
                            <%=html(imagen(formulario.getImagenUrl()))%>
                        </span>
                        <span class="text-label-sm text-on-surface-variant">
                            JPG o PNG recomendado (4:3, máx. 2 MB)
                        </span>
                    </div>

                    <input type="file" id="imagen" name="imagen" accept=".jpg,.jpeg,.png" hidden>

                    <button type="button" onclick="document.getElementById('imagen').click()"
                        class="px-3 py-2 rounded border border-outline-strong bg-surface-card
                        text-label-md hover:bg-surface-muted">
                        Cambiar foto
                    </button>
                </div>

                <span id="error-imagen" class="text-sm text-red-600" role="alert" hidden></span>
            </div>

            <!-- Acciones -->
            <footer class="pt-4 mt-1 border-t border-outline flex items-center justify-end gap-3">

                <a href="<%=ruta%>/platos.jsp" class="px-5 py-2.5 rounded bg-surface-card
                    border border-outline-strong hover:bg-surface-muted font-label text-label-lg">
                    Cancelar
                </a>

                <button type="submit" class="inline-flex items-center gap-1.5 px-5 py-2.5
                    rounded bg-primary text-on-primary hover:bg-primary-hover shadow-sm">
                    <span class="material-symbols-outlined text-[18px]">save</span>
                    <span class="font-label text-label-lg">Guardar Plato</span>
                </button>
            </footer>
        </form>
    </dialog>

    <% } %>

    <script type="text/javascript">
        const buscador = document.getElementById("buscar-plato");
        const filtroCategoria = document.getElementById("filtro-categoria");
        const filas = document.querySelectorAll(".fila-plato");
        const contador = document.getElementById("contador-platos");
        const sinResultados = document.getElementById("sin-resultados");
        const modal = document.getElementById("modal-plato");

        // Búsqueda y filtro por categoría
        function normalizar(texto) {
            return texto.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
        }

        function filtrarPlatos() {
            const texto = normalizar(buscador.value.trim());
            const categoria = filtroCategoria.value;
            let cantidad = 0;

            filas.forEach(function(fila) {
                const coincideTexto = normalizar(fila.dataset.codigo).includes(texto)
                    || normalizar(fila.dataset.nombre).includes(texto);

                const coincideCategoria = categoria === ""
                    || categoria === fila.dataset.categoria;

                fila.hidden = !(coincideTexto && coincideCategoria);

                if (!fila.hidden) {
                    cantidad++;
                }
            });

            contador.textContent = "Mostrando " + cantidad + " platos";
            sinResultados.hidden = cantidad !== 0;
        }

        buscador.addEventListener("input", filtrarPlatos);
        filtroCategoria.addEventListener("change", filtrarPlatos);

        // Modal y vista previa de imagen
        if (modal) {
            modal.showModal();

            modal.addEventListener("cancel", function(evento) {
                evento.preventDefault();
                window.location.href = "platos.jsp";
            });

            const inputImagen = document.getElementById("imagen");
            const preview = document.getElementById("imagen-preview");
            const respaldo = document.getElementById("imagen-respaldo");
            const nombreImagen = document.getElementById("nombre-imagen");
            const errorImagen = document.getElementById("error-imagen");

            const imagenOriginal = preview.src;
            const nombreOriginal = nombreImagen.textContent.trim();

            function restaurarImagen(mensaje) {
                inputImagen.value = "";
                preview.hidden = false;
                respaldo.hidden = true;
                preview.src = imagenOriginal;
                nombreImagen.textContent = nombreOriginal;

                errorImagen.textContent = mensaje;
                errorImagen.hidden = mensaje === "";

                if (preview.complete && preview.naturalWidth === 0) {
                    preview.hidden = true;
                    respaldo.hidden = false;
                }
            }

            inputImagen.addEventListener("change", function() {
                const archivo = inputImagen.files[0];

                errorImagen.hidden = true;
                errorImagen.textContent = "";

                if (!archivo) {
                    restaurarImagen("");
                    return;
                }

                if (!["image/jpeg", "image/png"].includes(archivo.type)) {
                    restaurarImagen("Solo se permiten imágenes JPG o PNG.");
                    return;
                }

                if (archivo.size > 2 * 1024 * 1024) {
                    restaurarImagen("La imagen no debe superar los 2 MB.");
                    return;
                }

                const lector = new FileReader();

                lector.onload = function(evento) {
                    if (inputImagen.files[0] !== archivo) {
                        return;
                    }

                    preview.hidden = false;
                    respaldo.hidden = true;
                    preview.src = evento.target.result;
                    nombreImagen.textContent = archivo.name;
                };

                lector.onerror = function() {
                    if (inputImagen.files[0] === archivo) {
                        restaurarImagen("No se pudo leer la imagen.");
                    }
                };

                lector.readAsDataURL(archivo);
            });
        }
    </script>
</body>
</html>
