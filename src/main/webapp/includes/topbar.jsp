<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String pageTitle = request.getParameter("pageTitle");
    if (pageTitle == null) pageTitle = "Panel Principal";
    String nombreCompleto = session.getAttribute("name") + " " + session.getAttribute("lastname");
    String rol = (String) session.getAttribute("rol");
%>

<nav class="navbar navbar-expand-lg bg-white border-bottom px-4 py-3 shadow-sm">
    <div class="container-fluid p-0">
        <span class="navbar-brand mb-0 h5 fw-semibold text-dark"><%= pageTitle %></span>
        <div class="d-flex align-items-center gap-3">
            <div class="text-end lh-sm">
                <div class="fw-semibold text-dark small"><%= nombreCompleto %></div>
                <span class="badge text-bg-secondary" style="font-size: 0.72rem;"><%= rol %></span>
            </div>
            <i class="bi bi-person-circle fs-3 text-secondary"></i>
        </div>
    </div>
</nav>