<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.List,java.util.Locale,entidades.Empleado,entidades.Rol,entidades.Plato,entidades.Categoria" %>
<%@ taglib prefix="mesa" uri="/WEB-INF/consultas.tld" %>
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
    String tituloStitch = "Consultas Dinámicas";
    boolean adminStitch = Boolean.TRUE.equals(request.getAttribute("administrador"));
    boolean personal = Boolean.TRUE.equals(request.getAttribute("vistaPersonal"));
    String error = (String) request.getAttribute("errorConsulta");
    String tabActiva = "bg-primary text-on-primary shadow-sm";
    String tabInactiva = "bg-surface-card text-on-surface-variant border border-outline hover:bg-surface-muted";
    List<Categoria> categorias = (List<Categoria>) request.getAttribute("categorias");
    List<Plato> platos = (List<Plato>) request.getAttribute("platos");
    List<Empleado> empleados = (List<Empleado>) request.getAttribute("personas");
    List<Rol> roles = (List<Rol>) request.getAttribute("roles");
    List<String> turnos = (List<String>) request.getAttribute("turnos");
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
        <jsp:param name="activePage" value="consultas" />
    </jsp:include>
    <div class="flex-1 flex flex-col min-w-0">
      <jsp:include page="/includes/topbar.jsp">
          <jsp:param name="soloRecursos" value="false" />
          <jsp:param name="pageTitle" value="<%= tituloStitch %>" />
      </jsp:include>
      <main class="flex-1 p-6 flex flex-col gap-5">
        <div data-component-id="tabs-with-icon" data-component-type="tabs" data-component-variant="with-icon" class="w-full">
          <div role="tablist" aria-label="Tipo de consulta" class="flex flex-wrap items-center gap-2 border-b border-outline pb-3">
            <button role="tab" id="tab-platos" aria-selected="<%= !personal %>" aria-controls="panel-platos" tabindex="<%= personal ? -1 : 0 %>" type="button" class="inline-flex items-center gap-2 px-4 py-2.5 rounded <%= personal ? tabInactiva : tabActiva %> transition-colors duration-state-change ease-state-change focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary">
              <span class="material-symbols-outlined text-[18px]" aria-hidden="true">lunch_dining</span>
              <span class="font-label text-label-lg" data-design-text-token="label-lg">Platos por Categoría</span>
            </button>
            <% if (adminStitch) { %>
            <button role="tab" id="tab-empleados" aria-selected="<%= personal %>" aria-controls="panel-empleados" tabindex="<%= personal ? 0 : -1 %>" type="button" class="inline-flex items-center gap-2 px-4 py-2.5 rounded <%= personal ? tabActiva : tabInactiva %> transition-colors duration-state-change ease-state-change focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary">
              <span class="material-symbols-outlined text-[18px]" aria-hidden="true">badge</span>
              <span class="font-label text-label-lg" data-design-text-token="label-lg">Empleados por Turno</span>
            </button>
            <% } %>
          </div>
          <div id="panel-platos" role="tabpanel" aria-labelledby="tab-platos" tabindex="0" <%= personal ? "hidden" : "" %> class="pt-5 flex flex-col gap-5">
            <form method="get" action="consultas.jsp" data-consulta="platos" aria-label="Filtros de platos" class="bg-surface-card rounded-md border border-outline shadow-sm p-4 flex flex-wrap items-end justify-between gap-4">
              <input type="hidden" name="vista" value="platos">
              <div class="flex flex-wrap items-end gap-4 flex-1">
                <div class="flex flex-col gap-1 min-w-[170px]">
                  <label for="q-dish-category" class="font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Categoría</label>
                  <select id="q-dish-category" name="categoria" class="rounded bg-surface border border-outline-strong px-3 py-2 font-body text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                    <option value="">Todas</option>
                    <% for (Categoria categoria : categorias) { %><option value="<%= categoria.getIdCategoria() %>"<%= seleccionado(request.getParameter("categoria"), categoria.getIdCategoria()) %>><%= html(categoria.getNombre()) %></option><% } %>
                  </select>
                </div>

                <div class="flex flex-col gap-1 min-w-[150px]">
                  <label for="q-dish-status" class="font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Estado</label>
                  <select id="q-dish-status" name="estado" class="rounded bg-surface border border-outline-strong px-3 py-2 font-body text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                    <option value="">Todos</option>
                    <option value="Disponible"<%= seleccionado(request.getParameter("estado"), "Disponible") %>>Disponible</option>
                    <option value="Agotado"<%= seleccionado(request.getParameter("estado"), "Agotado") %>>Agotado</option>
                  </select>
                </div>

                <div class="flex flex-col gap-1 w-32">
                  <label for="q-price-min" class="font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Precio mín. (S/.)</label>
                  <input id="q-price-min" name="minimo" type="number" min="0" step="0.01" value="<%= html(request.getAttribute("precioMinimo")) %>" class="rounded bg-surface border border-outline-strong px-3 py-2 font-body text-body-md text-on-surface tabular-nums focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                </div>

                <div class="flex flex-col gap-1 w-32">
                  <label for="q-price-max" class="font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Precio máx. (S/.)</label>
                  <input id="q-price-max" name="maximo" type="number" min="0" step="0.01" value="<%= html(request.getAttribute("precioMaximo")) %>" class="rounded bg-surface border border-outline-strong px-3 py-2 font-body text-body-md text-on-surface tabular-nums focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                </div>
              </div>

              <!-- Botón rojo Consultar -->
              <!-- COMPONENT: button-with-icon -->
              <button id="btn-query-dishes" data-component-id="button-with-icon" data-component-type="submit" data-component-variant="with-icon" type="button" class="shrink-0 inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded bg-primary text-on-primary hover:bg-primary-hover transition-colors duration-state-change ease-state-change shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2">
                <span class="material-symbols-outlined text-[18px]" aria-hidden="true">search</span>
                <span class="font-label text-label-lg" data-design-text-token="label-lg">Consultar</span>
              </button>
            </form>
<div id="resultados-platos" aria-live="polite">
<% if (error != null && personal == false) { %>
  <p role="alert" class="rounded bg-error-container text-on-error-container p-3"><%= html(error) %></p>
<% } else { %>
            <section aria-label="Resultados de consulta de platos" class="bg-surface-card rounded-md border border-outline shadow-sm overflow-hidden">
              <header class="px-5 py-3.5 border-b border-outline flex items-center justify-between gap-2">
                <h2 class="font-headline text-headline-md text-on-surface" data-design-text-token="headline-md">Resultados de Platos</h2>
                <mesa:resultados cantidad="<%= platos.size() %>" />
              </header>
              <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                  <thead>
                    <tr class="bg-surface border-b border-outline">
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Código</th>
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Nombre del Plato</th>
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Categoría</th>
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Precio (S/.)</th>
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Estado</th>
                    </tr>
                  </thead>
                  <tbody id="q-dishes-tbody" class="divide-y divide-outline">
                    <% if (platos.isEmpty()) { %>
                      <tr><td colspan="5" class="px-5 py-8 text-center font-body text-body-md text-on-surface-variant">No hay platos que coincidan con la consulta.</td></tr>
                    <% } %>
                    <% for (Plato plato : platos) { %>
                      <tr class="hover:bg-surface transition-colors duration-state-change ease-state-change">
                        <td class="px-5 py-3.5 font-label text-label-md text-on-surface-variant tabular-nums"><%= html(plato.getCodigo()) %></td>
                        <td class="px-5 py-3.5 font-title text-title-md text-on-surface"><%= html(plato.getNombre()) %></td>
                        <td class="px-5 py-3.5 font-body text-body-md text-on-surface-variant"><%= html(plato.getNombreCategoria()) %></td>
                        <td class="px-5 py-3.5 font-label text-label-lg text-on-surface tabular-nums"><%= String.format(Locale.ROOT, "S/. %.2f", plato.getPrecio()) %></td>
                        <td class="px-5 py-3.5"><span class="inline-flex items-center px-2.5 py-0.5 rounded-full font-label text-label-md <%= "Disponible".equals(plato.getEstado()) ? "bg-success-container text-on-success-container" : "bg-error-container text-on-error-container" %>"><%= html(plato.getEstado()) %></span></td>
                      </tr>
                    <% } %>
                  </tbody>
                </table>
              </div>
            </section>
<% } %>
</div>
          </div>
          <% if (adminStitch) { %>
          <div id="panel-empleados" role="tabpanel" aria-labelledby="tab-empleados" tabindex="0" <%= personal ? "" : "hidden" %> class="pt-5 flex flex-col gap-5">
            <form method="get" action="consultas.jsp" data-consulta="empleados" aria-label="Filtros de empleados por turno" class="bg-surface-card rounded-md border border-outline shadow-sm p-4 flex flex-wrap items-end justify-between gap-4">
              <input type="hidden" name="vista" value="empleados">
              <div class="flex flex-wrap items-end gap-4 flex-1">
                <div class="flex flex-col gap-1 min-w-[170px]">
                  <label for="q-emp-shift" class="font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Turno</label>
                  <select id="q-emp-shift" name="turno" class="rounded bg-surface border border-outline-strong px-3 py-2 font-body text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                    <option value="">Todos</option>
                    <% for (String turno : turnos) { %><option<%= seleccionado(request.getParameter("turno"), turno) %>><%= html(turno) %></option><% } %>
                  </select>
                </div>

                <div class="flex flex-col gap-1 min-w-[170px]">
                  <label for="q-emp-role" class="font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Rol</label>
                  <select id="q-emp-role" name="rol" class="rounded bg-surface border border-outline-strong px-3 py-2 font-body text-body-md text-on-surface focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none">
                    <option value="">Todos</option>
                    <% for (Rol rol : roles) { %><option value="<%= rol.getIdRol() %>"<%= seleccionado(request.getParameter("rol"), rol.getIdRol()) %>><%= html(rol.getNombre()) %></option><% } %>
                  </select>
                </div>
              </div>

              <button id="btn-query-employees" type="submit" class="shrink-0 inline-flex items-center justify-center gap-2 px-5 py-2.5 rounded bg-primary text-on-primary hover:bg-primary-hover transition-colors duration-state-change ease-state-change shadow-sm">
                <span class="material-symbols-outlined text-[18px]" aria-hidden="true">search</span>
                <span class="font-label text-label-lg" data-design-text-token="label-lg">Consultar</span>
              </button>
            </form>
<div id="resultados-empleados" aria-live="polite">
<% if (error != null && personal == true) { %>
  <p role="alert" class="rounded bg-error-container text-on-error-container p-3"><%= html(error) %></p>
<% } else { %>
            <section aria-label="Resultados de consulta de empleados" class="bg-surface-card rounded-md border border-outline shadow-sm overflow-hidden">
              <header class="px-5 py-3.5 border-b border-outline flex items-center justify-between gap-2">
                <h2 class="font-headline text-headline-md text-on-surface" data-design-text-token="headline-md">Resultados de Empleados</h2>
                <mesa:resultados cantidad="<%= empleados.size() %>" />
              </header>
              <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                  <thead>
                    <tr class="bg-surface border-b border-outline">
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">DNI</th>
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Nombres y Apellidos</th>
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Rol</th>
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Turno</th>
                      <th scope="col" class="px-5 py-3 font-label text-label-md text-on-surface-variant" data-design-text-token="label-md">Estado</th>
                    </tr>
                  </thead>
                  <tbody id="q-emps-tbody" class="divide-y divide-outline">
                    <% if (empleados.isEmpty()) { %>
                      <tr><td colspan="5" class="px-5 py-8 text-center font-body text-body-md text-on-surface-variant">No hay empleados que coincidan con la consulta.</td></tr>
                    <% } %>
                    <% for (Empleado empleado : empleados) { %>
                      <tr class="hover:bg-surface transition-colors duration-state-change ease-state-change">
                        <td class="px-5 py-3.5 font-label text-label-md text-on-surface-variant tabular-nums"><%= html(empleado.getDni()) %></td>
                        <td class="px-5 py-3.5 font-title text-title-md text-on-surface"><%= html(empleado.getNombreCompleto()) %></td>
                        <td class="px-5 py-3.5 font-body text-body-md text-on-surface-variant"><%= html(empleado.getNombreRol()) %></td>
                        <td class="px-5 py-3.5 font-body text-body-md text-on-surface-variant"><%= html(empleado.getTurno()) %></td>
                        <td class="px-5 py-3.5"><span class="inline-flex items-center px-2.5 py-0.5 rounded-full font-label text-label-md <%= "Activo".equals(empleado.getEstado()) ? "bg-success-container text-on-success-container" : "bg-surface-muted text-on-surface-muted" %>"><%= html(empleado.getEstado()) %></span></td>
                      </tr>
                    <% } %>
                  </tbody>
                </table>
              </div>
            </section>
<% } %>
</div>
          </div>
          <% } %>
        </div>
      </main>
    </div>
  </div>
<script>
(() => {
    const pestañas = Array.from(document.querySelectorAll('[role="tab"]'));
    const clasesActiva = ['bg-primary', 'text-on-primary', 'shadow-sm'];
    const clasesInactiva = ['bg-surface-card', 'text-on-surface-variant', 'border', 'border-outline',
        'hover:bg-surface-muted'];

    function activarPestaña(activa) {
        pestañas.forEach((pestaña) => {
            const seleccionada = pestaña === activa;
            pestaña.setAttribute('aria-selected', String(seleccionada));
            pestaña.tabIndex = seleccionada ? 0 : -1;
            clasesActiva.forEach((clase) => pestaña.classList.toggle(clase, seleccionada));
            clasesInactiva.forEach((clase) => pestaña.classList.toggle(clase, !seleccionada));
            document.getElementById(pestaña.getAttribute('aria-controls')).hidden = !seleccionada;
        });
    }

    pestañas.forEach((pestaña, indice) => {
        pestaña.addEventListener('click', () => activarPestaña(pestaña));
        pestaña.addEventListener('keydown', (evento) => {
            const tecla = evento.key;
            if (!['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(tecla)) {
                return;
            }
            evento.preventDefault();
            const destino = tecla === 'Home' ? 0 : tecla === 'End' ? pestañas.length - 1
                : (indice + (tecla === 'ArrowRight' ? 1 : -1) + pestañas.length) % pestañas.length;
            activarPestaña(pestañas[destino]);
            pestañas[destino].focus();
        });
    });

    document.querySelectorAll('[data-consulta]').forEach((formulario) => {
        formulario.addEventListener('submit', async (evento) => {
            evento.preventDefault();
            const boton = formulario.querySelector('button[type="submit"]');
            const idResultados = 'resultados-' + formulario.dataset.consulta;
            const url = new URL(formulario.action);
            url.search = new URLSearchParams(new FormData(formulario));
            boton.disabled = true;
            try {
                const respuesta = await fetch(url);
                if (!respuesta.redirected && (respuesta.ok || respuesta.status === 400)) {
                    const vista = new DOMParser().parseFromString(await respuesta.text(), 'text/html');
                    const resultados = vista.getElementById(idResultados);
                    if (resultados) {
                        document.getElementById(idResultados).replaceWith(resultados);
                        return;
                    }
                }
                window.location.assign(respuesta.redirected ? respuesta.url : url);
            } catch {
                window.location.assign(url);
            } finally {
                boton.disabled = false;
            }
        });
    });
})();
</script>
</body>
</html>
