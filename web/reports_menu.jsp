<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Menú de Reportes - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            background-color: #f8f9fa; /* Fondo claro para que resalte el contenedor */
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .reports-container {
            background-color: rgba(255, 255, 255, 0.95);
            padding: 50px;
            border-radius: 15px;
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.1);
            width: 90%;
            max-width: 600px;
        }

        h1 {
            color: #1a73e8; /* Azul vibrante para el título */
            font-weight: 600;
            margin-bottom: 20px;
        }

        p {
            color: #5f6368;
            font-size: 1.1em;
            margin-bottom: 30px;
        }

        /* Estilos de los botones de reportes, siguiendo el patrón de Bootstrap */
        .btn-info { /* Para Reporte de Consumos Mensuales */
            background-color: #17a2b8; /* Azul cian de Bootstrap info */
            border-color: #17a2b8;
            color: white;
        }
        .btn-info:hover {
            background-color: #138496;
            border-color: #117a8b;
        }

        .btn-success { /* Para Reporte de Pagos por Socio */
            background-color: #28a745; /* Verde de Bootstrap success */
            border-color: #28a745;
            color: white;
        }
        .btn-success:hover {
            background-color: #218838;
            border-color: #1e7e34;
        }

        .btn-warning { /* Para Socios con Deuda Pendiente */
            background-color: #ffc107; /* Amarillo/Naranja de Bootstrap warning */
            border-color: #ffc107;
            color: #212529; /* Color de texto oscuro para contraste */
        }
        .btn-warning:hover {
            background-color: #e0a800;
            border-color: #d39e00;
        }

        .btn-secondary { /* Para Volver al Inicio */
            background-color: #6c757d; /* Gris de Bootstrap secondary */
            border-color: #6c757d;
            color: white;
        }
        .btn-secondary:hover {
            background-color: #5a6268;
            border-color: #545b62;
        }
    </style>
</head>
<body>

<div class="reports-container text-center">
    <h1>Menú de Reportes</h1>
    <p>Aquí puedes encontrar diversas opciones para generar reportes sobre la gestión de socios, consumos y pagos.</p>
    <div class="d-grid gap-3 col-8 mx-auto">
        <%-- Botón para Reporte de Consumos Mensuales, apuntando a report_consumos.jsp --%>
        <a href="<%= request.getContextPath() %>/report_consumos.jsp" class="btn btn-info btn-lg">
            <i class="fas fa-chart-bar"></i> Reporte de Consumos Mensuales
        </a>
        
        <%-- Botón para Reporte de Pagos por Socio, apuntando a report_pagos.jsp --%>
        <a href="<%= request.getContextPath() %>/report_pagos.jsp" class="btn btn-success btn-lg">
            <i class="fas fa-file-invoice-dollar"></i> Reporte de Pagos por Socio
        </a>
        
        <%-- Botón para Socios con Deuda Pendiente, apuntando a report_deuda.jsp --%>
        <a href="<%= request.getContextPath() %>/report_deuda.jsp" class="btn btn-warning btn-lg">
            <i class="fas fa-users"></i> Socios con Deuda Pendiente
        </a>
        
        <hr class="my-4">

        <a href="<%= request.getContextPath() %>/admin_dashboard.jsp" class="btn btn-secondary btn-lg">
            <i class="fas fa-home"></i> Volver al Inicio
        </a>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/js/all.min.js"></script>
</body>
</html>