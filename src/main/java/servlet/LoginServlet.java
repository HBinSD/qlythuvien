package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.Random;
import model.ConnectionDB;

public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try (Connection conn = ConnectionDB.getConnection()){
            // Kiểm tra username/password
            String sql = "SELECT u.role, ui.full_name, ui.card_number FROM users u " +
                         "JOIN user_info ui ON u.username = ui.username " +
                         "WHERE u.username=? AND u.password=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();

            if(rs.next()){
                String role = rs.getString("role");
                String fullName = rs.getString("full_name");
                String cardNumber = rs.getString("card_number");

                // Lưu session
                HttpSession session = request.getSession();
                session.setAttribute("username", username);
                session.setAttribute("full_name", fullName);
                session.setAttribute("role", role);
                session.setAttribute("card_number", cardNumber);

                if("admin".equals(role)){
                    response.sendRedirect(request.getContextPath() + "/admin/index.jsp");
                } else {
                    response.sendRedirect(request.getContextPath() + "/user/index.jsp");
                }

            } else {
                response.sendRedirect("login.jsp?error=1");
            }

            rs.close(); ps.close();
        } catch(Exception e){
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=1");
        }
    }

   
}