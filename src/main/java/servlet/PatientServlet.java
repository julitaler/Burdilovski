package servlet;

import dao.HospitalDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.*;
import java.io.IOException;

public class PatientServlet extends HttpServlet {
    private final HospitalDAO dao = new HospitalDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setAttribute("patients", dao.getAllPatients());
        req.getRequestDispatcher("/patients.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String name = req.getParameter("name");
        if (name != null && !name.trim().isEmpty()) {
            dao.addPatient(name.trim());
        }
        resp.sendRedirect(req.getContextPath() + "/patients");
    }
}