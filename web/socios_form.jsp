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
    <title>Gestión de Socios - APIACAR</title>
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
            color: #007bff; /* Color para Socios, similar al botón en inicio.jsp */
            font-weight: 600;
            margin-bottom: 30px;
        }
        .form-label {
            font-weight: bold;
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
            <h1 class="text-center">Gestión de Socios</h1>

            <%
                Connection con = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                String mensajeExito = null;
                String mensajeError = null;

                int idSocio = 0; // Para la edición, 0 si es nuevo registro
                String nombre = "";
                String direccion = "";
                String telefono = "";
                String email = "";

                try {
                    con = conexion.Conexion.getConnection();

                    // Lógica para manejar el envío del formulario (POST)
                    if ("POST".equalsIgnoreCase(request.getMethod())) {
                        String accion = request.getParameter("accion"); // 'registrar' o 'editar'
                        nombre = request.getParameter("nombre");
                        direccion = request.getParameter("direccion");
                        telefono = request.getParameter("telefono");
                        email = request.getParameter("email");
                        
                        // Si el ID existe en el formulario, es una edición
                        if (request.getParameter("idSocio") != null && !request.getParameter("idSocio").isEmpty()) {
                            idSocio = Integer.parseInt(request.getParameter("idSocio"));
                        }

                        if ("registrar".equals(accion)) {
                            // Usamos sp_insert_socio según tu lista de procedimientos almacenados
                            String sqlInsert = "{call sp_insert_socio(?, ?, ?, ?)}"; 
                            ps = con.prepareStatement(sqlInsert);
                            ps.setString(1, nombre);
                            ps.setString(2, direccion);
                            ps.setString(3, telefono);
                            ps.setString(4, email);
                            ps.executeUpdate();
                            mensajeExito = "Socio registrado exitosamente.";
                            // Limpiar campos después de registrar para un nuevo formulario
                            nombre = ""; direccion = ""; telefono = ""; email = "";
                            idSocio = 0; // Asegurar que el formulario vuelva a modo registro
                        } else if ("editar".equals(accion) && idSocio > 0) {
                            // Usamos sp_update_socio según tu lista de procedimientos almacenados
                            String sqlUpdate = "{call sp_update_socio(?, ?, ?, ?, ?)}"; 
                            ps = con.prepareStatement(sqlUpdate);
                            ps.setInt(1, idSocio);
                            ps.setString(2, nombre);
                            ps.setString(3, direccion);
                            ps.setString(4, telefono);
                            ps.setString(5, email);
                            ps.executeUpdate();
                            mensajeExito = "Socio actualizado exitosamente.";
                        }
                        
                    } else { // Lógica para cargar datos si es una solicitud GET (para editar)
                        String idParam = request.getParameter("id");
                        if (idParam != null && !idParam.isEmpty()) {
                            idSocio = Integer.parseInt(idParam);
                            // Usamos sp_get_socio_by_id según tu lista de procedimientos almacenados
                            String sqlSelect = "{call sp_get_socio_by_id(?)}"; 
                            ps = con.prepareStatement(sqlSelect);
                            ps.setInt(1, idSocio);
                            rs = ps.executeQuery();
                            if (rs.next()) {
                                nombre = rs.getString("nombre");
                                direccion = rs.getString("direccion");
                                telefono = rs.getString("telefono");
                                email = rs.getString("email");
                                // Aquí puedes añadir más campos si los tienes en tu tabla socios (ej. dni, apellido)
                            } else {
                                mensajeError = "Socio no encontrado.";
                                idSocio = 0; // Resetear idSocio si no se encuentra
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

            <h2 class="mt-4 mb-3"><%= (idSocio > 0 ? "Editar Socio" : "Registrar Nuevo Socio") %></h2>
            <form action="<%= request.getRequestURI() %>" method="post" class="needs-validation" novalidate>
                <input type="hidden" name="idSocio" value="<%= idSocio %>">
                <input type="hidden" name="accion" value="<%= (idSocio > 0 ? "editar" : "registrar") %>">

                <div class="mb-3">
                    <label for="nombre" class="form-label">Nombre:</label>
                    <input type="text" class="form-control" id="nombre" name="nombre" value="<%= nombre %>" placeholder="Ingrese nombre del socio" required>
                    <div class="invalid-feedback">
                        Por favor, ingrese el nombre del socio.
                    </div>
                </div>
                <div class="mb-3">
                    <label for="direccion" class="form-label">Dirección:</label>
                    <input type="text" class="form-control" id="direccion" name="direccion" value="<%= direccion %>" placeholder="Ingrese dirección" required>
                    <div class="invalid-feedback">
                        Por favor, ingrese la dirección.
                    </div>
                </div>
                <div class="mb-3">
                    <label for="telefono" class="form-label">Teléfono:</label>
                    <input type="text" class="form-control" id="telefono" name="telefono" value="<%= telefono %>" placeholder="Ingrese número de teléfono" required>
                    <div class="invalid-feedback">
                        Por favor, ingrese el teléfono.
                    </div>
                </div>
                <div class="mb-3">
                    <label for="email" class="form-label">Email:</label>
                    <input type="email" class="form-control" id="email" name="email" value="<%= email %>" placeholder="Ingrese email" required>
                    <div class="invalid-feedback">
                        Por favor, ingrese un email válido.
                    </div>
                </div>

                <button type="submit" class="btn btn-primary btn-lg"><%= (idSocio > 0 ? "Actualizar Socio" : "Registrar Socio") %></button>
                <a href="socios_list.jsp" class="btn btn-secondary btn-lg ms-2">Volver al Listado</a>
                <a href="<%= request.getContextPath() %>/inicio.jsp" class="btn btn-dark btn-lg ms-2">Volver al Inicio</a>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script>
    // Script para validación de Bootstrap
    (function () {
        'use strict'
        var forms = document.querySelectorAll('.needs-validation')
        Array.prototype.slice.call(forms)
            .forEach(function (form) {
                form.addEventListener('submit', function (event) {
                    if (!form.checkValidity()) {
                        event.preventDefault()
                        event.stopPropagation()
                    }
                    form.classList.add('was-validated')
                }, false)
            })
    })()
</script>

</body>
</html>

<%
    } catch (Exception e) {
        mensajeError = "Error general de base de datos o conexión: " + e.getMessage();
        System.err.println(mensajeError); // Imprime el error en la consola del servidor
%>
        <div class="alert alert-danger" role="alert">
            <%= mensajeError %>
        </div>
<%
    } finally {
        if (rs != null) try { rs.close(); } catch (SQLException e) { e.printStackTrace(); }
        if (ps != null) try { ps.close(); } catch (SQLException e) { e.printStackTrace(); }
        if (con != null) {
            conexion.Conexion.closeConnection(con);
        }
    }
%>