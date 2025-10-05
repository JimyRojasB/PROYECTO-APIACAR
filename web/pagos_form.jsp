<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.CallableStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.net.URLEncoder"%>
<%@page import="conexion.Conexion"%> <%-- Importar tu clase de conexión --%>

<%
    // *******************************************************************
    // LÓGICA DE PROCESAMIENTO JAVA: COLOCADA AL INICIO PARA MANEJAR REDIRECCIONES CORRECTAMENTE
    // *******************************************************************

    Connection con = null; // Renombrado a 'con' para coincidir con tu ejemplo
    CallableStatement cs = null; // Renombrado a 'cs'
    ResultSet rs = null; // Renombrado a 'rs'
    String mensajeError = null;
    String mensajeExito = null;

    // Recuperar mensajes de estado de la URL (después de una redirección)
    String urlMensaje = request.getParameter("mensaje");
    String urlTipoMensaje = request.getParameter("tipo");
    if (urlMensaje != null && !urlMensaje.isEmpty()) {
        if ("success".equals(urlTipoMensaje)) {
            mensajeExito = urlMensaje;
        } else {
            mensajeError = urlMensaje;
        }
    }

    try {
        // Obtención de la conexión a la base de datos usando tu clase Conexion
        // Asegúrate de que la clase 'conexion.Conexion' exista y tenga el método getConnection()
        con = Conexion.getConnection();

        // --- Lógica para REGISTRAR un Boleto (solo si es un POST request para 'registrar') ---
        if ("POST".equalsIgnoreCase(request.getMethod()) && "registrar".equals(request.getParameter("accion"))) {
            try {
                // Obtener los parámetros del formulario
                String numeroBoleto = request.getParameter("numeroBoleto");
                String ciudadOrigen = request.getParameter("ciudadOrigen");
                String ciudadDestino = request.getParameter("ciudadDestino");
                String fechaViajeStr = request.getParameter("fechaViaje");
                String horaPartida = request.getParameter("horaPartida");
                String horaLlegada = request.getParameter("horaLlegada");
                String numeroAsiento = request.getParameter("numeroAsiento");
                String precioViajeStr = request.getParameter("precioViaje");

                // Validaciones básicas y conversión de tipos
                Date fechaViaje = null;
                if (fechaViajeStr != null && !fechaViajeStr.isEmpty()) {
                    fechaViaje = new SimpleDateFormat("yyyy-MM-dd").parse(fechaViajeStr);
                } else {
                    throw new IllegalArgumentException("El campo 'Fecha de Viaje' no puede estar vacío.");
                }

                double precioViaje = Double.parseDouble(precioViajeStr);

                // Llamada al procedimiento almacenado para insertar un boleto
                String SP_INSERTAR_BOLETO = "{call SP_INSERTAR_BOLETO(?, ?, ?, ?, ?, ?, ?, ?)}";
                cs = con.prepareCall(SP_INSERTAR_BOLETO);
                cs.setString(1, numeroBoleto);
                cs.setString(2, ciudadOrigen);
                cs.setString(3, ciudadDestino);
                cs.setDate(4, new java.sql.Date(fechaViaje.getTime())); // Convertir java.util.Date a java.sql.Date
                cs.setString(5, horaPartida);
                cs.setString(6, horaLlegada);
                cs.setString(7, numeroAsiento);
                cs.setDouble(8, precioViaje);

                int filasAfectadas = cs.executeUpdate();
                if (filasAfectadas > 0) {
                    mensajeExito = "Boleto registrado exitosamente.";
                } else {
                    mensajeError = "No se pudo registrar el boleto.";
                }
            } catch (ParseException e) {
                mensajeError = "Error en el formato de fecha o hora: " + e.getMessage();
                System.err.println("Error ParseException en index.jsp (POST): " + e.getMessage());
                e.printStackTrace();
            } catch (NumberFormatException e) {
                mensajeError = "Error en el formato del precio: " + e.getMessage();
                System.err.println("Error NumberFormatException en index.jsp (POST): " + e.getMessage());
                e.printStackTrace();
            } catch (IllegalArgumentException e) {
                mensajeError = "Error de validación: " + e.getMessage();
                System.err.println("Error IllegalArgumentException en index.jsp (POST): " + e.getMessage());
                e.printStackTrace();
            } catch (SQLException e) {
                mensajeError = "Error de base de datos al registrar el boleto: " + e.getMessage();
                System.err.println("Error SQLException en index.jsp (POST): " + e.getMessage());
                e.printStackTrace();
            } finally {
                // Asegurarse de cerrar el CallableStatement después de la operación de inserción
                if (cs != null) { try { cs.close(); } catch (SQLException e) { System.err.println("Error al cerrar cs (POST): " + e.getMessage()); } }
            }
            // Después de registrar, redirigir a sí mismo para mostrar el mensaje y la lista actualizada
            String redirectMensaje = (mensajeExito != null) ? mensajeExito : mensajeError;
            String redirectTipo = (mensajeExito != null) ? "success" : "error";
            response.sendRedirect("index.jsp?mensaje=" + java.net.URLEncoder.encode(redirectMensaje, "UTF-8") + "&tipo=" + redirectTipo);
            return; // Detener la ejecución de este JSP después de la redirección
        }

        // --- Lógica para LISTAR Boletos (se ejecuta en GET y después de POST de registro) ---
        // Llamada al procedimiento almacenado para listar boletos
        String SP_LISTAR_BOLETOS = "{call SP_LISTAR_BOLETOS()}";
        cs = con.prepareCall(SP_LISTAR_BOLETOS);
        rs = cs.executeQuery();

%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Sistema de Gestión de Boletos</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <style>
            body {
                font-family: Arial, sans-serif;
                background-color: #f8f9fa;
                padding-top: 20px;
            }
            .container {
                max-width: 800px; /* Aumentado para la tabla */
                background-color: #fff;
                padding: 30px;
                border-radius: 8px;
                box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
                margin-bottom: 20px;
            }
            h1, h2 {
                text-align: center;
                margin-bottom: 30px;
                color: #1C5B7C;
            }
            .form-label {
                font-weight: bold;
            }
            .btn-primary {
                background-color: #28a745;
                border-color: #28a745;
            }
            .btn-primary:hover {
                background-color: #218838;
                border-color: #1e7e34;
            }
            .table-responsive {
                margin-top: 30px;
            }
        </style>
    </head>
    <body>

        <div class="container">
            <h1>Sistema de Gestión de Boletos de Viaje</h1>

            <%-- Mostrar el mensaje de éxito o error --%>
            <% if (mensajeExito != null) { %>
                <div class="alert alert-success" role="alert">
                    <%= mensajeExito %>
                </div>
            <% } else if (mensajeError != null) { %>
                <div class="alert alert-danger" role="alert">
                    <%= mensajeError %>
                </div>
            <% } %>

            <div class="form-container">
                <h2>Registrar Nuevo Boleto</h2>
                <!-- El formulario envía los datos a sí mismo (index.jsp) para su procesamiento -->
                <form action="index.jsp" method="post">
                    <input type="hidden" name="accion" value="registrar"/>
                    <div class="mb-3">
                        <label for="numeroBoleto" class="form-label">Número de Boleto:</label>
                        <input type="text" class="form-control" id="numeroBoleto" name="numeroBoleto" required/>
                    </div>
                    <div class="mb-3">
                        <label for="ciudadOrigen" class="form-label">Ciudad Origen:</label>
                        <input type="text" class="form-control" id="ciudadOrigen" name="ciudadOrigen" required/>
                    </div>
                    <div class="mb-3">
                        <label for="ciudadDestino" class="form-label">Ciudad Destino:</label>
                        <input type="text" class="form-control" id="ciudadDestino" name="ciudadDestino" required/>
                    </div>
                    <div class="mb-3">
                        <label for="fechaViaje" class="form-label">Fecha de Viaje:</label>
                        <input type="date" class="form-control" id="fechaViaje" name="fechaViaje" required/>
                    </div>
                    <div class="mb-3">
                        <label for="horaPartida" class="form-label">Hora de Partida:</label>
                        <input type="time" class="form-control" id="horaPartida" name="horaPartida" required/>
                    </div>
                    <div class="mb-3">
                        <label for="horaLlegada" class="form-label">Hora de Llegada:</label>
                        <input type="time" class="form-control" id="horaLlegada" name="horaLlegada" required/>
                    </div>
                    <div class="mb-3">
                        <label for="numeroAsiento" class="form-label">Número de Asiento:</label>
                        <input type="text" class="form-control" id="numeroAsiento" name="numeroAsiento" required/>
                    </div>
                    <div class="mb-3">
                        <label for="precioViaje" class="form-label">Precio del Viaje:</label>
                        <input type="number" step="0.01" class="form-control" id="precioViaje" name="precioViaje" required/>
                    </div>
                    <div class="d-grid gap-2">
                        <button type="submit" class="btn btn-primary">Registrar Boleto</button>
                    </div>
                </form>
            </div>

            <div class="table-responsive">
                <h2>Boletos de Viaje Disponibles</h2>
                <table class="table table-striped table-bordered">
                    <thead>
                        <tr>
                            <th>Número de Boleto</th>
                            <th>Origen</th>
                            <th>Destino</th>
                            <th>Fecha de Viaje</th>
                            <th>Hora Partida</th>
                            <th>Hora Llegada</th>
                            <th>Asiento</th>
                            <th>Precio</th>
                        </tr>
                    </thead>
                    <tbody>
                        <%
                            // Iterar sobre el ResultSet para mostrar los boletos en la tabla
                            while (rs.next()) {
                                hayBoletos = true; // Se encontró al menos un boleto
                        %>
                        <tr>
                            <td><%= rs.getString("numero_boleto") %></td>
                            <td><%= rs.getString("ciudad_origen") %></td>
                            <td><%= rs.getString("ciudad_destino") %></td>
                            <td><%= new SimpleDateFormat("dd/MM/yyyy").format(rs.getDate("fecha_viaje")) %></td>
                            <td><%= rs.getString("hora_partida") %></td>
                            <td><%= rs.getString("hora_llegada") %></td>
                            <td><%= rs.getString("numero_asiento") %></td>
                            <td><%= String.format("%.2f", rs.getDouble("precio_viaje")) %></td>
                        </tr>
                        <%
                            }
                        } catch (Exception e) {
                            // Manejo de errores durante la conexión o la ejecución del procedimiento
                            mensajeError = "Error al cargar los boletos: " + e.getMessage();
                            System.err.println("Error al cargar boletos en index.jsp: " + e.getMessage());
                            e.printStackTrace(); // Imprimir el stack trace para depuración
                        %>
                        <tr>
                            <td colspan="8" class="text-danger"><%= mensajeError %></td>
                        </tr>
                        <%
                        } finally {
                            // Cerrar recursos en el orden inverso de apertura para evitar fugas de memoria
                            if (rs != null) { try { rs.close(); } catch (SQLException e) { System.err.println("Error al cerrar ResultSet: " + e.getMessage()); e.printStackTrace(); } }
                            if (cs != null) { try { cs.close(); } catch (SQLException e) { System.err.println("Error al cerrar CallableStatement: " + e.getMessage()); e.printStackTrace(); } }
                            // Cerrar la conexión usando el método de tu clase Conexion
                            if (con != null) {
                                try {
                                    Conexion.closeConnection(con);
                                } catch (Exception e) {
                                    System.err.println("Error al cerrar conexión en index.jsp: " + e.getMessage());
                                    e.printStackTrace();
                                }
                            }
                        }

                        // Si no se encontraron boletos y no hubo un error previo, mostrar un mensaje
                        if (!hayBoletos && mensajeError == null) { // Solo mostrar si no hay boletos Y no hay un error al cargar
                        %>
                        <tr>
                            <td colspan="8" class="text-center">No hay boletos registrados.</td>
                        </tr>
                        <%
                        }
                        %>
                    </tbody>
                </table>
            </div>
        </div>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>
