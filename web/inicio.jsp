<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Bienvenido a APIACAR - Gestión de Socios</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        /* CSS personalizado mínimo para la estructura general si es necesario, pero los botones usarán Bootstrap */
        body {
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .inicio-container {
            background-color: rgba(255, 255, 255, 0.95);
            padding: 50px;
            border-radius: 15px;
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.1);
            width: 90%;
            max-width: 600px;
        }

        h1 {
            color: #1a73e8; /* Mantenemos este color para el título, ya que Bootstrap no tiene una clase específica para títulos */
            font-weight: 600;
        }

        p {
            color: #5f6368;
            font-size: 1.1em;
        }
    </style>
</head>
<body>

<div class="inicio-container text-center">
    <h1 class="mb-4">Bienvenido a APIACAR</h1>
    <p class="lead mb-4">Gestión de socios, consumos y pagos utilizando procedimientos almacenados.</p>
    <div class="d-grid gap-3 col-8 mx-auto">
        <%-- Botones utilizando clases de Bootstrap --%>
        <%-- btn-primary para Socios (azul) --%>
        <a href="<%= request.getContextPath() %>/socios_list.jsp" class="btn btn-primary btn-lg">Gestión de Socios</a>
        
        <%-- btn-success para Consumos (verde) --%>
        <%-- MODIFICACIÓN REALIZADA AQUÍ: Apunta a consumos_form.jsp para el registro --%>
        <a href="<%= request.getContextPath() %>/consumos_form.jsp" class="btn btn-success btn-lg">Gestión de Consumos</a>
        
        <%-- btn-warning para Pagos (amarillo/naranja) --%>
        <a href="<%= request.getContextPath() %>/pagos_form.jsp" class="btn btn-warning btn-lg">Gestión de Pagos</a>        
        
        <a href="<%= request.getContextPath() %>/reports_menu.jsp" class="btn btn-info btn-lg">Reportes</a>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>