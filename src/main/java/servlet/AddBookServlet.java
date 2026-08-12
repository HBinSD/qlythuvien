package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import model.ConnectionDB;

public class AddBookServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String title = request.getParameter("title");
        String author = request.getParameter("author");
        String category = request.getParameter("category");
        String publisher = request.getParameter("publisher");
        int year = Integer.parseInt(request.getParameter("year"));
        int quantity = Integer.parseInt(request.getParameter("quantity"));

        try {
            Connection conn = ConnectionDB.getConnection();

            // Tạo code sách tự động Sxxx
            String sqlMax = "SELECT MAX(code) AS maxCode FROM books";
            Statement st = conn.createStatement();
            ResultSet rs = st.executeQuery(sqlMax);
            String newCode = "S001";
            if(rs.next() && rs.getString("maxCode") != null){
                String maxCode = rs.getString("maxCode");
                int num = Integer.parseInt(maxCode.substring(1)) + 1;
                newCode = String.format("S%03d", num);
            }
            rs.close(); st.close();

            String sqlInsert = "INSERT INTO books(code, title, author, categories, year, publisher, quantity) VALUES(?,?,?,?,?,?,?)";
            PreparedStatement ps = conn.prepareStatement(sqlInsert);
            ps.setString(1, newCode);
            ps.setString(2, title);
            ps.setString(3, author);
            ps.setString(4, category);
            ps.setInt(5, year);
            ps.setString(6, publisher);
            ps.setInt(7, quantity);
            ps.executeUpdate();

            ps.close(); conn.close();
            response.sendRedirect("admin/manageBooks.jsp?success=1");
        } catch(Exception e){
            e.printStackTrace();
            response.sendRedirect("admin/addBook.jsp?error=1");
        }
    }
}