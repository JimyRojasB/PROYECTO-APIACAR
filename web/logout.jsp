<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Cerrando Sesión...</title>
</head>
<body>
    <%
        session.invalidate(); // Invalida la sesión actual
        String message = "Sesion cerrada exitosamente.";
        response.sendRedirect("login.jsp?msg=" + java.net.URLEncoder.encode(message, "UTF-8"));
    %>
</body>
</html>