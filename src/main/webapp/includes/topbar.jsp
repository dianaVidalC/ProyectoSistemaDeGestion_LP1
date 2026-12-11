<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%!
    private String textoSuperior(Object valor) {
        return valor == null ? "" : valor.toString()
                .replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }
%>
<%
    boolean soloRecursos = "true".equals(request.getParameter("soloRecursos"));
    boolean cargarRecursos = request.getAttribute("mesaEstilosCargados") == null;
    boolean usarPreflight = soloRecursos && !"true".equals(request.getParameter("modoLegacy"));
    if (cargarRecursos) {
        request.setAttribute("mesaEstilosCargados", Boolean.TRUE);
%>
<script src="https://cdn.tailwindcss.com?plugins=forms,container-queries"></script>
  <script>/** @type {import('tailwindcss').Config} */
globalThis.tailwind = globalThis.tailwind || {};
globalThis.tailwind.config = {
  darkMode: 'class',
  corePlugins: { preflight: <%= usarPreflight %> },
  theme: {
    extend: {
      colors: {
        'primary': '#B91C1C',
        'on-primary': '#FFFFFF',
        'primary-hover': '#991B1B',
        'primary-container': '#FEE2E2',
        'on-primary-container': '#7F1D1D',
        'secondary': '#D9534F',
        'on-secondary': '#171717',
        'secondary-container': '#FFEDEB',
        'on-secondary-container': '#8B191D',
        'sidebar': '#1F2937',
        'on-sidebar': '#F9FAFB',
        'sidebar-hover': '#374151',
        'sidebar-muted': '#9CA3AF',
        'surface': '#F8F9FA',
        'on-surface': '#1F2937',
        'surface-card': '#FFFFFF',
        'on-surface-card': '#1F2937',
        'surface-muted': '#F1F3F5',
        'on-surface-muted': '#4B5563',
        'on-surface-variant': '#4B5563',
        'outline': '#E5E7EB',
        'outline-strong': '#D1D5DB',
        'success': '#15803D',
        'on-success': '#FFFFFF',
        'success-container': '#DCFCE7',
        'on-success-container': '#14532D',
        'warning': '#B45309',
        'on-warning': '#FFFFFF',
        'warning-container': '#FEF3C7',
        'on-warning-container': '#78350F',
        'error': '#B91C1C',
        'on-error': '#FFFFFF',
        'error-container': '#FEE2E2',
        'on-error-container': '#7F1D1D',
      },
      borderRadius: {
        'sm': '6px',
        'DEFAULT': '8px',
        'md': '12px',
        'lg': '16px',
        'full': '9999px',
      },
      spacing: {
        'gutter-xs': '4px',
        'gutter-sm': '8px',
        'gutter-md': '16px',
        'gutter-lg': '24px',
        'gutter-xl': '32px',
        'section': '24px',
        'page-margin': '24px',
      },
      fontFamily: {
        'display': ['"Poppins"', 'sans-serif'],
        'headline': ['"Poppins"', 'sans-serif'],
        'title': ['"Inter"', 'sans-serif'],
        'body': ['"Inter"', 'sans-serif'],
        'label': ['"Inter"', 'sans-serif'],
      },
      fontSize: {
        'display-md': ['28px', { lineHeight: '36px', letterSpacing: '-0.5px', fontWeight: '700' }],
        'headline-lg': ['22px', { lineHeight: '28px', letterSpacing: '-0.25px', fontWeight: '600' }],
        'headline-md': ['18px', { lineHeight: '24px', letterSpacing: '0px', fontWeight: '600' }],
        'title-md': ['15px', { lineHeight: '20px', letterSpacing: '0px', fontWeight: '600' }],
        'body-md': ['14px', { lineHeight: '20px', letterSpacing: '0px', fontWeight: '400' }],
        'body-sm': ['13px', { lineHeight: '18px', letterSpacing: '0px', fontWeight: '400' }],
        'label-lg': ['14px', { lineHeight: '20px', letterSpacing: '0px', fontWeight: '600' }],
        'label-md': ['12px', { lineHeight: '16px', letterSpacing: '0.25px', fontWeight: '600' }],
        'label-sm': ['11px', { lineHeight: '14px', letterSpacing: '0.4px', fontWeight: '600' }],
      },
      transitionDuration: {
        'state-change': '150ms',
        'surface-enter': '200ms',
      },
      transitionDelay: {
        'state-change': '0ms',
        'surface-enter': '0ms',
      },
      transitionTimingFunction: {
        'state-change': 'ease-out',
        'surface-enter': 'cubic-bezier(0.2, 0, 0, 1)',
      },
    },
  },
};
if (typeof module !== 'undefined') module.exports = globalThis.tailwind.config;
</script>
  <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&amp;family=Poppins:wght@500;600;700&amp;display=swap" rel="stylesheet">
  <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&amp;display=block" rel="stylesheet">
  <style>
    .material-symbols-outlined, .material-symbols-rounded, .material-symbols-sharp, .material-icons {
      display: inline-block;
      width: 1em;
      height: 1em;
      line-height: 1 !important;
      box-sizing: content-box;
      overflow: hidden;
      white-space: nowrap;
      direction: ltr;
      vertical-align: middle;
    }
    [hidden] { display: none !important; }
    body.mesa-pagina { margin: 0; }
    :where(.mesa-marco *, .mesa-sidebar *, .mesa-topbar *) { box-sizing: border-box; border: 0 solid #e5e7eb; }
    .mesa-marco h1, .mesa-marco h2, .mesa-marco p { margin: 0; }
    .mesa-marco button, .mesa-marco a, .mesa-marco input, .mesa-marco select { font-family: inherit; }
    .mesa-sidebar, .mesa-topbar { box-sizing: border-box; }
    :where(.mesa-sidebar a) { color: inherit; text-decoration: none; }
    .mesa-sidebar a[aria-current="page"] { color: #fff; }
    .mesa-topbar h1 { margin: 0; }
    dialog::backdrop { background: rgb(31 41 55 / .60); }
  </style>
<%
    }
    if (!soloRecursos) {
        String tituloSuperior = request.getParameter("pageTitle");
        if (tituloSuperior == null || tituloSuperior.isBlank()) {
            tituloSuperior = "Panel Principal";
        }
        Object rolSuperior = session.getAttribute("rol");
%>
<header class="mesa-topbar bg-surface-card border-b border-outline px-6 py-3.5 flex flex-wrap items-center justify-between gap-4">
        <div class="flex items-center gap-3">
          <h1 class="font-headline text-headline-lg text-on-surface" data-design-text-token="headline-lg"><%= textoSuperior(tituloSuperior) %></h1>
        </div>

        <div class="flex flex-wrap items-center gap-4">
          <div class="hidden md:flex items-center gap-2 px-3 py-1.5 rounded bg-surface border border-outline text-on-surface-variant">
            <span class="material-symbols-outlined text-[18px]" aria-hidden="true">calendar_today</span>
            <span class="font-body text-body-sm tabular-nums" data-design-text-token="body-sm"><%= textoSuperior(java.time.LocalDate.now(java.time.ZoneId.of("America/Lima")).format(java.time.format.DateTimeFormatter.ofPattern("EEE, dd MMM yyyy", java.util.Locale.forLanguageTag("es-PE")))) %></span>
          </div>

          <div class="flex items-center gap-2.5 pl-2 border-l border-outline">
            <span class="material-symbols-outlined text-[28px] text-on-surface-variant" aria-hidden="true">account_circle</span>
            <div class="flex flex-col">
              <span class="font-title text-title-md text-on-surface" data-design-text-token="title-md"><%= textoSuperior(session.getAttribute("name")) %> <%= textoSuperior(session.getAttribute("lastname")) %></span>
              <span class="font-body text-body-sm text-on-surface-variant" data-design-text-token="body-sm"><%= textoSuperior(rolSuperior) %></span>
            </div>
          </div>
        </div>
      </header>
<% } %>
