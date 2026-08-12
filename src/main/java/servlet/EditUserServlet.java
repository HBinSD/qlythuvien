package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import model.ConnectionDB;

public class EditUserServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Lấy session
        HttpSession session = request.getSession(false);
        if(session == null){
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String role = (String) session.getAttribute("role");
        String sessionUsername = (String) session.getAttribute("username");

        // Lấy dữ liệu từ form
        request.setCharacterEncoding("UTF-8");
        String username = request.getParameter("username");
        String fullName = request.getParameter("full_name");
        String dobStr = request.getParameter("dob");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");

        // Kiểm tra quyền
        if(!"admin".equals(role) && !sessionUsername.equals(username)){
            // User không phải admin nhưng cố tình sửa user khác
            response.sendRedirect(request.getContextPath() + "/user/profile.jsp?error=1");
            return;
        }

        try {
            Connection conn = ConnectionDB.getConnection();
            // Cập nhật bảng user_info
            String sql = "UPDATE user_info SET full_name=?, dob=?, phone=?, email=? WHERE username=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, fullName);
            if(dobStr != null && !dobStr.isEmpty()){
                ps.setDate(2, java.sql.Date.valueOf(dobStr));
            } else {
                ps.setDate(2, null);
            }
            ps.setString(3, phone);
            ps.setString(4, email);
            ps.setString(5, username);

            int updated = ps.executeUpdate();
            ps.close(); conn.close();

            if(updated > 0){
                // Redirect về trang phù hợp
                if("admin".equals(role)){
                    response.sendRedirect("admin/manageReaders.jsp?success=2");
                } else {
                    response.sendRedirect("user/index.jsp?success=1");
                }
            } else {
                if("admin".equals(role)){
                    response.sendRedirect("admin/manageReaders.jsp?error=2");
                } else {
                    response.sendRedirect("user/index.jsp?error=1");
                }
            }
        } catch(Exception e){
            e.printStackTrace();
            if("admin".equals(role)){
                response.sendRedirect("admin/manageReaders.jsp?error=2");
            } else {
                response.sendRedirect("user/index.jsp?error=1");
            }
        }
    }
}