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
    <title>Mis Recibos de Luz - APIACAR</title>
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
            color: #17a2b8; /* Color azul para Recibos */
        }
        .table th {
            background-color: #17a2b8; /* Color azul para encabezados */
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
        .btn-home-custom {
            background-color: #6f42c1; /* Un color púrpura */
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
            response.sendRedirect(request.getContextPath() + "/login.jsp?msg=" + URLEncoder.encode("Por favor, inicie sesión para acceder.", "UTF-8"));
            return;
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
            homePageUrl = request.getContextPath() + "/socio_dashboard.jsp"; 
        }
    %>

    <div class="container">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h2>Mis Recibos de Luz</h2>
            <div>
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
                    <th>ID Recibo</th>
                    <th>Mes Consumo</th>
                    <th>Año Consumo</th>
                    <th>Consumo Total (Kwh)</th>
                    <th>Monto a Pagar (S/.)</th>
                    <th>Fecha Emisión</th>
                    <th>Fecha Vencimiento</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
                <%
                    try {
                        con = Conexion.getConnection();
                        String sql = "{call sp_get_recibos_by_socio(?)}"; // Nuevo SP para obtener recibos por socio
                        cs = con.prepareCall(sql);
                        cs.setInt(1, idSocioAutenticado);

                        rs = cs.executeQuery();

                        if (!rs.isBeforeFirst()) { 
                %>
                            <tr>
                                <td colspan="8" class="text-center">
                                    No hay recibos de luz registrados para este socio.
                                </td>
                            </tr>
                <%
                        } else {
                            while (rs.next()) {
                %>
                                <tr>
                                    <td><%= rs.getInt("id_consumo") %></td>
                                    <td><%= rs.getString("mes_consumo") != null ? rs.getString("mes_consumo").substring(0, 1).toUpperCase() + rs.getString("mes_consumo").substring(1) : "N/A" %></td>
                                    <td><%= rs.getObject("anio_consumo") != null ? rs.getInt("anio_consumo") : "N/A" %></td>
                                    <td><%= rs.getBigDecimal("consumo_total") != null ? String.format("%.2f", rs.getBigDecimal("consumo_total")) : "0.00" %></td>
                                    <td><%= rs.getBigDecimal("monto_a_pagar") != null ? String.format("%.2f", rs.getBigDecimal("monto_a_pagar")) : "0.00" %></td>
                                    <td><%= rs.getTimestamp("fecha_emision_recibo") != null ? sdf.format(rs.getTimestamp("fecha_emision_recibo")) : "N/A" %></td>
                                    <td><%= rs.getDate("fecha_vencimiento_recibo") != null ? sdf.format(rs.getDate("fecha_vencimiento_recibo")) : "N/A" %></td>
                                    <td>
                                        <a href="<%= request.getContextPath() %>/recibo_consumo.jsp?idConsumo=<%= rs.getInt("id_consumo") %>" class="btn btn-info btn-sm btn-action" target="_blank">
                                            <i class="fas fa-receipt"></i> Ver Recibo
                                        </a>
                                    </td>
                                </tr>
                <%
                            }
                        }
                    } catch (SQLException e) {
                        mensajeError = "Error de base de datos al cargar los recibos: " + e.getMessage();
                        System.err.println("Error SQLException en recibos_list.jsp: " + e.getMessage());
                        e.printStackTrace();
                    } catch (Exception e) {
                        mensajeError = "Error inesperado al cargar los recibos: " + e.getMessage();
                        System.err.println("Error general en recibos_list.jsp: " + e.getMessage());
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
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
