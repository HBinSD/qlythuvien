package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.Calendar;
import model.ConnectionDB;

public class BorrowServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if(session == null || session.getAttribute("username") == null){
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String username = session.getAttribute("username").toString();
        String cardNumber = session.getAttribute("card_number").toString();

        String bookCode = request.getParameter("book_code");
        String dueOption = request.getParameter("due_option"); // day/week/month

        try(Connection conn = ConnectionDB.getConnection()){
            conn.setAutoCommit(false);

            // Kiểm tra số lượng sách
            String sqlCheck = "SELECT quantity FROM books WHERE code=?";
            PreparedStatement psCheck = conn.prepareStatement(sqlCheck);
            psCheck.setString(1, bookCode);
            ResultSet rs = psCheck.executeQuery();

            if(rs.next() && rs.getInt("quantity") > 0){
                // Giảm số lượng sách
                String sqlUpdate = "UPDATE books SET quantity = quantity - 1 WHERE code=?";
                PreparedStatement psUpdate = conn.prepareStatement(sqlUpdate);
                psUpdate.setString(1, bookCode);
                psUpdate.executeUpdate();
                psUpdate.close();

                // Tính due_date
                Calendar cal = Calendar.getInstance();
                switch(dueOption){
                    case "day": cal.add(Calendar.DAY_OF_MONTH, 1); break;
                    case "week": cal.add(Calendar.DAY_OF_MONTH, 7); break;
                    case "month": cal.add(Calendar.MONTH, 1); break;
                    default: cal.add(Calendar.DAY_OF_MONTH, 1); break;
                }
                java.sql.Date dueDate = new java.sql.Date(cal.getTimeInMillis());

                // Thêm bản ghi borrowed với phụ phí 50k
                String sqlBorrow = "INSERT INTO borrowed(book_code, reader_card_number, borrow_date, due_date, penalty) " +
                                   "VALUES(?, ?, GETDATE(), ?, ?)";
                PreparedStatement psBorrow = conn.prepareStatement(sqlBorrow);
                psBorrow.setString(1, bookCode);
                psBorrow.setString(2, cardNumber);
                psBorrow.setDate(3, dueDate);
                psBorrow.setDouble(4, 50000);
                psBorrow.executeUpdate();
                psBorrow.close();

                conn.commit();
            } else {
                conn.rollback();
            }

            rs.close(); psCheck.close();
            response.sendRedirect(request.getContextPath() + "/user/borrow.jsp?success=1");

        } catch(Exception e){
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/user/borrow.jsp?error=1");
        }
    }
}