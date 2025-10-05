<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Bienvenido a APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            background-color: #f0f2f5;
            font-family: 'Inter', sans-serif; /* Usando Inter como se recomienda */
            display: flex;
            flex-direction: column;
            min-height: 100vh;
        }
        .navbar {
            background-color: #007bff; /* Azul primario para la barra de navegación */
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        .navbar-brand {
            font-weight: bold;
            color: white !important;
            border-radius: 5px; /* Bordes redondeados */
        }
        .navbar-nav .nav-link {
            color: white !important;
            padding: 8px 15px;
            border-radius: 5px; /* Bordes redondeados */
            transition: background-color 0.3s ease;
        }
        .navbar-nav .nav-link:hover {
            background-color: rgba(255, 255, 255, 0.2); /* Fondo más claro al pasar el ratón */
        }
        .contenedor_principal {
            flex-grow: 1; /* Permite que el contenido principal ocupe el espacio restante */
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }
        .tarjeta_bienvenida {
            background-color: #ffffff;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
            width: 100%;
            max-width: 800px; /* Ancho máximo para la tarjeta */
            text-align: center;
            margin-top: 30px;
            margin-bottom: 30px;
        }
        .titulo_bienvenida {
            color: #007bff;
            font-weight: bold;
            margin-bottom: 20px;
        }
        .subtitulo_bienvenida {
            color: #6c757d;
            margin-bottom: 30px;
        }
        .seccion_botones {
            display: flex;
            justify-content: center;
            gap: 20px; /* Espacio entre botones */
            flex-wrap: wrap; /* Permite que los botones se envuelvan en pantallas pequeñas */
        }
        .btn_accion {
            padding: 12px 25px;
            font-size: 1.1em;
            border-radius: 8px;
            transition: background-color 0.3s ease, transform 0.2s ease;
        }
        .btn_accion:hover {
            transform: translateY(-2px); /* Pequeño efecto al pasar el ratón */
        }
        .btn_login {
            background-color: #28a745; /* Verde para Iniciar Sesión */
            border-color: #28a745;
            color: white;
        }
        .btn_login:hover {
            background-color: #218838;
            border-color: #1e7e34;
        }
        .btn_registro { /* Nuevo estilo para el botón de registro */
            background-color: #007bff; /* Azul primario para Registrar Cuenta */
            border-color: #007bff;
            color: white;
        }
        .btn_registro:hover {
            background-color: #0056b3;
            border-color: #004085;
        }
        .btn_quienes_somos {
            background-color: #6c757d; /* Gris para Quiénes Somos */
            border-color: #6c757d;
            color: white;
        }
        .btn_quienes_somos:hover {
            background-color: #5a6268;
            border-color: #545b62;
        }
        .btn_contacto {
            background-color: #ffc107; /* Amarillo para Contacto */
            border-color: #ffc107;
            color: #212529; /* Texto oscuro */
        }
        .btn_contacto:hover {
            background-color: #e0a800;
            border-color: #d39e00;
        }
        .pie_pagina {
            background-color: #343a40; /* Fondo oscuro para el pie de página */
            color: white;
            text-align: center;
            padding: 20px;
            margin-top: auto; /* Empuja el pie de página hacia abajo */
        }
    </style>
</head>
<body>

    <nav class="navbar navbar-expand-lg navbar-dark">
        <div class="container">
            <a class="navbar-brand" href="<%= request.getContextPath() %>/inicio.jsp">APIACAR</a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav" aria-controls="navbarNav" aria-expanded="false" aria-label="Toggle navigation">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/login.jsp">
                            <i class="fas fa-sign-in-alt me-1"></i> Iniciar Sesión
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/registro_socio.jsp">
                            <i class="fas fa-user-plus me-1"></i> Registrar Cuenta
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/quienes_somos.jsp">
                            <i class="fas fa-info-circle me-1"></i> Quiénes Somos
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link" href="<%= request.getContextPath() %>/contacto.jsp">
                            <i class="fas fa-envelope me-1"></i> Contacto
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="contenedor_principal">
        <div class="tarjeta_bienvenida">
            <h1 class="titulo_bienvenida">¡Bienvenido a APIACAR!</h1>
            <p class="subtitulo_bienvenida">Tu plataforma de gestión de consumos y pagos.</p>
            
            <div class="seccion_botones">
                <a href="<%= request.getContextPath() %>/login.jsp" class="btn btn_accion btn_login">
                    <i class="fas fa-user-circle me-2"></i> Iniciar Sesión
                </a>
                <a href="<%= request.getContextPath() %>/registro_socio.jsp" class="btn btn_accion btn_registro">
                    <i class="fas fa-user-plus me-2"></i> Registrar Cuenta
                </a>
                <a href="<%= request.getContextPath() %>/quienes_somos.jsp" class="btn btn_accion btn_quienes_somos">
                    <i class="fas fa-users me-2"></i> Quiénes Somos
                </a>
                <a href="<%= request.getContextPath() %>/contacto.jsp" class="btn btn_accion btn_contacto">
                    <i class="fas fa-phone-alt me-2"></i> Contacto
                </a>
            </div>
        </div>
    </div>

    <footer class="pie_pagina">
        <p>&copy; 2025 APIACAR. Todos los derechos reservados.</p>
    </footer>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
