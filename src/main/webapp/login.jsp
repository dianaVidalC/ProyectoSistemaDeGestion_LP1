<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
 <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Inicio de Sesión — La Mesa POS</title>
  <script src="https://cdn.tailwindcss.com?plugins=forms,container-queries"></script>
  <script id="tailwind-config">/** @type {import('tailwindcss').Config} */
globalThis.tailwind = globalThis.tailwind || {};
globalThis.tailwind.config = {
  darkMode: 'class',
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
  </style>
</head>
<body class="bg-surface text-on-surface font-body antialiased">

  <div class="min-h-[1024px] grid grid-cols-1 lg:grid-cols-2" data-stitch-vh="min-h-[1024px]===min-h-screen">

    <!-- Panel Izquierdo: Imagen Ambiental del Restaurante + Logo -->
    <section aria-label="Identidad del restaurante" class="relative min-h-[320px] lg:min-h-[1024px] bg-sidebar text-on-sidebar overflow-hidden flex flex-col justify-between p-8 lg:p-12" data-stitch-vh="lg:min-h-[1024px]===lg:min-h-screen">
      <img src="https://i.pinimg.com/736x/6a/02/d1/6a02d19f09ce6374b2dd133b6526cb53.jpg" alt="Interior moderno del restaurante La Mesa" class="absolute inset-0 w-full h-full object-cover">
      <div class="absolute inset-0 bg-gradient-to-t from-sidebar via-sidebar/75 to-sidebar/45" aria-hidden="true"></div>

      <!-- Logo Superior -->
      <div class="relative z-10 flex items-center gap-3.5">
        <div class="w-12 h-12 rounded bg-primary text-on-primary flex items-center justify-center shadow-sm shrink-0">
          <span class="material-symbols-outlined text-[26px]" aria-hidden="true">restaurant_menu</span>
        </div>
        <div class="flex flex-col">
          <span class="font-display text-display-md text-on-sidebar" data-design-text-token="display-md">La Mesa</span>
          <span class="font-body text-body-md text-on-sidebar" data-design-text-token="body-md">Sistema de Pedidos y Caja</span>
        </div>
      </div>

      <!-- Mensaje Inferior -->
      <div class="relative z-10 max-w-md flex flex-col gap-2 pt-8">
        <h2 class="font-headline text-headline-lg text-on-sidebar text-balance" data-design-text-token="headline-lg">
          Control ágil de salón, cocina y facturación en un solo lugar.
        </h2>
        <p class="font-body text-body-md text-on-sidebar/90 text-pretty" data-design-text-token="body-md">
          Registra pedidos por mesa, gestiona la carta del día y emite comprobantes al instante.
        </p>
      </div>
    </section>

    <!-- Panel Derecho: Tarjeta Limpia de Inicio de Sesión -->
    <main class="bg-surface flex items-center justify-center p-6 sm:p-10">
      <!-- COMPONENT: card-elevated -->
      <article data-component-id="card-elevated" data-component-type="card" data-component-variant="elevated" class="w-full max-w-md bg-surface-card text-on-surface-card rounded-md border border-outline shadow-sm p-8 flex flex-col gap-6">
        <header class="flex flex-col gap-1.5 border-b border-outline pb-4">
          <h1 class="font-headline text-headline-lg text-on-surface" data-design-text-token="headline-lg">Iniciar Sesión</h1>
          <p class="font-body text-body-md text-on-surface-variant" data-design-text-token="body-md">
            Ingresa tus credenciales para acceder al punto de venta.
          </p>
        </header>

        <form id="login-form" class="flex flex-col gap-4" method="post" action="LoginServlet" novalidate>
          <!-- Campo Usuario -->
          <div class="flex flex-col gap-1.5">
            <label for="login-user" class="font-label text-label-lg text-on-surface" data-design-text-token="label-lg">Usuario</label>
            <div class="relative flex items-center">
              <span class="material-symbols-outlined text-[20px] text-on-surface-variant absolute left-3 pointer-events-none" aria-hidden="true">person</span>
              <input id="login-user" name="usuario" type="text" autocomplete="username" placeholder="Ej. cmendoza" required class="w-full pl-10 pr-4 py-2.5 rounded bg-surface border border-outline-strong text-body-md text-on-surface placeholder:text-on-surface-variant focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none transition-colors duration-state-change ease-state-change">
            </div>
          </div>

          <!-- Campo Contraseña -->
          <div class="flex flex-col gap-1.5">
            <label for="login-password" class="font-label text-label-lg text-on-surface" data-design-text-token="label-lg">Contraseña</label>
            <div class="relative flex items-center">
              <span class="material-symbols-outlined text-[20px] text-on-surface-variant absolute left-3 pointer-events-none" aria-hidden="true">lock</span>
              <input id="login-password" name="password" type="password" autocomplete="current-password" placeholder="Ingresa tu contraseña" required class="w-full pl-10 pr-11 py-2.5 rounded bg-surface border border-outline-strong text-body-md text-on-surface placeholder:text-on-surface-variant focus:border-primary focus:ring-1 focus:ring-primary focus:outline-none transition-colors duration-state-change ease-state-change">
              <button id="toggle-password" type="button" aria-label="Mostrar contraseña" class="absolute right-2.5 inline-flex items-center justify-center w-8 h-8 rounded text-on-surface-variant hover:bg-surface-muted transition-colors duration-state-change ease-state-change">
                <span id="toggle-password-icon" class="material-symbols-outlined text-[20px]" aria-hidden="true">visibility</span>
              </button>
            </div>
          </div>

          <!-- Mensaje de error (lo envia LoginServlet) -->
          <%
            String mensaje = (String) request.getAttribute("mensaje");
            if (mensaje != null) {
          %>
          <div id="login-feedback" role="alert" class="flex px-3.5 py-2.5 rounded bg-error-container text-on-error-container items-center gap-2">
            <span class="material-symbols-outlined text-[18px]" aria-hidden="true">error</span>
            <span id="login-feedback-text" class="font-label text-label-md" data-design-text-token="label-md"><%= mensaje %></span>
          </div>
          <%
            }
          %>

          <!-- Botón Ingresar -->
          <div class="pt-2">
            <!-- COMPONENT: button-primary -->
            <button data-component-id="button-primary" data-component-type="button" data-component-variant="primary" type="submit" class="w-full inline-flex items-center justify-center gap-2 px-5 py-3 rounded bg-primary text-on-primary hover:bg-primary-hover transition-colors duration-state-change ease-state-change shadow-sm focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2">
              <span class="material-symbols-outlined text-[20px]" aria-hidden="true">login</span>
              <span class="font-label text-label-lg" data-design-text-token="label-lg">Ingresar</span>
            </button>
          </div>
        </form>

        <footer class="border-t border-outline pt-4 text-center">
          <span class="font-body text-body-sm text-on-surface-variant" data-design-text-token="body-sm">
            La Mesa POS • Turno Caja #01
          </span>
        </footer>
      </article>
    </main>

  </div>

  <script>
    (function () {
      var passwordInput = document.getElementById('login-password');
      var toggleBtn = document.getElementById('toggle-password');
      var toggleIcon = document.getElementById('toggle-password-icon');
      toggleBtn.addEventListener('click', function () {
        var isPassword = passwordInput.type === 'password';
        passwordInput.type = isPassword ? 'text' : 'password';
        toggleIcon.textContent = isPassword ? 'visibility_off' : 'visibility';
        toggleBtn.setAttribute('aria-label', isPassword ? 'Ocultar contraseña' : 'Mostrar contraseña');
      });
    })();
  </script>


</body></html>