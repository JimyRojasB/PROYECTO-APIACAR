<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quiénes Somos - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            font-family: 'Inter', Arial, sans-serif; /* Usando Inter como se recomienda */
            background: linear-gradient(135deg, #81D4FA 0%, #A7FFEB 100%); /* Degradado de azul cielo a verde menta */
            display: flex;
            flex-direction: column;
            min-height: 100vh;
            align-items: center;
            padding: 20px;
            color: #333; /* Color de texto base */
        }
        .container-quienes-somos {
            max-width: 850px;
            background-color: #ffffff;
            padding: 50px;
            border-radius: 25px; /* Bordes aún más redondeados */
            box-shadow: 0 12px 35px rgba(0, 0, 0, 0.2); /* Sombra más suave y extendida */
            margin-top: 40px;
            margin-bottom: 40px;
            transition: all 0.5s cubic-bezier(0.25, 0.8, 0.25, 1); /* Transición más suave y elástica */
            border: 1px solid rgba(255, 255, 255, 0.5); /* Borde sutil y translúcido */
        }
        .container-quienes-somos:hover {
            transform: translateY(-10px) scale(1.015); /* Efecto de elevación y ligero zoom más pronunciado */
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.3);
        }
        h1 {
            color: #007BFF; /* Azul brillante para el título principal */
            font-weight: 900; /* Ultra audaz */
            text-align: center;
            margin-bottom: 50px; /* Más espacio */
            text-shadow: 3px 3px 6px rgba(0, 0, 0, 0.1); /* Sombra de texto más definida */
            font-size: 3.2em; /* Tamaño de fuente más grande */
            letter-spacing: 2px; /* Espaciado entre letras */
        }
        h3 {
            color: #FF5722; /* Naranja vibrante para los subtítulos */
            margin-top: 55px; /* Más espacio superior */
            margin-bottom: 30px; /* Más espacio inferior */
            border-bottom: 5px solid #FFC107; /* Línea más gruesa y amarilla vibrante */
            padding-bottom: 12px; /* Más padding */
            font-weight: 800;
            text-shadow: 1px 1px 3px rgba(0, 0, 0, 0.1);
            font-size: 2em;
            letter-spacing: 1px;
        }
        p {
            line-height: 2.0; /* Mayor espaciado entre líneas para mejor lectura */
            margin-bottom: 30px; /* Más margen inferior */
            color: #555; /* Color de texto ligeramente más suave */
            font-size: 1.2em; /* Ligeramente más grande */
            text-align: justify;
        }
        ul {
            list-style-type: none;
            padding-left: 0;
            margin-top: 35px; /* Espacio superior para la lista de valores */
        }
        ul li {
            background-color: #E8F5E9; /* Verde muy claro para el fondo */
            margin-bottom: 15px; /* Más espacio entre ítems */
            padding: 18px 30px; /* Más padding */
            border-radius: 12px; /* Bordes más redondeados */
            border-left: 7px solid #4CAF50; /* Barra verde vibrante */
            display: flex;
            align-items: center;
            font-weight: 700;
            color: #1B5E20; /* Texto verde oscuro para contraste */
            transition: all 0.4s ease; /* Transición para hover */
            box-shadow: 0 3px 10px rgba(0, 0, 0, 0.1); /* Sombra sutil */
        }
        ul li:hover {
            background-color: #DCEDC8; /* Tono de verde más claro al pasar el ratón */
            transform: scale(1.03); /* Ligerísimo zoom */
            box-shadow: 0 8px 20px rgba(0, 0, 0, 0.2); /* Sombra más pronunciada al pasar el ratón */
            border-left-color: #FF5722; /* Cambio de color de la barra a naranja al pasar el ratón */
        }
        ul li i {
            margin-right: 20px; /* Más espacio para el icono */
            color: #FF5722; /* Iconos en naranja vibrante */
            font-size: 1.6em; /* Iconos más grandes */
            transition: color 0.3s ease;
        }
        ul li:hover i {
            color: #1B5E20; /* Cambio de color del icono a verde oscuro al pasar el ratón */
        }
        .btn-volver-inicio {
            background-color: #03A9F4; /* Azul claro vibrante para el botón */
            border-color: #03A9F4;
            color: white; /* Texto blanco para contraste */
            padding: 18px 35px; /* Más padding */
            border-radius: 12px; /* Bordes más redondeados */
            font-size: 1.3em;
            margin-top: 60px; /* Más espacio superior */
            display: block;
            width: fit-content;
            margin-left: auto;
            margin-right: auto;
            transition: background-color 0.3s ease, transform 0.3s ease, box-shadow 0.3s ease, color 0.3s ease;
            font-weight: 700;
            text-shadow: 1px 1px 2px rgba(0, 0, 0, 0.1);
        }
        .btn-volver-inicio:hover {
            background-color: #FFC107; /* Amarillo vibrante al pasar el ratón */
            border-color: #FFC107;
            color: #333; /* Texto oscuro al pasar el ratón */
            transform: translateY(-7px) scale(1.05); /* Efecto de elevación y zoom más notorio */
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.35);
        }
    </style>
</head>
<body>

    <div class="container-quienes-somos">
        <h1>Quiénes Somos</h1>

        <h3><i class="fas fa-bullseye"></i> Misión</h3>
        <p>Nuestra misión en APIACAR es impulsar el crecimiento y la prosperidad de cada uno de nuestros asociados. Ofrecemos un conjunto integral de herramientas y un apoyo incondicional para que cada negocio no solo mejore, sino que florezca. Nos dedicamos a crear un ecosistema comercial vibrante y favorable, donde la colaboración y el esfuerzo conjunto permitan a cada socio alcanzar y superar sus metas individuales, contribuyendo al éxito colectivo de nuestra comunidad.</p>

        <h3><i class="fas fa-eye"></i> Visión</h3>
        <p>Aspiramos a ser la asociación de comerciantes líder y más influyente de la localidad. Queremos ser reconocidos por nuestra capacidad constante de innovación, nuestra eficiencia operativa y, sobre todo, por el éxito palpable y colectivo de todos nuestros miembros. Nos visualizamos como el referente indiscutible en modernización y gestión colaborativa, marcando el camino para el desarrollo económico y social de nuestra región.</p>

        <h3><i class="fas fa-handshake"></i> Valores</h3>
        <ul>
            <li><i class="fas fa-check-circle"></i> Atención</li>
            <li><i class="fas fa-check-circle"></i> Puntualidad</li>
            <li><i class="fas fa-check-circle"></i> Confianza</li>
            <li><i class="fas fa-check-circle"></i> Responsabilidad</li>
        </ul>

        <a href="<%= request.getContextPath() %>/home.jsp" class="btn btn-volver-inicio">
            <i class="fas fa-home me-2"></i> Volver a Inicio
        </a>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
