package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import model.ConnectionDB;

public class DeleteUserServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException{
        HttpSession session = request.getSession(false);
        if(session == null || !"admin".equals(session.getAttribute("role"))){
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String cardid = request.getParameter("card_number");
        String username = request.getParameter("username");
        if(cardid != null && !cardid.isEmpty()){
            try{
                Connection conn = ConnectionDB.getConnection();
                conn.setAutoCommit(false); // dùng transaction

                // 1. Xóa tất cả bản ghi borrowed của user
                PreparedStatement psBorrowed = conn.prepareStatement("DELETE FROM borrowed WHERE reader_card_number=?");
                psBorrowed.setString(1, cardid);
                psBorrowed.executeUpdate();
                psBorrowed.close();

                // 2. Xóa user_info
                PreparedStatement psInfo = conn.prepareStatement("DELETE FROM user_info WHERE username=?");
                psInfo.setString(1, username);
                psInfo.executeUpdate();
                psInfo.close();

                // 3. Xóa users
                PreparedStatement psUser = conn.prepareStatement("DELETE FROM users WHERE username=?");
                psUser.setString(1, username);
                psUser.executeUpdate();
                psUser.close();

                conn.commit();
                conn.close();

                response.sendRedirect("admin/manageReaders.jsp?success=3");
            }catch(Exception e){
                e.printStackTrace();
                response.sendRedirect("admin/manageReaders.jsp?error=3");
            }
        } else {
            
            response.sendRedirect("admin/manageReaders.jsp?error=3");
        }
    }
}