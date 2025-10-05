<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.CallableStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="conexion.Conexion"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Registrar Socio - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f8f9fa;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }
        .register-container {
            max-width: 500px;
            width: 100%;
            background-color: #fff;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
        }
        h2 {
            text-align: center;
            margin-bottom: 30px;
            color: #007bff;
        }
        .form-label {
            font-weight: bold;
        }
        .btn-primary {
            background-color: #007bff;
            border-color: #007bff;
        }
        .btn-primary:hover {
            background-color: #0056b3;
            border-color: #0056b3;
        }
        .btn-secondary-custom { /* Estilo para el botón "Volver a Inicio" */
            background-color: #6c757d;
            border-color: #6c757d;
            color: white;
            padding: 10px 20px;
            border-radius: 5px;
            font-size: 1.1em;
            width: 100%;
            margin-top: 10px; /* Espacio superior */
        }
        .btn-secondary-custom:hover {
            background-color: #5a6268;
            border-color: #5a6268;
        }
        .alert {
            margin-top: 20px;
        }
    </style>
</head>
<body>

    <%
        String mensajeError = null;
        String mensajeExito = null;
        Connection con = null;
        CallableStatement cs = null;
        ResultSet rs = null;

        // Clase interna simple para almacenar ID y Nombre del Socio
        class Socio {
            int id;
            String nombre;
            public Socio(int id, String nombre) {
                this.id = id;
                this.nombre = nombre;
            }
            public int getId() { return id; }
            public String getNombre() { return nombre; }
        }
        List<Socio> listaSocios = new ArrayList<Socio>();

        try {
            con = Conexion.getConnection();

            // Cargar lista de socios para el dropdown
            CallableStatement csSocios = null;
            ResultSet rsSocios = null;
            try {
                String sqlSocios = "{call sp_get_all_socios()}"; // Tu SP para obtener todos los socios
                csSocios = con.prepareCall(sqlSocios);
                rsSocios = csSocios.executeQuery();
                while (rsSocios.next()) {
                    listaSocios.add(new Socio(rsSocios.getInt("id"), rsSocios.getString("nombre")));
                }
            } catch (SQLException e) {
                mensajeError = "Error de base de datos al cargar la lista de socios: " + e.getMessage();
                System.err.println("Error SQLException al cargar socios en registro_socio.jsp: " + e.getMessage());
                e.printStackTrace();
            } finally {
                if (rsSocios != null) { try { rsSocios.close(); } catch (SQLException e) { System.err.println("Error al cerrar rsSocios: " + e.getMessage()); } }
                if (csSocios != null) { try { csSocios.close(); } catch (SQLException e) { System.err.println("Error al cerrar csSocios: " + e.getMessage()); } }
            }

            // Si el formulario fue enviado (POST)
            if ("POST".equalsIgnoreCase(request.getMethod())) {
                String usuario = request.getParameter("usuario");
                String contrasena = request.getParameter("contrasena");
                String idSocioParam = request.getParameter("idSocio");

                if (usuario == null || usuario.isEmpty() || contrasena == null || contrasena.isEmpty() || idSocioParam == null || idSocioParam.isEmpty()) {
                    mensajeError = "Por favor, complete todos los campos.";
                } else {
                    try {
                        int idSocioSeleccionado = Integer.parseInt(idSocioParam);

                        // Asumiendo sp_insert_user(IN p_username, IN p_password, IN p_id_socio)
                        String sqlInsertUser = "{call sp_insert_user(?, ?, ?)}";
                        cs = con.prepareCall(sqlInsertUser);
                        cs.setString(1, usuario);
                        cs.setString(2, contrasena);
                        cs.setInt(3, idSocioSeleccionado);

                        cs.executeUpdate();
                        mensajeExito = "¡Cuenta creada exitosamente! Ahora puedes iniciar sesión.";
                        // Opcional: limpiar campos después de un registro exitoso
                        usuario = "";
                        contrasena = "";
                        idSocioParam = "";

                    } catch (NumberFormatException e) {
                        mensajeError = "ID de socio inválido.";
                        System.err.println("Error NumberFormatException en registro_socio.jsp (POST): " + e.getMessage());
                        e.printStackTrace();
                    } catch (SQLException e) {
                        // Manejar error si el usuario ya existe o el id_socio ya tiene una cuenta
                        if (e.getMessage().contains("Duplicate entry")) {
                             mensajeError = "El nombre de usuario o el socio seleccionado ya tiene una cuenta registrada.";
                        } else {
                            mensajeError = "Error de base de datos al registrar la cuenta: " + e.getMessage();
                        }
                        System.err.println("Error SQLException en registro_socio.jsp (POST): " + e.getMessage());
                        e.printStackTrace();
                    }
                }
            }

        } catch (Exception e) {
            mensajeError = "Error general en la página de registro: " + e.getMessage();
            System.err.println("Error general en registro_socio.jsp: " + e.getMessage());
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

    <div class="register-container">
        <h2>Registrar Nueva Cuenta</h2>

        <% if (mensajeError != null) { %>
            <div class="alert alert-danger" role="alert">
                <%= mensajeError %>
            </div>
        <% } else if (mensajeExito != null) { %>
            <div class="alert alert-success" role="alert">
                <%= mensajeExito %>
            </div>
        <% } %>

        <form action="registro_socio.jsp" method="post">
            <div class="mb-3">
                <label for="usuario" class="form-label">Usuario:</label>
                <input type="text" class="form-control" id="usuario" name="usuario" required value="<%= request.getParameter("usuario") != null ? request.getParameter("usuario") : "" %>">
            </div>
            <div class="mb-3">
                <label for="contrasena" class="form-label">Contraseña:</label>
                <input type="password" class="form-control" id="contrasena" name="contrasena" required>
            </div>
            <div class="mb-3">
                <label for="idSocio" class="form-label">Socio Asociado:</label>
                <select class="form-select" id="idSocio" name="idSocio" required>
                    <option value="">Seleccione un socio</option>
                    <% 
                    // Si hubo un error en el POST, intentar mantener la selección
                    int selectedSocioId = 0;
                    try {
                        if (request.getParameter("idSocio") != null && !request.getParameter("idSocio").isEmpty()) {
                            selectedSocioId = Integer.parseInt(request.getParameter("idSocio"));
                        }
                    } catch (NumberFormatException e) { /* Ignorar si no es un número válido */ }

                    for (Socio socio : listaSocios) { 
                    %>
                        <option value="<%= socio.getId() %>" <%= (selectedSocioId == socio.getId()) ? "selected" : "" %>>
                            <%= socio.getNombre() %> (ID: <%= socio.getId() %>)
                        </option>
                    <% } %>
                </select>
            </div>
            <div class="d-grid gap-2 mb-3">
                <button type="submit" class="btn btn-primary">Registrar Cuenta</button>
                <a href="<%= request.getContextPath() %>/home   .jsp" class="btn btn-secondary-custom">Volver a Inicio</a>
            </div>
            <div class="text-center">
                <p>¿Ya tienes cuenta? <a href="login.jsp" class="btn-link">Inicia sesión aquí</a></p>
            </div>
        </form>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
