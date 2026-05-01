package servlet;

import dao.HospitalDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

public class AppointmentServlet extends HttpServlet {
    private final HospitalDAO dao = new HospitalDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pid = req.getParameter("patientId");
        if (pid != null) {
            // Загружаем назначения конкретного пациента
            req.setAttribute("appointments", dao.getAppointmentsByPatient(Integer.parseInt(pid)));
            req.setAttribute("patientId", pid);
        }
        // Перенаправляем на JSP для отображения
        req.getRequestDispatcher("/create-appointment.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        String pid = req.getParameter("patientId");

        if (action != null) {
            if ("CREATE".equals(action) && pid != null) {
                // Создание нового назначения
                String type = req.getParameter("type");
                String description = req.getParameter("description");
                dao.createAppointment(Integer.parseInt(pid), type, description);
            } else if ("COMPLETE".equals(action)) {
                // Выполнение назначения (с проверкой прав в DAO)
                int appointmentId = Integer.parseInt(req.getParameter("appointmentId"));
                String role = req.getParameter("role"); // DOCTOR или NURSE
                dao.completeAppointment(appointmentId, role);
            }
        }

        // Возвращаемся на страницу назначений того же пациента
        resp.sendRedirect(req.getContextPath() + "/appointment?patientId=" + pid);
    }
}