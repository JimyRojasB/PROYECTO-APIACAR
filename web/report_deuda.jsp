<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="conexion.Conexion" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reporte de Socios con Deuda Pendiente - APIACAR</title>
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
            color: #ffc107; /* Color para Deuda, con texto oscuro */
            font-weight: 600;
            margin-bottom: 30px;
        }
        .table th {
            background-color: #ffc107;
            color: #212529; /* Texto oscuro */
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
            <h1 class="text-center">Socios con Deuda Pendiente</h1>

            <%
                Connection con = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                String mensajeError = null;

                try {
                    con = conexion.Conexion.getConnection();

                    String sql = "{call sp_get_socios_con_deuda()}";
                    ps = con.prepareStatement(sql);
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
                                    <th>ID Socio</th>
                                    <th>Nombre</th>
                                    <th>Dirección</th>
                                    <th>Teléfono</th>
                                    <th>Email</th>
                                    <th>Monto Pendiente</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    boolean hayRegistros = false;
                                    while (rs.next()) {
                                        hayRegistros = true;
                                %>
                                    <tr>
                                        <td><%= rs.getInt("id_socio") %></td>
                                        <td><%= rs.getString("nombre_socio") %></td>
                                        <td><%= rs.getString("direccion") %></td>
                                        <td><%= rs.getString("telefono") %></td>
                                        <td><%= rs.getString("email") %></td>
                                        <td><%= String.format("%.2f", rs.getBigDecimal("monto_pendiente")) %></td>
                                    </tr>
                                <%
                                    }
                                    if (!hayRegistros) {
                                %>
                                    <tr>
                                        <td colspan="6" class="text-center">No hay socios con deuda pendiente.</td>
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
                } catch (SQLException e) {
                    mensajeError = "Error al generar el reporte de deuda: " + e.getMessage();
                    System.err.println(mensajeError);
                    e.printStackTrace();
            %>
                    <div class="alert alert-danger" role="alert">
                        <%= mensajeError %>
                    </div>
            <%
                } catch (Exception e) {
                    mensajeError = "Error general en report_deuda.jsp: " + e.getMessage();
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