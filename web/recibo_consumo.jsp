<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.CallableStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="conexion.Conexion"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.util.Date"%>
<%@page import="java.net.URLEncoder"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Recibo de Luz - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            font-family: Arial, sans-serif; /* Fuente estándar para documentos */
            margin: 0;
            color: #000; /* Texto negro */
            background-color: #f8f9fa; /* Fondo suave para la página */
        }
        .recibo-container {
            width: 80mm; /* Ancho típico de un recibo de impresora térmica para visualización en pantalla */
            margin: 20px auto; /* Centrar y dar margen */
            border: 1px solid #ccc; /* Borde sutil */
            padding: 10px; /* Menos padding para simular el espacio de un recibo */
            box-shadow: 0 0 5px rgba(0, 0, 0, 0.1); /* Sombra ligera */
            background-color: #fff; /* Fondo blanco del recibo */
            font-size: 0.8em; /* Tamaño de fuente general más pequeño */
            line-height: 1.3; /* Espaciado entre líneas */
        }
        .recibo-header {
            text-align: center;
            margin-bottom: 10px;
            padding-bottom: 5px;
            border-bottom: 1px dashed #ccc; /* Línea punteada */
        }
        .recibo-header h2 {
            margin: 0;
            font-size: 1.2em; /* Título más pequeño */
            color: #333;
        }
        .recibo-header p {
            font-size: 0.7em;
            margin: 1px 0;
        }
        .recibo-info-top {
            display: flex;
            justify-content: space-between;
            font-size: 0.75em;
            margin-bottom: 5px;
        }
        .recibo-info-top div {
            flex: 1;
            text-align: left;
        }
        .recibo-info-top div:last-child {
            text-align: right;
        }
        .recibo-section-title {
            font-weight: bold;
            border-bottom: 1px solid #000;
            margin-top: 10px;
            margin-bottom: 5px;
            padding-bottom: 2px;
            font-size: 0.85em;
        }
        .recibo-details p {
            margin: 2px 0;
            display: flex;
            justify-content: space-between;
        }
        .recibo-details p strong {
            flex-basis: 60%; /* Ajustar el ancho de la etiqueta */
            text-align: left;
        }
        .recibo-details p span {
            flex-basis: 40%; /* Ajustar el ancho del valor */
            text-align: right;
        }
        .recibo-total-section {
            border-top: 1px dashed #ccc;
            padding-top: 5px;
            margin-top: 10px;
            font-size: 1em;
            font-weight: bold;
            text-align: right;
        }
        .recibo-total-section p {
            margin: 2px 0;
        }
        .recibo-dates {
            display: flex;
            justify-content: space-between;
            margin-top: 10px;
            border-top: 1px dashed #ccc;
            padding-top: 5px;
            font-size: 0.75em;
        }
        .recibo-dates div {
            flex: 1;
            text-align: center;
        }
        .recibo-footer-text {
            font-size: 0.65em;
            text-align: center;
            margin-top: 10px;
            border-top: 1px dashed #ccc;
            padding-top: 5px;
        }
        .recibo-signature {
            text-align: center;
            margin-top: 15px;
            font-size: 0.7em;
            font-weight: bold;
        }
        .btn-container {
            text-align: center;
            margin-top: 20px;
        }
        .btn-print, .btn-back, .btn-whatsapp { /* Añadido .btn-whatsapp */
            display: inline-block;
            width: auto;
            margin: 5px;
            padding: 8px 15px;
            font-size: 0.9em;
            border-radius: 5px; /* Bordes redondeados */
        }
        .btn-whatsapp { /* Estilo específico para el botón de WhatsApp */
            background-color: #25D366; /* Color de WhatsApp */
            border-color: #25D366;
            color: white;
        }
        .btn-whatsapp:hover {
            background-color: #1DA851;
            border-color: #1DA851;
        }
        /* Estilos para impresión en formato A4 */
        @media print {
            body {
                margin: 0;
                background-color: #fff;
                /* Establecer tamaño de página A4 */
                width: 210mm; /* Ancho estándar A4 */
                height: 297mm; /* Alto estándar A4 */
            }
            .recibo-container {
                width: 190mm; /* Ancho del recibo en A4, dejando márgenes */
                margin: 10mm auto; /* Márgenes superior/inferior y centrado */
                border: none; /* Sin borde en impresión */
                box-shadow: none; /* Sin sombra en impresión */
                padding: 0; /* Sin padding extra */
                font-size: 0.9em; /* Ajustar tamaño de fuente para A4 */
            }
            .recibo-header h2 {
                font-size: 1.8em; /* Título más grande en A4 */
            }
            .recibo-header p, .recibo-info-top, .recibo-dates {
                font-size: 0.85em; /* Ajustar tamaño de fuente */
            }
            .recibo-section-title {
                font-size: 1em; /* Ajustar tamaño de fuente */
            }
            .recibo-details p strong {
                flex-basis: 50%; /* Ajustar el ancho de la etiqueta para A4 */
            }
            .recibo-details p span {
                flex-basis: 50%; /* Ajustar el ancho del valor para A4 */
            }
            .recibo-total-section {
                font-size: 1.1em; /* Ajustar tamaño de fuente */
            }
            .recibo-footer-text {
                font-size: 0.75em; /* Ajustar tamaño de fuente */
            }
            .recibo-signature {
                font-size: 0.8em; /* Ajustar tamaño de fuente */
            }
            .btn-container {
                display: none; /* Ocultar botones al imprimir */
            }
        }
    </style>
</head>
<body>

    <%
        Connection con = null;
        CallableStatement cs = null;
        ResultSet rs = null;
        String mensajeError = null;
        
        // Formato de fecha DD-MM-AA para coincidir con la imagen (para emisión y vencimiento)
        SimpleDateFormat sdfFechaRecibo = new SimpleDateFormat("dd-MM-yy");

        // Variables para almacenar los datos del recibo de consumo
        int idConsumo = 0; // Este será el ID principal para el recibo
        BigDecimal lecturaMesAnterior = null;
        BigDecimal lecturaMesActual = null;
        BigDecimal consumoTotal = null;
        String mesConsumo = null;
        Integer anioConsumo = null;
        BigDecimal montoAPagar = null; // Ahora se cargará directamente del SP

        // Variables para mostrar los componentes
        BigDecimal cargoPorEnergia = BigDecimal.ZERO;
        BigDecimal recuperoEnergia = BigDecimal.ZERO;
        BigDecimal reposicionConexion = BigDecimal.ZERO;
        BigDecimal pagoAdministracion = new BigDecimal("20.00"); // Valor fijo para mostrar
        BigDecimal deudasAnteriores = BigDecimal.ZERO;
        BigDecimal otrosCargos = new BigDecimal("5.00"); // Valor fijo para mostrar
        String otrosCargosTexto = " (agua)"; // Texto adicional para 'Otros Cargos'

        // Datos del Socio
        int idSocio = 0;
        String nombreSocio = null;
        String direccionSocio = null;
        String telefonoSocio = null; // Variable para el teléfono del socio

        // Datos del Recibo (asociado al consumo, si existe un ID de recibo de luz)
        int idReciboLuz = 0; // Usaremos esto como el número de recibo de luz
        Date fechaEmisionRecibo = null;
        Date fechaVencimientoRecibo = null;

        try {   
            // Obtener el ID del consumo de la URL
            String idConsumoParam = request.getParameter("idConsumo");
            if (idConsumoParam != null && !idConsumoParam.isEmpty()) {
                // *** CORRECCIÓN CLAVE AQUÍ: Limpiar el idConsumoParam para asegurar que sea solo el número ***
                String cleanedIdConsumoParam = idConsumoParam.replaceAll("[^0-9]", ""); // Eliminar todo lo que no sea dígito
                if (!cleanedIdConsumoParam.isEmpty()) {
                    idConsumo = Integer.parseInt(cleanedIdConsumoParam);
                } else {
                    mensajeError = "ID de consumo inválido: El parámetro contiene caracteres no numéricos o está vacío después de limpiar.";
                }
            } else {
                mensajeError = "ID de consumo no especificado para imprimir el recibo de luz.";
            }

            // Capturar mensaje de error si viene de la redirección del JSP generador de PDF
            String errorParam = request.getParameter("error");
            if (errorParam != null && !errorParam.isEmpty()) {
                mensajeError = java.net.URLDecoder.decode(errorParam, "UTF-8"); // Usar URLDecoder para errores
            }

            if (mensajeError == null) { 
                con = Conexion.getConnection();
                String sql = "{call sp_get_consumo_details_for_bill(?)}"; 
                cs = con.prepareCall(sql);
                cs.setInt(1, idConsumo);

                rs = cs.executeQuery();

                if (rs.next()) {
                    // Cargar datos del ResultSet a las variables
                    idConsumo = rs.getInt("id_consumo");
                    lecturaMesAnterior = rs.getBigDecimal("lectura_mes_anterior");
                    lecturaMesActual = rs.getBigDecimal("lectura_mes_actual");
                    consumoTotal = rs.getBigDecimal("consumo_total");
                    mesConsumo = rs.getString("mes_consumo");
                    anioConsumo = rs.getObject("anio_consumo") != null ? rs.getInt("anio_consumo") : null;
                    
                    montoAPagar = rs.getBigDecimal("monto_a_pagar"); 

                    idReciboLuz = rs.getInt("id_recibo_luz"); // ID del recibo de luz
                    fechaEmisionRecibo = rs.getTimestamp("fecha_emision_recibo");
                    fechaVencimientoRecibo = rs.getDate("fecha_vencimiento_recibo");

                    idSocio = rs.getInt("id_socio");
                    nombreSocio = rs.getString("nombre_socio");
                    direccionSocio = rs.getString("direccion_socio");
                    telefonoSocio = rs.getString("telefono_socio"); // Obtener el teléfono

                    // Calcular cargoPorEnergia para visualización
                    if (consumoTotal != null) {
                        cargoPorEnergia = consumoTotal.multiply(new BigDecimal("0.95"));
                    } else {
                        cargoPorEnergia = BigDecimal.ZERO;
                    }

                } else {
                    mensajeError = "No se encontró el consumo con ID: " + idConsumo + " para generar el recibo de luz.";
                }
            }
        } catch (NumberFormatException e) {
            mensajeError = "ID de consumo inválido (formato): " + e.getMessage();
            System.err.println("Error NumberFormatException en recibo_consumo.jsp (parseo ID): " + e.getMessage());
            e.printStackTrace();
        } catch (SQLException e) { 
            mensajeError = "Error de base de datos al obtener el recibo de luz: " + e.getMessage();
            System.err.println("Error SQLException en recibo_consumo.jsp (DB): " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) { 
            mensajeError = "Error general al preparar el recibo de luz para imprimir: " + e.getMessage();
            System.err.println("Error general en recibo_consumo.jsp (DB): " + e.getMessage());
            e.printStackTrace();
        } finally {
            // Cerrar recursos de la base de datos
            if (rs != null) { try { rs.close(); } catch (SQLException e) { System.err.println("Error al cerrar ResultSet: " + e.getMessage()); e.printStackTrace(); } }
            if (cs != null) { try { cs.close(); } catch (SQLException e) { System.err.println("Error al cerrar CallableStatement: " + e.getMessage()); e.printStackTrace(); } }
            if (con != null) {
                try {
                    Conexion.closeConnection(con);
                } catch (Exception e) { 
                    System.err.println("Error al cerrar conexión en recibo_consumo.jsp: " + e.getMessage());
                    e.printStackTrace();
                }
            }
        }

        String pdfLink = "#"; // Valor por defecto
        if (idConsumo > 0) { // Solo construir el link si el idConsumo es válido
            String scheme = request.getScheme();
            String serverName = request.getServerName();
            int serverPort = request.getServerPort();
            String contextPath = request.getContextPath();
            
            pdfLink = scheme + "://" + serverName + ":" + serverPort + contextPath + "/generar_recibo_pdf.jsp?idConsumo=" + idConsumo;
        }
        
        String whatsappLink = "#";
        if (mensajeError == null && idConsumo > 0 && telefonoSocio != null && !telefonoSocio.isEmpty()) {
            // Mensaje de WhatsApp simplificado
            String mensajeWhatsApp = "¡Hola " + nombreSocio + "!\n\n"; // Usamos \n para saltos de línea para mejor legibilidad en el código
            mensajeWhatsApp += "Tu recibo de luz de " + (mesConsumo != null ? mesConsumo.substring(0, 1).toUpperCase() + mesConsumo.substring(1) : "N/A") + " " + (anioConsumo != null ? anioConsumo : "") + " ya está disponible.\n";
            mensajeWhatsApp += "Monto a Pagar: S/. " + (montoAPagar != null ? String.format("%.2f", montoAPagar) : "0.00") + "\n";
            mensajeWhatsApp += "Fecha de Vencimiento: " + (fechaVencimientoRecibo != null ? sdfFechaRecibo.format(fechaVencimientoRecibo) : "N/A") + "\n\n";
            mensajeWhatsApp += "Ver y descargar tu recibo aquí: " + pdfLink + "\n\n"; 
            mensajeWhatsApp += "¡Gracias por tu pago!";

            String telefonoLimpio = telefonoSocio.replaceAll("[^0-9]", "");
            String telefonoConCodigoPais = "51" + telefonoLimpio; // Asumiendo +51 para Perú

            whatsappLink = "https://wa.me/" + telefonoConCodigoPais + "?text=" + URLEncoder.encode(mensajeWhatsApp, "UTF-8");
            
            // Scriptlet para imprimir el enlace en la consola del navegador para depuración
            // Esto solo se ejecutará en el servidor, pero el resultado se verá en la consola del cliente.
            out.println("<script>");
            out.println("    console.log('WhatsApp Link Generado: " + whatsappLink.replace("'", "\\'") + "');"); // Escapar comillas simples
            out.println("</script>");
        }
    %>

    <% if (mensajeError == null && idConsumo > 0) { %>
        <div class="recibo-container">
            <div class="recibo-header">
                <p>Asociación de Posesionarios del Parque Industrial Artesanal Cantagallo - RIMAC</p>
                <p>R.U.C. 2050732886</p>
                <h2>RECIBO DE LUZ</h2>
                <div class="recibo-info-top">
                    <div>N° SUMINISTRO: 180450</div>
                    <div>N° RECIBO: <%= String.format("%06d", idReciboLuz) %></div> <%-- Formato 6 dígitos para el número de recibo --%>
                </div>
            </div>

            <div class="recibo-details">
                <p><strong>Nombres:</strong> <span><%= nombreSocio %></span></p>
                <p><strong>Dirección:</strong> <span><%= direccionSocio != null ? direccionSocio : "N/A" %></span></p>
                <p><strong>Mes de Consumo:</strong> <span><%= mesConsumo != null ? mesConsumo.substring(0, 1).toUpperCase() + mesConsumo.substring(1) : "N/A" %> <%= anioConsumo != null ? anioConsumo : "" %></span></p>
            </div>

            <div class="recibo-section-title">DETALLES DEL CONSUMO</div>
            <div class="recibo-details">
                <p><strong>Lectura Anterior:</strong> <span><%= lecturaMesAnterior != null ? String.format("%.2f", lecturaMesAnterior) : "0.00" %> Kwh</span></p>
                <p><strong>Lectura Actual:</strong> <span><%= lecturaMesActual != null ? String.format("%.2f", lecturaMesActual) : "0.00" %> Kwh</span></p>
                <p><strong>Consumo en Kwh:</strong> <span><%= consumoTotal != null ? String.format("%.2f", consumoTotal) : "0.00" %> Kwh</span></p>
                <%-- Display de los valores --%>
                <p><strong>Cargo por Energía:</strong> <span>S/. <%= String.format("%.2f", cargoPorEnergia) %></span></p>
                <p><strong>Recupero de Energía:</strong> <span>S/. <%= String.format("%.2f", recuperoEnergia) %></span></p>
                <p><strong>Reposic. y Mant. de Conexión:</strong> <span>S/. <%= String.format("%.2f", reposicionConexion) %></span></p>
                <p><strong>Pago de Administración:</strong> <span>S/. <%= String.format("%.2f", pagoAdministracion) %></span></p>
                <p><strong>Deudas Anteriores:</strong> <span>S/. <%= String.format("%.2f", deudasAnteriores) %></span></p>
                <p><strong>Otros Cargos:</strong> <span>S/. <%= String.format("%.2f", otrosCargos) %><%= otrosCargosTexto %></span></p>
            </div>

            <div class="recibo-total-section">
                <p>Total a Pagar: S/. <%= montoAPagar != null ? String.format("%.2f", montoAPagar) : "0.00" %></p>
            </div>

            <div class="recibo-dates">
                <div>
                    <p>Fecha de Emisión:</p>
                    <p><%= fechaEmisionRecibo != null ? sdfFechaRecibo.format(fechaEmisionRecibo) : "N/A" %></p>
                </div>
                <div>
                    <p>Fecha de Vencimiento:</p>
                    <p><%= fechaVencimientoRecibo != null ? sdfFechaRecibo.format(fechaVencimientoRecibo) : "N/A" %></p>
                </div>
            </div>

            <div class="recibo-footer-text">
                <p>Pasada la fecha de vencimiento del presente recibo se procederá al corte del servicio eléctrico.</p>
                <p>No se realizará la reconexión del servicio hasta que el usuario cancele en su totalidad la deuda acumulada hasta la fecha.</p>
            </div>
            <div class="recibo-signature">
                <p>ATENTAMENTE LA DIRECTIVA</p>
            </div>
        </div>

        <div class="btn-container">
            <%-- El botón de imprimir ahora llama al nuevo JSP para generar el PDF --%>
            <a href="<%= pdfLink %>" target="_blank" class="btn btn-primary btn-print">
                <i class="fas fa-file-pdf me-1"></i> Ver/Descargar PDF
            </a>
            <% if (telefonoSocio != null && !telefonoSocio.isEmpty()) { %>
                <a href="<%= whatsappLink %>" target="_blank" class="btn btn-whatsapp">
                    <i class="fab fa-whatsapp me-1"></i> Enviar por WhatsApp
                </a>
            <% } %>
            <a href="<%= request.getContextPath() %>/consumos_list.jsp" class="btn btn-secondary btn-back">
                <i class="fas fa-arrow-left me-1"></i> Volver al Listado de Consumos
            </a>
        </div>

    <% } else { %>
        <div class="alert alert-danger text-center">
            Error al cargar la información del recibo de luz.
            <% if (mensajeError != null) { %>
                <p><%= mensajeError %></p>
            <% } %>
        </div>
        <div class="btn-container">
            <a href="<%= request.getContextPath() %>/consumos_list.jsp" class="btn btn-secondary">
                <i class="fas fa-arrow-left me-1"></i> Volver al Listado de Consumos
            </a>
        </div>
    <% } %>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
