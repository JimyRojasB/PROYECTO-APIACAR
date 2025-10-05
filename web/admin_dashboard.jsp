<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="javax.servlet.http.HttpSession"%>
<%@page import="java.net.URLEncoder"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Panel de Administrador - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            background-color: #e9ecef; /* Fondo gris claro */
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
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.15);
            width: 100%;
            max-width: 600px;
            text-align: center;
        }
        .encabezado_panel {
            margin-bottom: 30px;
            color: #dc3545; /* Rojo para administradores */
        }
        .enlace_cerrar_sesion {
            margin-top: 30px;
        }
        .icono_usuario {
            font-size: 3em;
            color: #dc3545;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>

<%
    // Verificar si el usuario está autenticado y es un administrador
    String nombreUsuario = (String) session.getAttribute("nombreUsuario");
    String rol = (String) session.getAttribute("rol");

    if (nombreUsuario == null || !"administrador".equalsIgnoreCase(rol)) {
        // Si no está autenticado o no es administrador, redirigir al login
        response.sendRedirect(request.getContextPath() + "/login.jsp?msg=" + URLEncoder.encode("Acceso no autorizado.", "UTF-8"));
        return;
    }
%>

<div class="contenedor_panel">
    <i class="fas fa-user-shield icono_usuario"></i>
    <div class="encabezado_panel">
        <h2>Bienvenido, <%= nombreUsuario %> (Administrador)</h2>
        <p class="text-muted">Panel de control para administradores.</p>
    </div>

    <div class="opciones_admin">
        <ul class="list-group">
            <li class="list-group-item">
                <a href="<%= request.getContextPath() %>/consumos_form.jsp" class="btn btn-outline-primary w-100">
                    <i class="fas fa-chart-line me-2"></i> Gestión de Consumos
                </a>
            </li>
            <li class="list-group-item mt-2">
                <a href="<%= request.getContextPath() %>/pagos_form.jsp" class="btn btn-outline-success w-100">
                    <i class="fas fa-money-bill-wave me-2"></i> Gestión de Pagos
                </a>
            </li>
            <li class="list-group-item mt-2">
                <a href="<%= request.getContextPath() %>/socios_list.jsp" class="btn btn-outline-info w-100">
                    <i class="fas fa-receipt me-2"></i> Gestión de Socios
                </a>
            </li>
            <li class="list-group-item mt-2">
                <a href="<%= request.getContextPath() %>/reports_menu.jsp" class="btn btn-outline-secondary w-100">
                    <i class="fas fa-users me-2"></i> Gestión de Reportes
                </a>
            </li>
            <%-- Puedes añadir más enlaces aquí para otras funcionalidades --%>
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
