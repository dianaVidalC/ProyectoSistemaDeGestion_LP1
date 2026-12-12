<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.List,entidades.Empleado,entidades.Rol" %>
<%!
    private String html(Object valor) {
        if (valor == null) {
            return "";
        }
        return valor.toString().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }

    private String seleccionado(String actual, Object opcion) {
        return String.valueOf(opcion).equals(actual) ? " selected" : "";
    }
%>
<%
    List<Empleado> empleados = (List<Empleado>) request.getAttribute("empleados");
    List<Rol> roles = (List<Rol>) request.getAttribute("roles");
    List<String> turnos = (List<String>) request.getAttribute("turnos");
    Empleado formulario = (Empleado) request.getAttribute("formularioEmpleado");
    boolean editar = formulario != null && formulario.getIdEmpleado() > 0;
    String error = (String) request.getAttribute("errorEmpleado");
    String mensaje = (String) request.getAttribute("mensajeEmpleado");
    String tituloStitch = "Mantenimiento de Empleados";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= html(tituloStitch) %> - La Mesa POS</title>
    <jsp:include page="/includes/topbar.jsp">
        <jsp:param name="soloRecursos" value="true" />
    </jsp:include>
</head>
<body class="mesa-pagina bg-surface text-on-surface font-body antialiased">
  <div class="mesa-marco min-h-screen flex flex-col lg:flex-row">
    <jsp:include page="/includes/sidebar.jsp">
        <jsp:param name="activePage" value="empleados" />
    </jsp:include>
    <div class="flex-1 flex flex-col min-w-0">
      <jsp:include page="/includes/topbar.jsp">
          <jsp:param name="soloRecursos" value="false" />
          <jsp:param name="pageTitle" value="<%= tituloStitch %>" />
      </jsp:include>
      <main class="flex-1 p-6 flex flex-col gap-5">
        <form id="filtros-empleados" method="get" action="empleados.jsp" aria-label="Filtros y acciones de empleados" class="bg-surface-card rounded-md border border-outline shadow-sm p-4 flex flex-wrap items-center justify-between gap-4">
          <div class="flex flex-wrap items-center gap-3 flex-1">
            <!-- COMPONENT: searchbar-standard -->
            <div data-component-id="searchbar-standard" data-component-type="searchbar" data-component-variant="standard" role="search" class="relative flex items-center w-full sm:w-64">
              <span class="material-symbols-outlined text-[20px] text-on-surface-variant absolute left-3 pointer-events-none" aria-hidden="true">search</span>
              <input id="emp-search-input" name="buscar" maxlength="100" value="<%= html(request.getParameter("buscar")) %>" type="search" aria-label="Buscar por DNI o nombre" placeholder="Buscar DNI o nombre..." class="w-full pl-10 pr-4 py-2 rounded bg-surface border border-outline-strong text-body-md text-on-surface placeholder:text-on-surface-variant focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none transition-colors duration-state-change ease-state-change">
            </div>

            <!-- Filtro por Rol -->
            <div class="flex items-center gap-2">
              <label for="emp-role-filter" class="font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Rol:</label>
              <select id="emp-role-filter" name="rol" class="rounded bg-surface border border-outline-strong px-3 py-2 font-body text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                <option value="">Todos</option>
                <% for (Rol rol : roles) { %><option value="<%= rol.getIdRol() %>"<%= seleccionado(request.getParameter("rol"), rol.getIdRol()) %>><%= html(rol.getNombre()) %></option><% } %>
              </select>
            </div>

            <!-- Filtro por Turno -->
            <div class="flex items-center gap-2">
              <label for="emp-shift-filter" class="font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Turno:</label>
              <select id="emp-shift-filter" name="turno" class="rounded bg-surface border border-outline-strong px-3 py-2 font-body text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                <option value="">Todos</option>
                <% for (String turno : turnos) { %><option<%= seleccionado(request.getParameter("turno"), turno) %>><%= html(turno) %></option><% } %>
              </select>
            </div>
          </div>

          <!-- Botón + Nuevo Empleado -->
          <!-- COMPONENT: button-with-icon -->
          <button class="sr-only" type="submit">Filtrar</button>
          <a href="empleados.jsp?nuevo=1" id="btn-new-employee" data-modal-empleado data-component-id="button-with-icon" data-component-type="button" data-component-variant="with-icon" class="shrink-0 inline-flex items-center justify-center gap-1.5 px-4 py-2.5 rounded bg-primary text-on-primary hover:bg-primary-hover transition-colors duration-state-change ease-state-change shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2">
            <span class="material-symbols-outlined text-[18px]" aria-hidden="true">person_add</span>
            <span class="font-label text-label-lg" data-design-text-token="label-lg">+ Nuevo Empleado</span>
          </a>
        </form>
        <% if (mensaje != null) { %><p role="status" class="rounded bg-success-container text-on-success-container p-3"><%= html(mensaje) %></p><% } %>
        <% if (error != null && formulario == null) { %><p role="alert" class="rounded bg-error-container text-on-error-container p-3"><%= html(error) %></p><% } %>
        <section id="lista-empleados" aria-label="Listado de empleados" class="bg-surface-card rounded-md border border-outline shadow-sm overflow-hidden">
          <div class="overflow-x-auto">
            <table class="w-full text-left border-collapse">
              <thead>
                <tr class="bg-surface border-b border-outline">
                  <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">DNI</th>
                  <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Nombres y Apellidos</th>
                  <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Usuario</th>
                  <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Rol</th>
                  <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Turno</th>
                  <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Estado</th>
                  <th scope="col" class="px-5 py-3.5 font-label text-label-md text-on-surface-variant text-right" data-design-text-token="label-md">Acciones</th>
                </tr>
              </thead>
              <tbody id="employees-table-body" class="divide-y divide-outline">
                  <% if (empleados.isEmpty()) { %>
                    <tr><td colspan="7" class="px-5 py-8 text-center font-body text-body-md text-on-surface-variant">No se encontraron empleados con los filtros aplicados.</td></tr>
                  <% } %>
                  <% for (Empleado empleado : empleados) {
                      boolean activo = "Activo".equals(empleado.getEstado());
                      String rolColor = switch (empleado.getNombreRol()) {
                          case "Administrador" -> "bg-primary-container text-on-primary-container";
                          case "Cajero" -> "bg-warning-container text-on-warning-container";
                          case "Mozo" -> "bg-secondary-container text-on-secondary-container";
                          default -> "bg-surface-muted text-on-surface-muted";
                      };
                  %>
                    <tr class="hover:bg-surface transition-colors duration-state-change ease-state-change">
                      <td class="px-5 py-3.5 font-label text-label-md text-on-surface-variant tabular-nums"><%= html(empleado.getDni()) %></td>
                      <td class="px-5 py-3.5 font-title text-title-md text-on-surface"><%= html(empleado.getNombreCompleto()) %></td>
                      <td class="px-5 py-3.5 font-body text-body-md text-on-surface-variant"><%= html(empleado.getUsuario()) %></td>
                      <td class="px-5 py-3.5"><span class="inline-flex items-center px-2.5 py-0.5 rounded-full font-label text-label-md <%= rolColor %>"><%= html(empleado.getNombreRol()) %></span></td>
                      <td class="px-5 py-3.5 font-body text-body-md text-on-surface"><%= html(empleado.getTurno()) %></td>
                      <td class="px-5 py-3.5"><span class="inline-flex items-center px-2.5 py-0.5 rounded-full font-label text-label-md <%= activo ? "bg-success-container text-on-success-container" : "bg-surface-muted text-on-surface-muted" %>"><%= html(empleado.getEstado()) %></span></td>
                      <td class="px-5 py-3.5 text-right">
                        <div class="inline-flex items-center gap-1.5">
                          <a href="empleados.jsp?editar=<%= empleado.getIdEmpleado() %>" data-modal-empleado class="inline-flex items-center gap-1 px-2.5 py-1.5 rounded bg-surface-muted text-on-surface hover:bg-outline">
                            <span class="material-symbols-outlined text-[16px]" aria-hidden="true">edit</span><span class="font-label text-label-md">Editar</span>
                          </a>
                          <% if (activo && !empleado.getUsuario().equals(session.getAttribute("username"))) { %>
                            <form method="post" action="empleados.jsp" data-baja-empleado>
                              <input type="hidden" name="token" value="<%= html(session.getAttribute("tokenEmpleados")) %>">
                              <input type="hidden" name="id" value="<%= empleado.getIdEmpleado() %>">
                              <button type="submit" name="accion" value="desactivar" title="Desactivar" aria-label="Desactivar a <%= html(empleado.getNombreCompleto()) %>" class="inline-flex items-center justify-center w-8 h-8 rounded text-on-surface-variant hover:bg-error-container hover:text-on-error-container">
                                <span class="material-symbols-outlined text-[18px]" aria-hidden="true">delete</span>
                              </button>
                            </form>
                          <% } %>
                        </div>
                      </td>
                    </tr>
                  <% } %>
              </tbody>
            </table>
          </div>
          <footer class="px-5 py-3 bg-surface border-t border-outline flex items-center justify-between">
            <span id="employees-count-label" class="font-body text-body-sm text-on-surface-variant tabular-nums" data-design-text-token="body-sm">Mostrando <%= empleados.size() %> empleados</span>
            <span class="font-body text-body-sm text-on-surface-variant" data-design-text-token="body-sm">Personal registrado en sistema</span>
          </footer>
        </section>
      </main>
    </div>
  </div>
<% if (formulario != null) { %>
    <dialog id="employee-modal" aria-labelledby="modal-emp-heading" class="w-[calc(100%-2rem)] max-w-xl max-h-[calc(100dvh-2rem)] bg-surface-card text-on-surface-card rounded-md border border-outline shadow-lg overflow-y-auto">
      <!-- Cabecera del Modal -->
      <header class="px-6 py-4 border-b border-outline flex items-center justify-between gap-4">
        <div class="flex items-center gap-2.5">
          <div class="w-9 h-9 rounded bg-primary-container text-on-primary-container flex items-center justify-center shrink-0">
            <span class="material-symbols-outlined text-[20px]" aria-hidden="true">person_add</span>
          </div>
          <div class="flex flex-col">
            <h1 id="modal-emp-heading" class="font-headline text-headline-md text-on-surface" data-design-text-token="headline-md"><%= editar ? "Editar Empleado" : "Registrar Empleado" %></h1>
            <span class="font-body text-body-sm text-on-surface-variant" data-design-text-token="body-sm">Completa los datos personales, acceso y turno del colaborador</span>
          </div>
        </div>
        <!-- COMPONENT: button-icon -->
        <button data-component-id="button-icon" data-component-type="button" data-component-variant="icon" type="button" aria-label="Cerrar ventana" data-cerrar-empleado class="inline-flex items-center justify-center w-8 h-8 rounded text-on-surface-variant hover:bg-surface-muted transition-colors duration-state-change ease-state-change">
          <span class="material-symbols-outlined text-[20px]" aria-hidden="true">close</span>
        </button>
      </header>

      <!-- Cuerpo del Formulario -->
      <form class="p-6 flex flex-col gap-4" method="post" action="empleados.jsp">
        <input type="hidden" name="token" value="<%= html(session.getAttribute("tokenEmpleados")) %>">
        <% if (editar) { %><input type="hidden" name="id" value="<%= formulario.getIdEmpleado() %>"><% } %>
        <% if (error != null) { %><p role="alert" class="rounded bg-error-container text-on-error-container p-3"><%= html(error) %></p><% } %>
        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div class="flex flex-col gap-1.5">
            <label for="emp-dni" class="font-label text-label-md text-on-surface" data-design-text-token="label-md">DNI</label>
            <input id="emp-dni" name="dni" type="text" required inputmode="numeric" pattern="[0-9]{8}" maxlength="8" value="<%= html(formulario.getDni()) %>" class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface tabular-nums focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
          </div>
          <div class="flex flex-col gap-1.5">
            <label for="emp-status" class="font-label text-label-md text-on-surface" data-design-text-token="label-md">Estado</label>
            <select id="emp-status" name="estado" class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
              <option value="Activo"<%= seleccionado(formulario.getEstado(), "Activo") %>>Activo</option>
              <option value="Inactivo"<%= seleccionado(formulario.getEstado(), "Inactivo") %>>Inactivo</option>
            </select>
          </div>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div class="flex flex-col gap-1.5">
            <label for="emp-first-name" class="font-label text-label-md text-on-surface" data-design-text-token="label-md">Nombres</label>
            <input id="emp-first-name" name="nombres" type="text" required maxlength="60" value="<%= html(formulario.getNombres()) %>" class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
          </div>
          <div class="flex flex-col gap-1.5">
            <label for="emp-last-name" class="font-label text-label-md text-on-surface" data-design-text-token="label-md">Apellidos</label>
            <input id="emp-last-name" name="apellidos" type="text" required maxlength="60" value="<%= html(formulario.getApellidos()) %>" class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
          </div>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div class="flex flex-col gap-1.5">
            <label for="emp-username" class="font-label text-label-md text-on-surface" data-design-text-token="label-md">Usuario</label>
            <input id="emp-username" name="usuario" type="text" required maxlength="30" value="<%= html(formulario.getUsuario()) %>" class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
          </div>
          <div class="flex flex-col gap-1.5">
            <label for="emp-password" class="font-label text-label-md text-on-surface" data-design-text-token="label-md">Contraseña</label>
            <input id="emp-password" name="clave" type="password" maxlength="100" autocomplete="new-password" <%= editar ? "" : "required" %> class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
          </div>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div class="flex flex-col gap-1.5">
            <label for="emp-role" class="font-label text-label-md text-on-surface" data-design-text-token="label-md">Rol</label>
            <select id="emp-role" name="rolEmpleado" required class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
              <option value="">Seleccionar</option>
              <% for (Rol rol : roles) { %><option value="<%= rol.getIdRol() %>"<%= seleccionado(String.valueOf(formulario.getIdRol()), rol.getIdRol()) %>><%= html(rol.getNombre()) %></option><% } %>
            </select>
          </div>
          <div class="flex flex-col gap-1.5">
            <label for="emp-shift" class="font-label text-label-md text-on-surface" data-design-text-token="label-md">Turno</label>
            <select id="emp-shift" name="turnoEmpleado" required class="w-full rounded bg-surface border border-outline-strong px-3 py-2 text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
              <option value="">Seleccionar</option>
              <% for (String turno : turnos) { %><option<%= seleccionado(formulario.getTurno(), turno) %>><%= html(turno) %></option><% } %>
            </select>
          </div>
        </div>

        <!-- Pie del Modal -->
        <footer class="pt-4 mt-1 border-t border-outline flex items-center justify-end gap-3">
          <!-- COMPONENT: button-secondary -->
          <button data-component-id="button-secondary" data-component-type="button" data-component-variant="secondary" type="button" data-cerrar-empleado class="px-5 py-2.5 rounded bg-surface-card text-on-surface border border-outline-strong hover:bg-surface-muted transition-colors duration-state-change ease-state-change shadow-sm">
            <span class="font-label text-label-lg" data-design-text-token="label-lg">Cancelar</span>
          </button>

          <!-- COMPONENT: button-primary -->
          <button data-component-id="button-primary" data-component-type="button" data-component-variant="primary" type="submit" name="accion" value="guardar" class="inline-flex items-center gap-1.5 px-5 py-2.5 rounded bg-primary text-on-primary hover:bg-primary-hover transition-colors duration-state-change ease-state-change shadow-sm">
            <span class="material-symbols-outlined text-[18px]" aria-hidden="true">save</span>
            <span class="font-label text-label-lg" data-design-text-token="label-lg">Guardar Empleado</span>
          </button>
        </footer>
      </form>
    </dialog>
<% } %>
<script>
(() => {
    const filtros = document.getElementById('filtros-empleados');
    const buscador = document.getElementById('emp-search-input');
    let esperaBusqueda;
    let solicitudListado;

    async function aplicarFiltros() {
        clearTimeout(esperaBusqueda);
        solicitudListado?.abort();
        solicitudListado = new AbortController();
        const url = new URL(filtros.action);
        url.search = new URLSearchParams(new FormData(filtros));

        try {
            const respuesta = await fetch(url, { signal: solicitudListado.signal });
            if (!respuesta.ok || respuesta.redirected) {
                window.location.assign(respuesta.redirected ? respuesta.url : url);
                return;
            }
            const vista = new DOMParser().parseFromString(await respuesta.text(), 'text/html');
            const listado = vista.getElementById('lista-empleados');
            if (listado) {
                document.getElementById('lista-empleados').replaceWith(listado);
            } else {
                window.location.assign(url);
            }
        } catch (error) {
            if (error.name !== 'AbortError') {
                window.location.assign(url);
            }
        }
    }

    filtros.addEventListener('submit', (evento) => {
        evento.preventDefault();
        aplicarFiltros();
    });
    filtros.querySelectorAll('select').forEach((selector) => selector.addEventListener('change', aplicarFiltros));
    buscador.addEventListener('input', () => {
        clearTimeout(esperaBusqueda);
        solicitudListado?.abort();
        esperaBusqueda = setTimeout(aplicarFiltros, 230);
    });

    function mostrarModal(dialogo, enlace) {
        dialogo.addEventListener('close', () => {
            if (enlace) {
                dialogo.remove();
                enlace.focus();
            } else {
                window.location.assign('empleados.jsp');
            }
        });
        dialogo.querySelectorAll('[data-cerrar-empleado]').forEach((boton) => {
            boton.addEventListener('click', () => dialogo.close());
        });
        dialogo.showModal();
    }

    const modalInicial = document.getElementById('employee-modal');
    if (modalInicial) {
        mostrarModal(modalInicial);
    }

    document.addEventListener('click', async (evento) => {
        const enlace = evento.target.closest('a[data-modal-empleado]');
        if (!enlace || evento.ctrlKey || evento.metaKey || evento.shiftKey || evento.altKey
                || document.getElementById('employee-modal')) {
            return;
        }
        evento.preventDefault();
        try {
            const respuesta = await fetch(enlace.href);
            if (respuesta.ok && !respuesta.redirected) {
                const vista = new DOMParser().parseFromString(await respuesta.text(), 'text/html');
                const dialogo = vista.getElementById('employee-modal');
                if (dialogo && !document.getElementById('employee-modal')) {
                    document.body.append(dialogo);
                    mostrarModal(dialogo, enlace);
                    return;
                }
            }
        } catch {
            // La navegación normal también permite abrir el formulario.
        }
        window.location.assign(enlace.href);
    });

    document.addEventListener('submit', (evento) => {
        if (evento.target.matches('[data-baja-empleado]')
                && !window.confirm('¿Desactivar a este empleado? Se conservará su historial.')) {
            evento.preventDefault();
        }
    });
})();
</script>
</body>
</html>
