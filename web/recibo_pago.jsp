<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.CallableStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="conexion.Conexion"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recibo de Pago - APIACAR</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            color: #000;
            background-color: #f8f9fa; /* Color de fondo general */
        }
        .recibo-container {
            width: 80mm; /* Ancho típico para recibos de impresora térmica */
            margin: 20px auto; /* Centrar el recibo con margen arriba/abajo */
            border: 1px solid #ccc;
            padding: 10px;
            box-shadow: 0 0 5px rgba(0, 0, 0, 0.1);
            background-color: #fff;
            font-size: 0.8em; /* Tamaño de fuente más pequeño para recibo */
            line-height: 1.3;
            position: relative; /* Para el sello */
            overflow: hidden; /* Para asegurar que el sello no se desborde */
        }
        .recibo-header {
            text-align: center;
            margin-bottom: 10px;
            padding-bottom: 5px;
            border-bottom: 1px dashed #ccc; /* Línea punteada como en recibos */
        }
        .recibo-header h2 {
            margin: 0;
            font-size: 1.2em;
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
            text-align: left; /* Alineación a la izquierda */
        }
        .recibo-details p {
            margin: 2px 0;
            display: flex;
            justify-content: space-between;
        }
        .recibo-details p strong {
            flex-basis: 60%; /* Ajuste para el nombre de la etiqueta */
            text-align: left;
        }
        .recibo-details p span {
            flex-basis: 40%; /* Ajuste para el valor */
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
        .btn-print, .btn-back {
            display: inline-block;
            width: auto;
            margin: 5px;
            padding: 8px 15px;
            font-size: 0.9em;
        }
        /* Estilo para el sello de CANCELADO */
        .sello-cancelado {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) rotate(-25deg);
            font-size: 4em;
            font-weight: bold;
            color: rgba(220, 53, 69, 0.5);
            border: 5px solid rgba(220, 53, 69, 0.5);
            padding: 10px 20px;
            border-radius: 10px;
            pointer-events: none;
            z-index: 10;
            white-space: nowrap;
        }

        /* MEDIA QUERIES para impresión */
        @media print {
            body {
                margin: 0;
                background-color: #fff;
                width: auto; /* Ancho automático para la impresión */
                height: auto;
            }
            .recibo-container {
                width: 78mm; /* Ajusta a un tamaño de recibo típico, o 100% si es una hoja completa */
                margin: 0; /* Sin márgenes en impresión para aprovechar el espacio */
                border: none; /* Sin borde en impresión */
                box-shadow: none; /* Sin sombra en impresión */
                padding: 0; /* Sin padding en impresión */
                font-size: 0.8em; /* Ajusta la fuente para impresión si es necesario */
            }
            .recibo-header h2 {
                font-size: 1.5em; /* Ajusta el tamaño del título en impresión */
            }
            .recibo-header p, .recibo-info-top, .recibo-dates, .recibo-footer-text, .recibo-signature {
                font-size: 0.7em; /* Fuentes más pequeñas para la impresión */
            }
            .recibo-section-title {
                font-size: 0.9em;
            }
            .recibo-details p strong, .recibo-details p span {
                flex-basis: auto; /* Permitir que el contenido ajuste su tamaño */
                text-align: left; /* Mantener la alineación */
            }
            .recibo-total-section {
                font-size: 1em; /* Total a pagar más grande en impresión */
            }
            .sello-cancelado {
                color: rgba(220, 53, 69, 0.7); /* Más opaco en impresión */
                border-color: rgba(220, 53, 69, 0.7);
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

        SimpleDateFormat sdfFechaRecibo = new SimpleDateFormat("dd-MM-yyyy"); // Formato para la fecha del recibo

        int idPago = 0;
        BigDecimal monto = BigDecimal.ZERO;
        String fechaPago = "N/A";
        String metodoPago = "N/A";
        String nombreSocio = "N/A";
        int idSocio = 0;
        String estadoPago = "N/A"; // Variable para el estado del pago

        // Fecha de emisión del recibo (fecha actual del sistema)
        String fechaEmisionRecibo = sdfFechaRecibo.format(new Date());

        String idPagoParam = request.getParameter("idPago");
        if (idPagoParam != null && !idPagoParam.isEmpty()) {
            try {
                idPago = Integer.parseInt(idPagoParam);
                con = Conexion.getConnection();
                String sql = "{call sp_get_pago_by_id_with_socio_name(?)}";
                cs = con.prepareCall(sql);
                cs.setInt(1, idPago);
                rs = cs.executeQuery();

                if (rs.next()) {
                    monto = rs.getBigDecimal("monto");
                    fechaPago = new SimpleDateFormat("dd/MM/yyyy").format(rs.getDate("fecha_pago"));
                    metodoPago = rs.getString("metodo_pago");
                    nombreSocio = rs.getString("nombre_socio");
                    idSocio = rs.getInt("id_socio");
                    estadoPago = rs.getString("estado_pago");
                } else {
                    mensajeError = "No se encontró el recibo de pago con ID: " + idPago;
                }
            } catch (NumberFormatException e) {
                mensajeError = "ID de pago inválido.";
                System.err.println("Error NumberFormatException en recibo_pago.jsp: " + e.getMessage());
                e.printStackTrace();
            } catch (SQLException e) {
                mensajeError = "Error de base de datos al cargar el recibo: " + e.getMessage();
                System.err.println("Error SQLException en recibo_pago.jsp: " + e.getMessage());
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
        } else {
            mensajeError = "No se proporcionó un ID de pago.";
        }
    %>

    <% if (mensajeError == null && idPago > 0) { %>
        <div class="recibo-container">
            <div class="recibo-header">
                <p>Asociación de Posesionarios del Parque Industrial Artesanal Cantagallo - RIMAC</p>
                <p>R.U.C. 2050732886</p>
                <h2>RECIBO DE PAGO</h2>
                <div class="recibo-info-top">
                    <div>N° OPERACIÓN: <%= String.format("%06d", idPago) %></div>
                    <div>FECHA: <%= fechaEmisionRecibo %></div>
                </div>
            </div>

            <div class="recibo-details">
                <p><strong>Nombres:</strong> <span><%= nombreSocio %></span></p>
                <p><strong>ID Socio:</strong> <span><%= idSocio %></span></p>
            </div>

            <div class="recibo-section-title">DETALLES DEL PAGO</div>
            <div class="recibo-details">
                <p><strong>Fecha de Pago:</strong> <span><%= fechaPago %></span></p>
                <p><strong>Método de Pago:</strong> <span><%= metodoPago %></span></p>
            </div>

            <div class="recibo-total-section">
                <p>Monto Pagado: S/. <%= String.format("%.2f", monto) %></p>
            </div>

            <%-- El campo fecha de vencimiento no aplica para un recibo de pago ya realizado,
                 pero si deseas puedes añadir un campo adicional si tu lógica lo requiere.
                 Por ahora, lo eliminamos o lo dejamos como 'N/A' si es necesario.
            --%>
            <div class="recibo-dates">
                <div>
                    <p>Fecha de Registro:</p>
                    <p><%= fechaEmisionRecibo %></p>
                </div>
                <div>
                    <p>Estado:</p>
                    <p><%= estadoPago != null ? estadoPago : "N/A" %></p>
                </div>
            </div>

            <div class="recibo-footer-text">
                <p>¡Gracias por su pago y preferencia!</p>
                <p>Este recibo es solo una constancia de su pago.</p>
            </div>
            <div class="recibo-signature">
                <p>ATENTAMENTE LA DIRECTIVA</p>
            </div>
            
            <%-- Sello de CANCELADO --%>
            <% if ("Cancelado".equalsIgnoreCase(estadoPago)) { %>
                <div class="sello-cancelado">CANCELADO</div>
            <% } %>
        </div>

        <div class="btn-container">
            <button class="btn btn-primary btn-print" onclick="window.print()">
                <i class="fas fa-print me-2"></i> Imprimir Recibo
            </button>
            <a href="javascript:history.back()" class="btn btn-secondary btn-back">
                <i class="fas fa-arrow-left me-2"></i> Volver
            </a>
        </div>

    <% } else { %>
        <div class="recibo-container">
            <div class="alert alert-danger text-center">
                Error al cargar la información del recibo de pago.
                <% if (mensajeError != null) { %>
                    <p><%= mensajeError %></p>
                <% } %>
            </div>
            <div class="btn-container">
                <a href="javascript:history.back()" class="btn btn-secondary">
                    <i class="fas fa-arrow-left me-2"></i> Volver
                </a>
            </div>
        </div>
    <% } %>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
