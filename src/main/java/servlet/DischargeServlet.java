package servlet;

import dao.HospitalDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

public class DischargeServlet extends HttpServlet {
    private final HospitalDAO dao = new HospitalDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Загружаем всех пациентов для выбора в выпадающем списке
        req.setAttribute("patients", dao.getAllPatients());
        req.getRequestDispatcher("/discharge.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String pid = req.getParameter("patientId");
        String diagnosis = req.getParameter("finalDiagnosis");

        if (pid != null && diagnosis != null && !diagnosis.trim().isEmpty()) {
            try {
                int patientId = Integer.parseInt(pid);
                // Вызываем метод выписки (обновляет статус и ставит диагноз)
                dao.dischargePatient(patientId, diagnosis.trim());
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        }
        // После выписки возвращаем на общий список пациентов
        resp.sendRedirect(req.getContextPath() + "/patients");
    }
}