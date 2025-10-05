<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.CallableStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="conexion.Conexion"%> <%-- Importa tu clase de conexión --%>
<%@page import="javax.servlet.http.HttpSession"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Inicio de Sesión - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background-color: #f0f2f5; /* Fondo más suave */
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            font-family: Arial, sans-serif; /* Fuente legible */
        }
        .login-container {
            background-color: #ffffff;
            padding: 40px;
            border-radius: 10px; /* Bordes más redondeados */
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1); /* Sombra más pronunciada */
            width: 100%;
            max-width: 400px;
            text-align: center;
        }
        .login-header {
            text-align: center;
            margin-bottom: 30px;
        }
        .login-header h2 {
            color: #007bff; /* Azul para el título */
            font-weight: bold;
        }
        .form-control {
            border-radius: 5px;
            margin-bottom: 15px;
        }
        .btn-primary {
            background-color: #007bff;
            border-color: #007bff;
            color: white;
            padding: 10px 20px;
            border-radius: 5px;
            font-size: 1.1em;
            width: 100%; /* Botón de ancho completo */
        }
        .btn-primary:hover {
            background-color: #0056b3;
            border-color: #004085;
        }
        .btn-secondary-custom { /* Nuevo estilo para el botón "Volver a Inicio" */
            background-color: #6c757d; /* Gris para el botón de volver */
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
            border-color: #545b62;
        }
        .alert {
            margin-top: 20px;
            border-radius: 5px;
        }
        .alert-danger {
            background-color: #f8d7da;
            color: #721c24;
            border-color: #f5c6cb;
        }
        .alert-info {
            background-color: #d1ecf1;
            color: #0c5460;
            border-color: #bee5eb;
        }
    </style>
</head>
<body>

<%
    String mensaje = request.getParameter("msg"); // Usamos 'mensaje' para el mensaje general
    if (mensaje != null) {
        mensaje = java.net.URLDecoder.decode(mensaje, "UTF-8");
    }

    String logoutParam = request.getParameter("logout"); // Para manejar el logout

    // Lógica de autenticación si el formulario fue enviado
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        Connection conn = null;
        CallableStatement cs = null;
        ResultSet rs = null;

        try {
            conn = Conexion.getConnection(); // MANTENIDO: No se modifica la forma de conexión

            if (conn == null) {
                throw new SQLException("No se pudo establecer la conexión a la base de datos.");
            }

            // CAMBIO CLAVE: Llamar al procedimiento almacenado que devuelve el rol y id_socio
            String sqlCall = "{call sp_authenticate_user_and_get_details(?, ?)}";
            cs = conn.prepareCall(sqlCall);
            cs.setString(1, username);
            cs.setString(2, password); // ¡RECORDATORIO: En producción, usar hash de contraseña!

            rs = cs.executeQuery();

            // Si rs.next() devuelve true, significa que se encontró una fila, es decir, las credenciales son válidas.
            if (rs.next()) {
                boolean autenticado = rs.getBoolean("isAuthenticated");
                int idUsuario = rs.getInt("id_usuario");
                String nombreUsuario = rs.getString("nombreUsuario");
                int idSocio = rs.getInt("id_socio");
                String rol = rs.getString("rol");

                if (autenticado) {
                    // Credenciales válidas: crear sesión y guardar atributos
                    session.setAttribute("idUsuario", idUsuario);
                    session.setAttribute("nombreUsuario", nombreUsuario);
                    session.setAttribute("idSocio", idSocio); // Guardar id_socio en sesión
                    session.setAttribute("rol", rol);          // Guardar rol en sesión

                    // Redirigir según el rol del usuario
                    if ("administrador".equalsIgnoreCase(rol)) {
                        response.sendRedirect(request.getContextPath() + "/admin_dashboard.jsp");
                    } else if ("socio".equalsIgnoreCase(rol)) {
                        response.sendRedirect(request.getContextPath() + "/socio_dashboard.jsp"); // CAMBIO: Redirigir a socio_dashboard.jsp
                    } else {
                        // Rol desconocido o no manejado
                        mensaje = "Rol de usuario desconocido o no autorizado.";
                    }
                    return; // Importante para detener la ejecución de la JSP después de la redirección
                } else {
                    // Este caso debería ser raro si rs.next() es true, pero lo mantenemos por robustez
                    mensaje = "Usuario o contraseña inválidos.";
                }
            } else { // Si no se encontró ninguna fila, las credenciales son inválidas.
                mensaje = "Usuario o contraseña inválidos."; // Mensaje más específico
            }

        } catch (SQLException e) {
            mensaje = "Error de base de datos: " + e.getMessage();
            System.err.println("Error de SQL en login.jsp: " + e.getMessage());
            e.printStackTrace();
        } catch (RuntimeException e) { // Captura excepciones de tu clase Conexion si lanza RuntimeException
            mensaje = e.getMessage();
            System.err.println("Error en login.jsp (RuntimeException): " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) { // Captura cualquier otra excepción inesperada
            mensaje = "Ocurrió un error inesperado durante el inicio de sesión: " + e.getMessage();
            System.err.println("Error inesperado en login.jsp: " + e.getMessage());
            e.printStackTrace();
        } finally {
            // Cerrar recursos de la base de datos
            if (rs != null) { try { rs.close(); } catch (SQLException e) { System.err.println("Error al cerrar ResultSet: " + e.getMessage()); } }
            if (cs != null) { try { cs.close(); } catch (SQLException e) { System.err.println("Error al cerrar CallableStatement: " + e.getMessage()); } }
            Conexion.closeConnection(conn); // MANTENIDO: No se modifica la forma de cerrar la conexión
        }
    } else if ("true".equals(logoutParam)) {
        // Mensaje de logout si viene de una redirección de logout
        mensaje = "Sesión cerrada exitosamente.";
    }
%>

<div class="login-container">
    <div class="login-header">
        <h2 class="mb-3">Bienvenido a APIACAR</h2>
        <p class="text-muted">Inicia sesión para continuar</p>
    </div>

    <% if (mensaje != null && !mensaje.isEmpty()) { %>
        <div class="alert <%= "Sesión cerrada exitosamente.".equals(mensaje) ? "alert-info" : "alert-danger" %> mb-3" role="alert">
            <%= mensaje %>
        </div>
    <% } %>

    <form action="login.jsp" method="post">
        <div class="mb-3">
            <label for="username" class="form-label">Usuario:</label>
            <input type="text" class="form-control" id="username" name="username" required>
        </div>
        <div class="mb-3">
            <label for="password" class="form-label">Contraseña:</label>
            <input type="password" class="form-control" id="password" name="password" required>
        </div>
        <div class="d-grid gap-2">
            <button type="submit" class="btn btn-primary">Ingresar</button>
            <a href="<%= request.getContextPath() %>/inicio.jsp" class="btn btn-secondary-custom">Volver a Inicio</a>
        </div>
    </form>
    <div class="text-center mt-3">
        <p>¿No tienes cuenta? <a href="registro_socio.jsp" class="btn-link">Regístrate aquí</a></p>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
