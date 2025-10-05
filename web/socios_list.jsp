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
    <title>Lista de Socios - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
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
            color: #007bff;
            font-weight: 600;
            margin-bottom: 30px;
        }
        .table thead {
            background-color: #007bff;
            color: white;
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
            <h1 class="text-center">Socios Registrados</h1>

            <%
                Connection con = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                String mensajeExito = null;
                String mensajeError = null;

                try {
                    con = conexion.Conexion.getConnection();

                    // Lógica para eliminar socio (se envía desde un formulario POST)
                    if ("POST".equalsIgnoreCase(request.getMethod())) {
                        String accion = request.getParameter("accion");
                        if ("eliminar".equals(accion)) {
                            int idEliminar = Integer.parseInt(request.getParameter("id"));
                            // Usamos sp_delete_socio según tu lista de procedimientos
                            String sqlDelete = "{call sp_delete_socio(?)}"; 
                            ps = con.prepareStatement(sqlDelete);
                            ps.setInt(1, idEliminar);
                            int filasAfectadas = ps.executeUpdate();
                            if (filasAfectadas > 0) {
                                mensajeExito = "Socio eliminado exitosamente.";
                            } else {
                                mensajeError = "No se pudo eliminar el socio. (Podría tener consumos o pagos asociados)";
                            }
                        }
                    }

                    // Mostrar mensajes de éxito o error
                    if (mensajeExito != null) {
            %>
                        <div class="alert alert-success" role="alert">
                            <%= mensajeExito %>
                        </div>
            <%
                    }
                    if (mensajeError != null) {
            %>
                        <div class="alert alert-danger" role="alert">
                            <%= mensajeError %>
                        </div>
            <%
                    }
            %>

            <a href="socios_form.jsp" class="btn btn-primary btn-lg mb-3">Registrar Nuevo Socio</a>
            </div>
            <a href="<%= request.getContextPath() %>/admin_dashboard.jsp" class="btn btn-secondary btn-lg mt-3">Volver al Inicio</a>
        </div>
            <div class="table-responsive">
                <table class="table table-striped table-hover">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Nombre</th>
                            <th>Dirección</th>
                            <th>Teléfono</th>
                            <th>Email</th>
                            <th>Acciones</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            try {
                                // Usamos sp_get_all_socios para listar todos
                                String sqlSocios = "{call sp_get_all_socios()}"; 
                                ps = con.prepareStatement(sqlSocios);
                                rs = ps.executeQuery();
                                
                                boolean haySocios = false;
                                if (rs.next()) {
                                    haySocios = true;
                                    do {
                        %>
                                        <tr>
                                            <td><%= rs.getInt("id") %></td>
                                            <td><%= rs.getString("nombre") %></td>
                                            <td><%= rs.getString("direccion") != null ? rs.getString("direccion") : "N/A" %></td>
                                            <td><%= rs.getString("telefono") != null ? rs.getString("telefono") : "N/A" %></td>
                                            <td><%= rs.getString("email") != null ? rs.getString("email") : "N/A" %></td>
                                            <td>
                                                <a href="socios_form.jsp?id=<%= rs.getInt("id") %>" class="btn btn-sm btn-info">Editar</a>
                                                <form action="socios_list.jsp" method="post" style="display:inline;" onsubmit="return confirm('¿Está seguro de que desea eliminar este socio? Esta acción es irreversible.');">
                                                    <input type="hidden" name="accion" value="eliminar">
                                                    <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                                                    <button type="submit" class="btn btn-sm btn-danger">Eliminar</button>
                                                </form>
                                            </td>
                                        </tr>
                        <%
                                    } while (rs.next());
                                } 
                                
                                if (!haySocios) {
                        %>
                                        <tr>
                                            <td colspan="6" class="text-center">No hay socios registrados.</td>
                                        </tr>
                        <%
                                }
                            } catch (SQLException e) {
                                System.err.println("Error al cargar la lista de socios: " + e.getMessage());
                                e.printStackTrace(); // Para ver el stack trace en la consola del servidor
                        %>
                                        <tr>
                                            <td colspan="6" class="text-center text-danger">Error al cargar socios: <%= e.getMessage() %></td>
                                        </tr>
                        <%
                            } finally {
                                if (rs != null) try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
                                if (ps != null) try { ps.close(); } catch (SQLException e) { e.printStackTrace(); }
                            }
                        %>
                    </tbody>
                </table>

    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>

<%
    } catch (Exception e) {
        mensajeError = "Error general de base de datos o conexión: " + e.getMessage();
        System.err.println(mensajeError);
%>
        <div class="alert alert-danger" role="alert">
            <%= mensajeError %>
        </div>
<%
    } finally {
        if (con != null) {
            conexion.Conexion.closeConnection(con);
        }
    }
%>