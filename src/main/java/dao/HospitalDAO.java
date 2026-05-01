package dao;

import model.Appointment;
import model.Patient;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class HospitalDAO {
    private static final String URL = "jdbc:h2:mem:hospital;DB_CLOSE_DELAY=-1";

    static {
        try {
            Class.forName("org.h2.Driver");
            initDatabase();
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("H2 Driver not found", e);
        }
    }

    private static void initDatabase() {
        String createPatientsTable =
                "CREATE TABLE IF NOT EXISTS patients (" +
                        "id INT AUTO_INCREMENT PRIMARY KEY, " +
                        "name VARCHAR(100) NOT NULL, " +
                        "status VARCHAR(20) DEFAULT 'ADMITTED', " +
                        "final_diagnosis VARCHAR(500))";

        String createAppointmentsTable =
                "CREATE TABLE IF NOT EXISTS appointments (" +
                        "id INT AUTO_INCREMENT PRIMARY KEY, " +
                        "patient_id INT NOT NULL, " +
                        "type VARCHAR(50) NOT NULL, " +
                        "description VARCHAR(500) NOT NULL, " +
                        "status VARCHAR(20) DEFAULT 'PENDING')";

        try (Connection conn = DriverManager.getConnection(URL, "sa", "");
             Statement stmt = conn.createStatement()) {
            stmt.execute(createPatientsTable);
            stmt.execute(createAppointmentsTable);
        } catch (SQLException e) {
            throw new RuntimeException("Database initialization failed", e);
        }
    }

    private Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, "sa", "");
    }

    public List<Patient> getAllPatients() {
        List<Patient> list = new ArrayList<>();
        String sql = "SELECT id, name, status, final_diagnosis FROM patients ORDER BY id";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Patient(rs.getInt("id"), rs.getString("name"),
                        rs.getString("status"), rs.getString("final_diagnosis")));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public void addPatient(String name) {
        String sql = "INSERT INTO patients (name, status) VALUES (?, 'ADMITTED')";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    public List<Appointment> getAppointmentsByPatient(int patientId) {
        List<Appointment> list = new ArrayList<>();
        String sql = "SELECT id, patient_id, type, description, status FROM appointments WHERE patient_id = ? ORDER BY id";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Appointment(rs.getInt("id"), rs.getInt("patient_id"),
                            rs.getString("type"), rs.getString("description"), rs.getString("status")));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public void createAppointment(int patientId, String type, String description) {
        String sql = "INSERT INTO appointments (patient_id, type, description, status) VALUES (?, ?, ?, 'PENDING')";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, patientId);
            ps.setString(2, type);
            ps.setString(3, description);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    /**
     * Выполняет назначение.
     * Правило: Медсестра не может выполнять операции (SURGERY).
     */
    public boolean completeAppointment(int appointmentId, String role) {
        String selectSql = "SELECT type, status FROM appointments WHERE id = ?";
        String updateSql = "UPDATE appointments SET status = 'COMPLETED' WHERE id = ?";

        try (Connection conn = getConnection()) {
            // 1. Проверяем текущее состояние назначения
            String type;
            String status;
            try (PreparedStatement ps = conn.prepareStatement(selectSql)) {
                ps.setInt(1, appointmentId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) return false; // Не найдено
                    type = rs.getString("type");
                    status = rs.getString("status");
                }
            }

            // 2. Если уже выполнено
            if ("COMPLETED".equals(status)) return false;

            // 3. Проверка бизнес-правила
            if ("NURSE".equalsIgnoreCase(role) && "SURGERY".equalsIgnoreCase(type)) {
                return false; // Медсестра не выполняет операции
            }

            // 4. Обновляем статус
            try (PreparedStatement ps = conn.prepareStatement(updateSql)) {
                ps.setInt(1, appointmentId);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean dischargePatient(int patientId, String finalDiagnosis) {
        String sql = "UPDATE patients SET status = 'DISCHARGED', final_diagnosis = ? WHERE id = ? AND status = 'ADMITTED'";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, finalDiagnosis);
            ps.setInt(2, patientId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}