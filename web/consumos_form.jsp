<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.Connection"%>
<%@page import="java.sql.CallableStatement"%>
<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.SQLException"%>
<%@page import="conexion.Conexion"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.time.YearMonth"%>
<%@page import="java.time.format.TextStyle"%>
<%@page import="java.util.Locale"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Gestión de Consumos</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f8f9fa;
            padding-top: 20px;
        }
        .container {
            max-width: 600px;
            background-color: #fff;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
        }
        h2 {
            text-align: center;
            margin-bottom: 30px;
            color: #007bff;
        }
        .form-label {
            font-weight: bold;
        }
        .btn-primary {
            background-color: #007bff;
            border-color: #007bff;
        }
        .btn-primary:hover {
            background-color: #0056b3;
            border-color: #0056b3;
        }
        .btn-secondary {
            background-color: #6c757d;
            border-color: #6c757d;
        }
        .btn-secondary:hover {
            background-color: #5a6268;
            border-color: #5a6268;
        }
        .btn-info-custom { /* Nuevo estilo para el botón "Volver al Inicio" */
            background-color: #17a2b8; /* Azul claro */
            border-color: #17a2b8;
            color: white;
        }
        .btn-info-custom:hover {
            background-color: #138496;
            border-color: #117a8b;
        }
        .alert {
            margin-top: 20px;
        }
    </style>
</head>
<body>

    <%
        Connection con = null;
        CallableStatement cs = null;
        ResultSet rs = null;
        String mensajeError = null;
        String mensajeExito = null;

        // Variables para los datos del consumo
        int idConsumo = 0;
        BigDecimal lecturaMesAnterior = null;
        BigDecimal lecturaMesActual = null;
        BigDecimal consumoTotal = BigDecimal.ZERO; // Inicializar para cálculo
        String mesConsumo = "";
        Integer anioConsumo = null;
        int idSocio = 0;
        String nombreSocio = ""; // Para mostrar el nombre del socio en modo vista

        // Determinar si la página está en modo de solo lectura
        boolean isViewMode = "view".equalsIgnoreCase(request.getParameter("mode"));
        
        // Clase interna simple para almacenar ID y Nombre del Socio
        class Socio {
            int id;
            String nombre;
            public Socio(int id, String nombre) {
                this.id = id;
                this.nombre = nombre;
            }
            public int getId() { return id; }
            public String getNombre() { return nombre; }
        }
        List<Socio> listaSocios = new ArrayList<Socio>();

        // Lista de meses para el dropdown
        List<String> meses = new ArrayList<String>(); 
        for (int i = 1; i <= 12; i++) {
            meses.add(YearMonth.of(2000, i).getMonth().getDisplayName(TextStyle.FULL, new Locale("es", "ES")));
        }

        // Lista de años (ejemplo: últimos 10 años y el actual)
        List<Integer> anios = new ArrayList<Integer>(); 
        int currentYear = YearMonth.now().getYear();
        for (int i = currentYear - 5; i <= currentYear + 1; i++) {
            anios.add(i);
        }

        // Obtener el rol del usuario desde la sesión para la navegación dinámica
        String rolUsuarioLogueado = (String) session.getAttribute("rol");
        String homePageUrl;

        if ("administrador".equalsIgnoreCase(rolUsuarioLogueado)) {
            homePageUrl = request.getContextPath() + "/admin_dashboard.jsp";
        } else {
            // Si no es administrador, asume que es un socio o un usuario general y lo envía a home.jsp
            // Si tienes un socio_dashboard.jsp, puedes cambiarlo aquí:
            // homePageUrl = request.getContextPath() + "/socio_dashboard.jsp";
            homePageUrl = request.getContextPath() + "/home.jsp"; 
        }

        try {
            con = Conexion.getConnection(); // Abrir la conexión una vez al inicio

            // Cargar lista de socios para el dropdown (si no está en modo vista o si es necesario para mostrar el nombre)
            if (!isViewMode || (isViewMode && request.getParameter("id") != null && !request.getParameter("id").isEmpty())) {
                CallableStatement csSocios = null;
                ResultSet rsSocios = null;
                try {
                    String sqlSocios = "{call sp_get_all_socios()}"; 
                    csSocios = con.prepareCall(sqlSocios);
                    rsSocios = csSocios.executeQuery();
                    while (rsSocios.next()) {
                        listaSocios.add(new Socio(rsSocios.getInt("id"), rsSocios.getString("nombre")));
                    }
                } catch (SQLException e) {
                    mensajeError = "Error de base de datos al cargar la lista de socios: " + e.getMessage();
                    System.err.println("Error SQLException al cargar socios: " + e.getMessage());
                    e.printStackTrace();
                } finally {
                    if (rsSocios != null) { try { rsSocios.close(); } catch (SQLException e) { System.err.println("Error al cerrar rsSocios: " + e.getMessage()); } }
                    if (csSocios != null) { try { csSocios.close(); } catch (SQLException e) { System.err.println("Error al cerrar csSocios: " + e.getMessage()); } }
                }
            }

            // --- INICIO DE LÓGICA DE PROCESAMIENTO DE FORMULARIO (POST) ---
            // Solo procesar POST si NO estamos en modo vista
            if ("POST".equalsIgnoreCase(request.getMethod()) && !isViewMode) {
                // Recuperar parámetros del formulario
                String idConsumoParam = request.getParameter("idConsumo"); 
                String lecturaAnteriorParam = request.getParameter("lecturaAnterior");
                String lecturaActualParam = request.getParameter("lecturaActual");
                String mesConsumoParam = request.getParameter("mesConsumo");
                String anioConsumoParam = request.getParameter("anioConsumo");
                String idSocioParam = request.getParameter("idSocio"); 

                // Validaciones básicas
                if (lecturaAnteriorParam == null || lecturaAnteriorParam.isEmpty() ||
                    lecturaActualParam == null || lecturaActualParam.isEmpty() ||
                    mesConsumoParam == null || mesConsumoParam.isEmpty() ||
                    anioConsumoParam == null || anioConsumoParam.isEmpty() ||
                    idSocioParam == null || idSocioParam.isEmpty()) {
                    mensajeError = "Todos los campos obligatorios deben ser llenados.";
                } else {
                    try {
                        lecturaMesAnterior = new BigDecimal(lecturaAnteriorParam);
                        lecturaMesActual = new BigDecimal(lecturaActualParam);
                        mesConsumo = mesConsumoParam;
                        anioConsumo = Integer.parseInt(anioConsumoParam);
                        idSocio = Integer.parseInt(idSocioParam);

                        // Calcular consumoTotal antes de llamar al SP
                        consumoTotal = lecturaMesActual.subtract(lecturaMesAnterior);

                        // Determinar si es una inserción o actualización
                        if (idConsumoParam != null && !idConsumoParam.isEmpty()) {
                            idConsumo = Integer.parseInt(idConsumoParam); 
                        } else {
                            idConsumo = 0; 
                        }

                        CallableStatement csSaveUpdate = null; 
                        
                        if (idConsumo > 0) {
                            // Es una actualización
                            String sqlUpdate = "{call sp_update_consumo(?, ?, ?, ?, ?, ?, ?)}"; 
                            csSaveUpdate = con.prepareCall(sqlUpdate);
                            csSaveUpdate.setInt(1, idConsumo);
                            csSaveUpdate.setInt(2, idSocio);
                            csSaveUpdate.setBigDecimal(3, lecturaMesAnterior);
                            csSaveUpdate.setBigDecimal(4, lecturaMesActual);
                            csSaveUpdate.setBigDecimal(5, consumoTotal); 
                            csSaveUpdate.setString(6, mesConsumo);      
                            csSaveUpdate.setInt(7, anioConsumo);        
                            mensajeExito = "Consumo modificado exitosamente.";
                        } else {
                            // Es una inserción
                            String sqlInsert = "{call sp_insert_consumo(?, ?, ?, ?, ?, ?)}"; 
                            csSaveUpdate = con.prepareCall(sqlInsert);
                            csSaveUpdate.setInt(1, idSocio);
                            csSaveUpdate.setBigDecimal(2, lecturaMesAnterior);
                            csSaveUpdate.setBigDecimal(3, lecturaMesActual);
                            csSaveUpdate.setBigDecimal(4, consumoTotal); 
                            csSaveUpdate.setString(5, mesConsumo);      
                            csSaveUpdate.setInt(6, anioConsumo);        
                            mensajeExito = "Consumo registrado exitosamente.";
                        }

                        csSaveUpdate.executeUpdate(); 
                        
                        if (csSaveUpdate != null) {
                            try { csSaveUpdate.close(); } catch (SQLException e) { System.err.println("Error al cerrar csSaveUpdate: " + e.getMessage()); }
                        }
                        
                        // Después de guardar, limpiar los campos del formulario si fue un nuevo registro
                        if (idConsumo == 0) { 
                            lecturaMesAnterior = null;
                            lecturaMesActual = null;
                            mesConsumo = "";
                            anioConsumo = null;
                            idSocio = 0;
                            consumoTotal = BigDecimal.ZERO; 
                        }

                    } catch (NumberFormatException e) {
                        mensajeError = "Error en el formato de los números (lecturas o ID de socio).";
                        System.err.println("Error NumberFormatException en consumos_form.jsp (POST): " + e.getMessage());
                        e.printStackTrace();
                    } catch (SQLException e) {
                        mensajeError = "Error de base de datos al guardar el consumo: " + e.getMessage();
                        System.err.println("Error SQLException en consumos_form.jsp (POST): " + e.getMessage());
                        e.printStackTrace();
                    }
                }
            }
            // --- FIN DE LÓGICA DE PROCESAMIENTO DE FORMULARIO (POST) ---

            // --- INICIO DE LÓGICA DE CARGA DE DATOS (GET o POST sin errores) ---
            String idConsumoParamURL = request.getParameter("id"); 
            if (mensajeExito == null && idConsumoParamURL != null && !idConsumoParamURL.isEmpty()) {
                try {
                    idConsumo = Integer.parseInt(idConsumoParamURL);
                    
                    String sqlLoad = "{call sp_get_consumo_by_id(?)}";
                    cs = con.prepareCall(sqlLoad); 
                    cs.setInt(1, idConsumo);

                    rs = cs.executeQuery();

                    if (rs.next()) {
                        lecturaMesAnterior = rs.getBigDecimal("lectura_mes_anterior");
                        lecturaMesActual = rs.getBigDecimal("lectura_mes_actual");
                        consumoTotal = rs.getBigDecimal("consumo_total"); 
                        mesConsumo = rs.getString("mes");
                        anioConsumo = rs.getInt("anio");
                        idSocio = rs.getInt("id_socio");
                        
                        // Buscar el nombre del socio si estamos en modo vista
                        if (isViewMode) {
                            for (Socio s : listaSocios) {
                                if (s.getId() == idSocio) {
                                    nombreSocio = s.getNombre();
                                    break;
                                }
                            }
                        }

                    } else {
                        mensajeError = "No se encontró el consumo con ID: " + idConsumo;
                        idConsumo = 0; 
                    }
                } catch (NumberFormatException e) {
                    mensajeError = "ID de consumo inválido en la URL: " + idConsumoParamURL;
                    System.err.println("Error NumberFormatException en consumos_form.jsp (GET parseo ID): " + e.getMessage());
                    e.printStackTrace();
                } catch (SQLException e) {
                    mensajeError = "Error de base de datos al cargar el consumo para edición: " + e.getMessage();
                    System.err.println("Error SQLException en consumos_form.jsp (GET DB): " + e.getMessage());
                    e.printStackTrace();
                }
            } else if (idConsumoParamURL == null && "GET".equalsIgnoreCase(request.getMethod())) {
                mensajeError = null; 
            }
            // --- FIN DE LÓGICA DE CARGA DE DATOS ---

        } catch (Exception e) {
            mensajeError = "Error general en la página de consumos: " + e.getMessage();
            System.err.println("Error general en consumos_form.jsp: " + e.getMessage());
            e.printStackTrace();
        } finally {
            // Asegurarse de cerrar el CallableStatement 'cs' principal y el ResultSet 'rs'
            if (rs != null) { try { rs.close(); } catch (SQLException e) { System.err.println("Error al cerrar ResultSet: " + e.getMessage()); e.printStackTrace(); } }
            if (cs != null) { try { cs.close(); } catch (SQLException e) { System.err.println("Error al cerrar CallableStatement 'cs': " + e.getMessage()); e.printStackTrace(); } }
            // La conexión se cierra al final, después de todas las operaciones
            if (con != null) {
                try {
                    Conexion.closeConnection(con);
                } catch (Exception e) {
                    System.err.println("Error al cerrar conexión en consumos_form.jsp: " + e.getMessage());
                    e.printStackTrace();
                }
            }
        }
    %>

    <div class="container">
        <h2>
            <% if (isViewMode) { %>
                Detalles del Consumo
            <% } else if (idConsumo > 0) { %>
                Modificar Consumo
            <% } else { %>
                Registrar Nuevo Consumo
            <% } %>
        </h2>

        <% if (mensajeError != null) { %>
            <div class="alert alert-danger" role="alert">
                <%= mensajeError %>
            </div>
        <% } else if (mensajeExito != null) { %>
            <div class="alert alert-success" role="alert">
                <%= mensajeExito %>
            </div>
        <% } %>

        <form action="consumos_form.jsp" method="post"> 
            <% if (idConsumo > 0) { %>
                <input type="hidden" name="idConsumo" value="<%= idConsumo %>">
            <% } %>
            <% if (isViewMode) { %>
                <input type="hidden" name="mode" value="view">
            <% } %>

            <div class="mb-3">
                <label for="lecturaAnterior" class="form-label">Lectura Mes Anterior (Kwh):</label>
                <input type="number" step="0.01" class="form-control" id="lecturaAnterior" name="lecturaAnterior" 
                       value="<%= lecturaMesAnterior != null ? lecturaMesAnterior : "" %>" required <%= isViewMode ? "readonly" : "" %>>
            </div>
            <div class="mb-3">
                <label for="lecturaActual" class="form-label">Lectura Mes Actual (Kwh):</label>
                <input type="number" step="0.01" class="form-control" id="lecturaActual" name="lecturaActual" 
                       value="<%= lecturaMesActual != null ? lecturaMesActual : "" %>" required <%= isViewMode ? "readonly" : "" %>>
            </div>
            <div class="mb-3">
                <label for="mesConsumo" class="form-label">Mes de Consumo:</label>
                <select class="form-select" id="mesConsumo" name="mesConsumo" required <%= isViewMode ? "disabled" : "" %>>
                    <option value="">Seleccione un mes</option>
                    <% for (String mes : meses) { %>
                        <option value="<%= mes %>" <%= mes.equalsIgnoreCase(mesConsumo) ? "selected" : "" %>><%= mes %></option>
                    <% } %>
                </select>
            </div>
            <div class="mb-3">
                <label for="anioConsumo" class="form-label">Año de Consumo:</label>
                <select class="form-select" id="anioConsumo" name="anioConsumo" required <%= isViewMode ? "disabled" : "" %>>
                    <option value="">Seleccione un año</option>
                    <% for (Integer anio : anios) { %>
                        <option value="<%= anio %>" <%= (anioConsumo != null && anio.equals(anioConsumo)) ? "selected" : "" %>><%= anio %></option>
                    <% } %>
                </select>
            </div>
            <div class="mb-3">
                <label for="idSocio" class="form-label">Socio:</label>
                <% if (isViewMode) { %>
                    <input type="text" class="form-control" value="<%= nombreSocio %> (ID: <%= idSocio %>)" readonly>
                    <input type="hidden" name="idSocio" value="<%= idSocio %>">
                <% } else { %>
                    <select class="form-select" id="idSocio" name="idSocio" required>
                        <option value="">Seleccione un socio</option>
                        <% 
                        for (Socio socio : listaSocios) { 
                        %>
                            <option value="<%= socio.getId() %>" <%= (idSocio == socio.getId()) ? "selected" : "" %>>
                                <%= socio.getNombre() %>
                            </option>
                        <% } %>
                    </select>
                <% } %>
            </div>

            <div class="d-grid gap-2">
                <% if (!isViewMode) { %>
                    <button type="submit" class="btn btn-primary">Guardar Consumo</button>
                <% } %>
                <a href="<%= request.getContextPath() %>/consumos_list.jsp" class="btn btn-secondary">Volver al Listado</a>
                <a href="<%= homePageUrl %>" class="btn btn-info-custom">Volver al Inicio</a> <%-- Botón dinámico --%>
            </div>
        </form>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
