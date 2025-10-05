<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="javax.servlet.http.HttpSession"%>
<%@page import="java.net.URLEncoder"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Panel de Socio - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            background-color: #f8f9fa; /* Fondo blanco grisáceo */
            font-family: Arial, sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
        }
        .contenedor_panel {
            background-color: #ffffff;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
            width: 100%;
            max-width: 600px;
            text-align: center;
        }
        .encabezado_panel {
            margin-bottom: 30px;
            color: #007bff; /* Azul para socios */
        }
        .enlace_cerrar_sesion {
            margin-top: 30px;
        }
        .icono_usuario {
            font-size: 3em;
            color: #007bff;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>

<%
    // Recuperar atributos de la sesión
    String nombreUsuario = (String) session.getAttribute("nombreUsuario");
    Integer idUsuario = (Integer) session.getAttribute("idUsuario");
    Integer idSocio = (Integer) session.getAttribute("idSocio"); // id_socio
    String rol = (String) session.getAttribute("rol");

    // Verificar si el usuario está autenticado y es un socio
    if (nombreUsuario == null || !"socio".equalsIgnoreCase(rol) || idSocio == null) {
        // Si no está autenticado, no es socio o no tiene id_socio, redirigir al login
        response.sendRedirect(request.getContextPath() + "/login.jsp?msg=" + URLEncoder.encode("Acceso no autorizado.", "UTF-8"));
        return;
    }
%>

<div class="contenedor_panel">
    <i class="fas fa-user icono_usuario"></i>
    <div class="encabezado_panel">
        <h2>Bienvenido, <%= nombreUsuario %> (Socio)</h2>
        <p class="text-muted">ID de Socio: <%= idSocio %></p>
    </div>

    <div class="opciones_socio">
        <p>Aquí puedes ver tu información sobre tus recibos</p>
        <ul class="list-group">
            <li class="list-group-item">
                <%-- Enlace para ver los consumos del socio --%>
                <a href="<%= request.getContextPath() %>/consumos_list.jsp?idSocio=<%= idSocio %>" class="btn btn-outline-primary w-100">
                    <i class="fas fa-water me-2"></i> Ver Mis Consumos
                </a>
            </li>
            <li class="list-group-item mt-2">
                <%-- Enlace para ver los pagos del socio --%>
                <a href="<%= request.getContextPath() %>/pagos_list.jsp?idSocio=<%= idSocio %>" class="btn btn-outline-success w-100">
                    <i class="fas fa-receipt me-2"></i> Ver Mis Pagos
                </a>
            </li>
            <li class="list-group-item mt-2">
                <%-- Enlace para ver los recibos del socio --%>
                <a href="<%= request.getContextPath() %>/recibos_list.jsp?idSocio=<%= idSocio %>" class="btn btn-outline-info w-100">
                    <i class="fas fa-file-invoice-dollar me-2"></i> Ver Mis Recibos
                </a>
            </li>
            <%-- Puedes añadir más enlaces aquí para otras funcionalidades específicas del socio --%>
        </ul>
    </div>

    <div class="enlace_cerrar_sesion">
        <a href="<%= request.getContextPath() %>/logout.jsp" class="btn btn-danger btn-lg">
            <i class="fas fa-sign-out-alt me-2"></i> Cerrar Sesión
        </a>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
