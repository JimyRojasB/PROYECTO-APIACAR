<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="conexion.Conexion" %>
<%@page import="java.text.SimpleDateFormat" %>
<%@page import="java.util.Date" %>
<%@page import="java.util.ArrayList" %>
<%@page import="java.util.List" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reporte de Consumos Mensuales - APIACAR</title>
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
            color: #17a2b8; /* Color para Consumos */
            font-weight: 600;
            margin-bottom: 30px;
        }
        .table th {
            background-color: #17a2b8;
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
            <h1 class="text-center">Reporte de Consumos Mensuales</h1>

            <div class="filter-form">
                <form action="report_consumos.jsp" method="get">
                    <div class="row">
                        <div class="col-md-4">
                            <div class="form-group">
                                <label for="mes">Mes:</label>
                                <select class="form-control" id="mes" name="mes">
                                    <option value="">Todos</option>
                                    <option value="Enero" <%= "Enero".equals(request.getParameter("mes")) ? "selected" : "" %>>Enero</option>
                                    <option value="Febrero" <%= "Febrero".equals(request.getParameter("mes")) ? "selected" : "" %>>Febrero</option>
                                    <option value="Marzo" <%= "Marzo".equals(request.getParameter("mes")) ? "selected" : "" %>>Marzo</option>
                                    <option value="Abril" <%= "Abril".equals(request.getParameter("mes")) ? "selected" : "" %>>Abril</option>
                                    <option value="Mayo" <%= "Mayo".equals(request.getParameter("mes")) ? "selected" : "" %>>Mayo</option>
                                    <option value="Junio" <%= "Junio".equals(request.getParameter("mes")) ? "selected" : "" %>>Junio</option>
                                    <option value="Julio" <%= "Julio".equals(request.getParameter("mes")) ? "selected" : "" %>>Julio</option>
                                    <option value="Agosto" <%= "Agosto".equals(request.getParameter("mes")) ? "selected" : "" %>>Agosto</option>
                                    <option value="Septiembre" <%= "Septiembre".equals(request.getParameter("mes")) ? "selected" : "" %>>Septiembre</option>
                                    <option value="Octubre" <%= "Octubre".equals(request.getParameter("mes")) ? "selected" : "" %>>Octubre</option>
                                    <option value="Noviembre" <%= "Noviembre".equals(request.getParameter("mes")) ? "selected" : "" %>>Noviembre</option>
                                    <option value="Diciembre" <%= "Diciembre".equals(request.getParameter("mes")) ? "selected" : "" %>>Diciembre</option>
                                </select>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="form-group">
                                <label for="anio">Año:</label>
                                <input type="number" class="form-control" id="anio" name="anio" value="<%= request.getParameter("anio") != null ? request.getParameter("anio") : "" %>" placeholder="Ej: 2023">
                            </div>
                        </div>
                        <div class="col-md-4 d-flex align-items-end">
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
                SimpleDateFormat sdfDisplay = new SimpleDateFormat("dd/MM/yyyy HH:mm:ss");

                String mesFiltro = request.getParameter("mes");
                String anioParam = request.getParameter("anio");
                Integer anioFiltro = null;
                if (anioParam != null && !anioParam.isEmpty()) {
                    try {
                        anioFiltro = Integer.parseInt(anioParam);
                    } catch (NumberFormatException e) {
                        mensajeError = "El año ingresado no es válido.";
                    }
                }

                try {
                    con = conexion.Conexion.getConnection();

                    if (mensajeError == null) { // Solo proceder si no hay errores de entrada
                        String sql = "{call sp_get_consumos_mensuales(?, ?)}";
                        ps = con.prepareStatement(sql);
                        if (mesFiltro != null && !mesFiltro.isEmpty()) {
                            ps.setString(1, mesFiltro);
                        } else {
                            ps.setNull(1, java.sql.Types.VARCHAR);
                        }
                        if (anioFiltro != null) {
                            ps.setInt(2, anioFiltro);
                        } else {
                            ps.setNull(2, java.sql.Types.INTEGER);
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
                                        <th>ID Consumo</th>
                                        <th>Socio</th>
                                        <th>Lect. Ant. (m³)</th>
                                        <th>Lect. Act. (m³)</th>
                                        <th>Consumo Total (m³)</th>
                                        <th>Mes</th>
                                        <th>Año</th>
                                        <th>Fecha Registro</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <%
                                        boolean hayRegistros = false;
                                        while (rs.next()) {
                                            hayRegistros = true;
                                    %>
                                        <tr>
                                            <td><%= rs.getInt("id_consumo") %></td>
                                            <td><%= rs.getString("nombre_socio") %></td>
                                            <td><%= String.format("%.2f", rs.getBigDecimal("lectura_mes_anterior")) %></td>
                                            <td><%= String.format("%.2f", rs.getBigDecimal("lectura_mes_actual")) %></td>
                                            <td><%= String.format("%.2f", rs.getBigDecimal("consumo_total")) %></td>
                                            <td><%= rs.getString("mes") %></td>
                                            <td><%= rs.getInt("anio") %></td>
                                            <td><%= sdfDisplay.format(rs.getTimestamp("fecha_registro")) %></td>
                                        </tr>
                                    <%
                                        }
                                        if (!hayRegistros) {
                                    %>
                                        <tr>
                                            <td colspan="8" class="text-center">No se encontraron consumos para los filtros seleccionados.</td>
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
                    mensajeError = "Error al generar el reporte de consumos: " + e.getMessage();
                    System.err.println(mensajeError);
                    e.printStackTrace();
            %>
                    <div class="alert alert-danger" role="alert">
                        <%= mensajeError %>
                    </div>
            <%
                } catch (Exception e) {
                    mensajeError = "Error general en report_consumos.jsp: " + e.getMessage();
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