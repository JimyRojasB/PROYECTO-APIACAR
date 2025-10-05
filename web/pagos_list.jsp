<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.CallableStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="conexion.Conexion"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.net.URLEncoder"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Listado de Pagos - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f8f9fa;
            padding-top: 20px;
        }
        .container {
            max-width: 900px;
            background-color: #fff;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
        }
        h2 {
            text-align: center;
            margin-bottom: 30px;
            color: #28a745; /* Color verde para Pagos */
        }
        .table th {
            background-color: #28a745; /* Color verde para encabezados */
            color: white;
        }
        .btn-action {
            margin-right: 5px;
            margin-bottom: 5px;
        }
        .btn-primary {
            background-color: #007bff;
            border-color: #007bff;
        }
        .btn-primary:hover {
            background-color: #0056b3;
            border-color: #0056b3;
        }
        .btn-success {
            background-color: #28a745;
            border-color: #28a745;
        }
        .btn-success:hover {
            background-color: #218838;
            border-color: #1e7e34;
        }
        .btn-warning {
            background-color: #ffc107;
            border-color: #ffc107;
            color: #212529;
        }
        .btn-warning:hover {
            background-color: #e0a800;
            border-color: #d39e00;
        }
        .btn-danger {
            background-color: #dc3545;
            border-color: #dc3545;
        }
        .btn-danger:hover {
            background-color: #c82333;
            border-color: #bd2130;
        }
        .btn-info {
            background-color: #17a2b8;
            border-color: #17a2b8;
            color: white;
        }
        .btn-info:hover {
            background-color: #138496;
            border-color: #117a8b;
        }
        /* Estilo para el botón "Volver al Inicio" */
        .btn-home-custom {
            background-color: #6f42c1; /* Un color púrpura, puedes cambiarlo */
            border-color: #6f42c1;
            color: white;
        }
        .btn-home-custom:hover {
            background-color: #5935a4;
            border-color: #523097;
        }
        .alert {
            margin-top: 20px;
        }
    </style>
</head>
<body>

    <%
        // Verificar si el usuario está logueado y obtener su ID de socio y rol
        Integer idSocioAutenticado = (Integer) session.getAttribute("idSocio");
        String nombreUsuarioLogueado = (String) session.getAttribute("nombreUsuario");
        String rolUsuarioLogueado = (String) session.getAttribute("rol");

        if (nombreUsuarioLogueado == null || rolUsuarioLogueado == null) {
            // Si no hay información de usuario en la sesión, redirigir al login
            response.sendRedirect(request.getContextPath() + "/login.jsp?msg=" + URLEncoder.encode("Por favor, inicie sesión para acceder.", "UTF-8"));
            return; // Detener la ejecución del JSP
        }

        Connection con = null;
        CallableStatement cs = null;
        ResultSet rs = null;
        String mensajeError = null;
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");

        // Determinar la URL de la página de inicio/dashboard según el rol
        String homePageUrl;
        if ("administrador".equalsIgnoreCase(rolUsuarioLogueado)) {
            homePageUrl = request.getContextPath() + "/admin_dashboard.jsp";
        } else {
            homePageUrl = request.getContextPath() + "/socio_dashboard.jsp"; // Para socios
        }
    %>

    <div class="container">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h2>Pagos Registrados de 
                <% if ("administrador".equalsIgnoreCase(rolUsuarioLogueado)) { %>
                    Todos los Socios
                <% } else { %>
                    <%= nombreUsuarioLogueado %>
                <% } %>
            </h2>
            <div>
                <% if ("administrador".equalsIgnoreCase(rolUsuarioLogueado)) { %>
                    <a href="<%= request.getContextPath() %>/pagos_form.jsp" class="btn btn-success btn-action">
                        <i class="fas fa-plus-circle me-1"></i> Registrar Nuevo Pago
                    </a>
                <% } %>
                <%-- Botón "Volver al Inicio" para ambos roles --%>
                <a href="<%= homePageUrl %>" class="btn btn-home-custom btn-action">
                    <i class="fas fa-home me-1"></i> Volver al Inicio
                </a>
                <a href="<%= request.getContextPath() %>/logout.jsp" class="btn btn-danger btn-action">
                    <i class="fas fa-sign-out-alt me-1"></i> Cerrar Sesión
                </a>
            </div>
        </div>

        <% if (mensajeError != null) { %>
            <div class="alert alert-danger" role="alert">
                <%= mensajeError %>
            </div>
        <% } %>

        <table class="table table-striped table-hover">
            <thead>
                <tr>
                    <th>ID Pago</th>
                    <% if ("administrador".equalsIgnoreCase(rolUsuarioLogueado)) { %>
                        <th>ID Socio</th>
                        <th>Nombre Socio</th>
                    <% } %>
                    <th>Monto</th>
                    <th>Fecha Pago</th>
                    <th>Método Pago</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
                <%
                    try {
                        con = Conexion.getConnection();
                        String sql = "";

                        if ("administrador".equalsIgnoreCase(rolUsuarioLogueado)) {
                            // Si es administrador, obtener todos los pagos con el nombre del socio
                            sql = "{call sp_get_all_pagos_with_socio_name()}"; 
                            cs = con.prepareCall(sql);
                        } else {
                            // Si es socio, obtener solo sus pagos
                            sql = "{call sp_get_pagos_by_socio(?)}"; 
                            cs = con.prepareCall(sql);
                            cs.setInt(1, idSocioAutenticado); // Pasar el ID del socio logueado
                        }

                        rs = cs.executeQuery();

                        if (!rs.isBeforeFirst()) { // Verifica si el ResultSet está vacío
                %>
                            <tr>
                                <td colspan="<%= "administrador".equalsIgnoreCase(rolUsuarioLogueado) ? "7" : "5" %>" class="text-center">
                                    No hay pagos registrados 
                                    <% if ("administrador".equalsIgnoreCase(rolUsuarioLogueado)) { %>
                                        en el sistema.
                                    <% } else { %>
                                        para este socio.
                                    <% } %>
                                </td>
                            </tr>
                <%
                        } else {
                            while (rs.next()) {
                %>
                                <tr>
                                    <td><%= rs.getInt("id") %></td>
                                    <% if ("administrador".equalsIgnoreCase(rolUsuarioLogueado)) { %>
                                        <td><%= rs.getInt("id_socio") %></td>
                                        <td><%= rs.getString("nombre_socio") != null ? rs.getString("nombre_socio") : "N/A" %></td>
                                    <% } %>
                                    <td><%= String.format("%.2f", rs.getBigDecimal("monto")) %></td>
                                    <td><%= sdf.format(rs.getDate("fecha_pago")) %></td>
                                    <td><%= rs.getString("metodo_pago") %></td>
                                    <td>
                                        <% if ("administrador".equalsIgnoreCase(rolUsuarioLogueado)) { %>
                                            <a href="<%= request.getContextPath() %>/pagos_form.jsp?id=<%= rs.getInt("id") %>" class="btn btn-warning btn-sm btn-action">
                                                <i class="fas fa-edit"></i> Editar
                                            </a>
                                            <a href="<%= request.getContextPath() %>/recibo_pago.jsp?idPago=<%= rs.getInt("id") %>" class="btn btn-info btn-sm btn-action" target="_blank">
                                                <i class="fas fa-receipt"></i> Recibo
                                            </a>
                                            <a href="#" onclick="confirmDelete(<%= rs.getInt("id") %>)" class="btn btn-danger btn-sm btn-action">
                                                <i class="fas fa-trash-alt"></i> Eliminar
                                            </a>
                                        <% } else { %>
                                            <a href="<%= request.getContextPath() %>/pagos_form.jsp?id=<%= rs.getInt("id") %>&mode=view" class="btn btn-primary btn-sm btn-action">
                                                <i class="fas fa-eye"></i> Ver Detalles
                                            </a>
                                            <a href="<%= request.getContextPath() %>/recibo_pago.jsp?idPago=<%= rs.getInt("id") %>" class="btn btn-info btn-sm btn-action" target="_blank">
                                                <i class="fas fa-receipt"></i> Ver Recibo
                                            </a>
                                        <% } %>
                                    </td>
                                </tr>
                <%
                            }
                        }
                    } catch (SQLException e) {
                        mensajeError = "Error de base de datos al cargar los pagos: " + e.getMessage();
                        System.err.println("Error SQLException en pagos_list.jsp: " + e.getMessage());
                        e.printStackTrace();
                    } catch (Exception e) {
                        mensajeError = "Error inesperado al cargar los pagos: " + e.getMessage();
                        System.err.println("Error general en pagos_list.jsp: " + e.getMessage());
                        e.printStackTrace();
                    } finally {
                        if (rs != null) { try { rs.close(); } catch (SQLException e) { System.err.println("Error al cerrar ResultSet: " + e.getMessage()); } }
                        if (cs != null) { try { cs.close(); } catch (SQLException e) { System.err.println("Error al cerrar CallableStatement: " + e.getMessage()); } }
                        if (con != null) {
                            try {
                                Conexion.closeConnection(con);
                            } catch (Exception e) { System.err.println("Error al cerrar conexión: " + e.getMessage()); }
                        }
                    }
                %>
            </tbody>
        </table>
        <%-- Se elimina el div con el botón "Volver al Dashboard" --%>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        function confirmDelete(idPago) {
            if (confirm('¿Está seguro de que desea eliminar este pago?')) {
                window.location.href = '<%= request.getContextPath() %>/delete_pago.jsp?id=' + idPago;
            }
        }
    </script>
</body>
</html>
