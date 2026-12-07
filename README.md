# La Mesa — Sistema de Gestión de Pedidos y Caja para Restaurante

Aplicación web transaccional desarrollada en **Java (Jakarta EE)** bajo el patrón de arquitectura **MVC** y los patrones de diseño **DAO / Factory**, como proyecto final del curso **Lenguaje de Programación I** (3.er Ciclo — Computación e Informática, **CIBERTEC**).

## Tecnologías Utilizadas

* **Lenguaje:** Java 21 LTS

* **Backend:** Servlets (Jakarta EE), JSP, JSTL, Custom Tags, Listeners, JDBC

* **Servidor de Aplicaciones:** Apache Tomcat v11.0

* **Base de Datos:** MySQL Server 8+ (`la_mesa_db`)

* **Frontend:** HTML5, Bootstrap 5.3, Bootstrap Icons, JavaScript / jQuery, AJAX

* **IDE:** Eclipse IDE for Enterprise Java and Web Developers

## Estructura del Proyecto

```
Proyecto-SistemaDeGestion/
├── bd/
│   └── la_mesa_db.sql              # Script oficial (tablas, datos de prueba y stored procedures)
├── src/main/java/
│   ├── entidades/                  # Clases modelo (Usuario, Order, OrderDetail, etc.)
│   ├── modelos/                    # Implementaciones DAO y acceso a datos (JDBC)
│   └── servlet/                    # Controladores (LoginServlet, LogoutServlet, etc.)
└── src/main/webapp/
    ├── WEB-INF/lib/                # Driver mysql-connector-j y librerías JSTL
    ├── includes/
    │   ├── sidebar.jsp             # Menú lateral dinámico según rol
    │   └── topbar.jsp              # Barra superior con usuario y título dinámico
    ├── login.jsp                   # Pantalla de inicio de sesión
    └── home.jsp                    # Dashboard base (molde para las demás vistas)

```

## Instalación y Configuración Rápida

> Para una guía detallada con solución de errores comunes en Eclipse, revisa el documento **`Guia_Configuracion_Eclipse_La_Mesa.docx`** compartido con el equipo.

1. **Clonar el repositorio y crear tu rama de trabajo:**

   ```
   git clone <URL_DEL_REPOSITORIO>
   cd Proyecto-SistemaDeGestion
   git checkout -b feature/tu-modulo
   
   ```

   *(No trabajar ni hacer push directamente a la rama `main`).*

2. **Crear la base de datos en MySQL:**

   * Abre `bd/la_mesa_db.sql` en **MySQL Workbench**.

   * Ejecuta todo el script (`Ctrl + Shift + Enter`) para crear las 8 tablas, los registros de prueba y los 2 procedimientos almacenados (`sp_top_selling_dishes` y `sp_sales_by_date`).

3. **Importar y configurar en Eclipse:**

   * Importa el proyecto (*Existing Projects into Workspace* o *Open Projects from File System*).

   * Configura **Targeted Runtimes** con **Apache Tomcat v11.0**.

   * Verifica que **JRE System Library**, **Java Compiler** y **Project Facets** estén en **Java 21**.

   * Verifica tus credenciales locales de MySQL en la clase de conexión JDBC (`jdbc:mysql://localhost:3306/la_mesa_db`).

   * Ejecuta `Project → Clean...` y corre `login.jsp` en Tomcat 11.

## Credenciales de Prueba

| Rol | Usuario | Contraseña | 
| ----- | ----- | ----- | 
| **Administrador** | `evidal` | `123456` | 
| **Cajero** | `cmendoza` | `123456` | 
| **Mozo** | `lparedes` | `123456` | 

## Módulos y División del Equipo

* **Rodrigo (Integrante 1 — Coordinador):** Arquitectura base, Login, Sesiones, Roles y plantilla compartida (`sidebar.jsp` / `topbar.jsp`).

* **Erika (Integrante 2):** Base de datos (`la_mesa_db.sql`) y **Caso Transaccional (POS — Registro de Pedido y Comprobante)** con AJAX, JDBC (`commit`/`rollback`) y Listeners.

* **Josué (Integrante 3):** Mantenimiento de Platos (CRUD) y Mantenimiento de Mesas (CRUD).

* **Spielberg (Integrante 4):** Mantenimiento de Empleados (CRUD) y Módulo de Consultas (con Custom Tags).

* **Soledad (Integrante 5):** Reportes de Ventas (KPIs, Ranking Top 5 y Detalle del Día con JSTL/DataTables), QA y Video Demo Reel.