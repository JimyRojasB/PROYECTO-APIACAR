<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="conexion.Conexion" %>
<%@page import="java.text.SimpleDateFormat" %>
<%@page import="java.util.ArrayList" %>
<%@page import="java.util.List" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reporte de Pagos por Socio - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        body {
            background-color: #f8f9fa;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        .container {
            margin-top: 50px;
            margin-bottom: 50px;
            background-color: #ffffff;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
        }
        h1 {
            color: #28a745; /* Color para Pagos */
            font-weight: 600;
            margin-bottom: 30px;
        }
        .table th {
            background-color: #28a745;
            color: white;
        }
        .filter-form {
            margin-bottom: 30px;
            padding: 20px;
            border: 1px solid #e9ecef;
            border-radius: 5px;
            background-color: #f2f4f6;
        }
        .filter-form .form-group {
            margin-bottom: 15px;
        }
        .alert {
            margin-top: 20px;
        }
    </style>
</head>
<body>

<div class="container">
    <div class="row">
        <div class="col-md-12">
            <h1 class="text-center">Reporte de Pagos por Socio</h1>

            <div class="filter-form">
                <form action="report_pagos.jsp" method="get">
                    <div class="row">
                        <div class="col-md-6">
                            <div class="form-group">
                                <label for="id_socio">Seleccionar Socio:</label>
                                <select class="form-control" id="id_socio" name="id_socio">
                                    <option value="">Todos los Socios</option>
                                    <%
                                        Connection conSocios = null;
                                        PreparedStatement psSocios = null;
                                        ResultSet rsSocios = null;
                                        try {
                                            conSocios = conexion.Conexion.getConnection();
                                            String sqlSocios = "SELECT id, nombre FROM socios ORDER BY nombre";
                                            psSocios = conSocios.prepareStatement(sqlSocios);
                                            rsSocios = psSocios.executeQuery();
                                            while(rsSocios.next()) {
                                                int socioId = rsSocios.getInt("id");
                                                String socioNombre = rsSocios.getString("nombre");
                                    %>
                                                <option value="<%= socioId %>" <%= (request.getParameter("id_socio") != null && Integer.parseInt(request.getParameter("id_socio")) == socioId) ? "selected" : "" %>>
                                                    <%= socioNombre %>
                                                </option>
                                    <%
                                            }
                                        } catch (SQLException e) {
                                            System.err.println("Error al cargar socios para el filtro: " + e.getMessage());
                                            e.printStackTrace();
                                        } finally {
                                            if (rsSocios != null) { try { rsSocios.close(); } catch (SQLException e) { e.printStackTrace(); } }
                                            if (psSocios != null) { try { psSocios.close(); } catch (SQLException e) { e.printStackTrace(); } }
                                            if (conSocios != null) { conexion.Conexion.closeConnection(conSocios); }
                                        }
                                    %>
                                </select>
                            </div>
                        </div>
                        <div class="col-md-6 d-flex align-items-end">
                            <button type="submit" class="btn btn-primary w-100">Generar Reporte</button>
                        </div>
                    </div>
                </form>
            </div>

            <%
                Connection con = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                String mensajeError = null;
                SimpleDateFormat sdfDisplay = new SimpleDateFormat("dd/MM/yyyy");

                String idSocioParam = request.getParameter("id_socio");
                Integer idSocioFiltro = null;
                if (idSocioParam != null && !idSocioParam.isEmpty()) {
                    try {
                        idSocioFiltro = Integer.parseInt(idSocioParam);
                    } catch (NumberFormatException e) {
                        mensajeError = "El ID de socio no es válido.";
                    }
                }

                try {
                    con = conexion.Conexion.getConnection();

                    if (mensajeError == null) { // Solo proceder si no hay errores de entrada
                        String sql = "{call sp_get_pagos_por_socio(?)}";
                        ps = con.prepareStatement(sql);
                        if (idSocioFiltro != null) {
                            ps.setInt(1, idSocioFiltro);
                        } else {
                            ps.setNull(1, java.sql.Types.INTEGER);
                        }

                        rs = ps.executeQuery();
            %>
                        <% if (mensajeError != null) { %>
                            <div class="alert alert-danger" role="alert">
                                <%= mensajeError %>
                            </div>
                        <% } %>

                        <div class="table-responsive">
                            <table class="table table-bordered table-hover">
                                <thead>
                                    <tr>
                                        <th>ID Pago</th>
                                        <th>Socio</th>
                                        <th>Monto Pagado</th>
                                        <th>Fecha de Pago</th>
                                        <th>Método de Pago</th>
                                        <th>Referencia</th>
                                        <th>Recibo #</th>
                                        <th>Consumo (m³)</th>
                                        <th>Mes Consumo</th>
                                        <th>Año Consumo</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        boolean hayRegistros = false;
                                        while (rs.next()) {
                                            hayRegistros = true;
                                    %>
                                        <tr>
                                            <td><%= rs.getInt("id_pago") %></td>
                                            <td><%= rs.getString("nombre_socio") %></td>
                                            <td><%= String.format("%.2f", rs.getBigDecimal("monto_pagado")) %></td>
                                            <td><%= sdfDisplay.format(rs.getDate("fecha_pago")) %></td>
                                            <td><%= rs.getString("medio_pago") %></td>
                                            <td><%= rs.getString("referencia_pago") != null ? rs.getString("referencia_pago") : "N/A" %></td>
                                            <td><%= rs.getInt("id_recibo") %></td>
                                            <td><%= String.format("%.2f", rs.getBigDecimal("consumo_total")) %></td>
                                            <td><%= rs.getString("mes_consumo") %></td>
                                            <td><%= rs.getInt("anio_consumo") %></td>
                                        </tr>
                                    <%
                                        }
                                        if (!hayRegistros) {
                                    %>
                                        <tr>
                                            <td colspan="10" class="text-center">No se encontraron pagos para los filtros seleccionados.</td>
                                        </tr>
                                    <%
                                        }
                                    %>
                                </tbody>
                            </table>
                        </div>

                        <a href="reports_menu.jsp" class="btn btn-secondary mt-3">Volver al Menú de Reportes</a>
                        <a href="<%= request.getContextPath() %>/inicio.jsp" class="btn btn-info mt-3">Volver al Inicio</a>

            <%
                    } // Fin del if (mensajeError == null)
                } catch (SQLException e) {
                    mensajeError = "Error al generar el reporte de pagos: " + e.getMessage();
                    System.err.println(mensajeError);
                    e.printStackTrace();
            %>
                    <div class="alert alert-danger" role="alert">
                        <%= mensajeError %>
                    </div>
            <%
                } catch (Exception e) {
                    mensajeError = "Error general en report_pagos.jsp: " + e.getMessage();
                    System.err.println(mensajeError);
                    e.printStackTrace();
            %>
                    <div class="alert alert-danger" role="alert">
                        <%= mensajeError %>
                    </div>
            <%
                } finally {
                    if (rs != null) { try { rs.close(); } catch (SQLException e) { e.printStackTrace(); } }
                    if (ps != null) { try { ps.close(); } catch (SQLException e) { e.printStackTrace(); } }
                    if (con != null) { conexion.Conexion.closeConnection(con); }
                }
            %>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>