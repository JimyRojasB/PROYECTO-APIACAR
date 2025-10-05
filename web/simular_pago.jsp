<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Simulación de Pago - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #e0f7fa; /* Un color de fondo más suave para el pago */
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            text-align: center;
        }
        .payment-container {
            max-width: 600px;
            width: 100%;
            background-color: #fff;
            padding: 40px;
            border-radius: 15px;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
        }
        h1 {
            color: #28a745; /* Verde para éxito */
            font-weight: bold;
            margin-bottom: 25px;
        }
        .icon-large {
            font-size: 5em;
            color: #28a745;
            margin-bottom: 20px;
        }
        p {
            font-size: 1.1em;
            color: #555;
            line-height: 1.6;
        }
        .btn-volver {
            margin-top: 30px;
            background-color: #007bff;
            border-color: #007bff;
            color: white;
            padding: 10px 20px;
            border-radius: 5px;
            font-size: 1.1em;
        }
        .btn-volver:hover {
            background-color: #0056b3;
            border-color: #0056b3;
        }
    </style>
</head>
<body>

    <div class="payment-container">
        <i class="fas fa-check-circle icon-large"></i>
        <h1>¡Pagado Exitosamente!</h1>
        <p>Tu operación de pago ha sido procesada de manera simulada.</p>
        <p>En una implementación real, aquí se procesaría el pago a través de una pasarela segura.</p>
        <a href="<%= request.getContextPath() %>/socio_dashboard.jsp" class="btn btn-volver">
            <i class="fas fa-arrow-left me-2"></i> Volver al Dashboard
        </a>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
