package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import model.ConnectionDB;

public class EditBookServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        // Kiểm tra session admin
        HttpSession session = request.getSession(false);
        if(session == null || !"admin".equals(session.getAttribute("role"))){
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // Lấy dữ liệu từ form
        request.setCharacterEncoding("UTF-8");
        String code = request.getParameter("code");
        String title = request.getParameter("title");
        String author = request.getParameter("author");
        String category = request.getParameter("category");
        String publisher = request.getParameter("publisher");
        String yearStr = request.getParameter("year");
        String quantityStr = request.getParameter("quantity");

        try{
            Connection conn = ConnectionDB.getConnection();

            String sql = "UPDATE books SET title=?, author=?, categories=?, year=?, publisher=?, quantity=? WHERE code=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, title);
            ps.setString(2, author);
            ps.setString(3, category);
            ps.setInt(4, Integer.parseInt(yearStr));
            ps.setString(5, publisher);
            ps.setInt(6, Integer.parseInt(quantityStr));
            ps.setString(7, code);

            int updated = ps.executeUpdate();
            ps.close(); conn.close();

            if(updated > 0){
                response.sendRedirect("../admin/quanlysach.jsp?success=1"); // cập nhật thành công
            } else {
                response.sendRedirect("../admin/quanlysach.jsp?error=1");   // cập nhật thất bại
            }

        } catch(Exception e){
            e.printStackTrace();
            response.sendRedirect("../admin/quanlysach.jsp?error=1");
        }
    }
}