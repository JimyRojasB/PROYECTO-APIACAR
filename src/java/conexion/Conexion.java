package conexion;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

public class Conexion {

    private static final String URL = "jdbc:mysql://localhost:3306/apiacar?useSSL=false&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASS = "";
    private static final String DRIVER = "com.mysql.jdbc.Driver"; // Confirmado por tu configuración de librería

    public static Connection getConnection() {
        Connection conn = null;
        try {
            Class.forName(DRIVER);
            conn = DriverManager.getConnection(URL, USER, PASS);
        } catch (ClassNotFoundException e) {
            Logger.getLogger(Conexion.class.getName()).log(Level.SEVERE, "Driver JDBC no encontrado: " + e.getMessage(), e);
            throw new RuntimeException("Error: Driver JDBC no encontrado. " + e.getMessage(), e);
        } catch (SQLException e) {
            Logger.getLogger(Conexion.class.getName()).log(Level.SEVERE, "Error de SQL al conectar: " + e.getMessage(), e);
            throw new RuntimeException("Error de base de datos al conectar: " + e.getMessage(), e);
        }
        return conn;
    }

    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                Logger.getLogger(Conexion.class.getName()).log(Level.SEVERE, "Error al cerrar la conexión: " + e.getMessage(), e);
            }
        }
    }

    public static void main(String[] args) {
        Connection testConn = null;
        try {
            testConn = getConnection();
            if (testConn != null) {
                System.out.println("Prueba de conexión exitosa!");
            } else {
                System.out.println("Prueba de conexión fallida.");
            }
        } finally {
            closeConnection(testConn);
        }
    }
}