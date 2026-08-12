package servlet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.*;
import model.ConnectionDB;

@WebServlet("/ReturnServlet")
public class ReturnServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("card_number") == null) {
            response.sendRedirect("../login.jsp");
            return;
        }

        String cardNumber = session.getAttribute("card_number").toString();
        String borrowIdStr = request.getParameter("borrow_id");   // ← Quan trọng: dùng borrow_id thay vì book_code

        if (borrowIdStr == null || borrowIdStr.trim().isEmpty()) {
            response.sendRedirect("../user/return.jsp?error=missing_id");
            return;
        }

        try (Connection conn = ConnectionDB.getConnection()) {
            conn.setAutoCommit(false);

            int borrowId = Integer.parseInt(borrowIdStr);

            // Lấy thông tin để xử lý
            String sqlSelect = "SELECT due_date, penalty, book_code FROM borrowed WHERE id = ? AND reader_card_number = ? AND return_date IS NULL";
            try (PreparedStatement psSelect = conn.prepareStatement(sqlSelect)) {
                psSelect.setInt(1, borrowId);
                psSelect.setString(2, cardNumber);
                
                try (ResultSet rs = psSelect.executeQuery()) {
                    // Trong doPost(...) - thay thế phần xử lý cập nhật
                    if (rs.next()) {
                        String bookCode = rs.getString("book_code");
                        java.sql.Date dueDate = rs.getDate("due_date");
                        // double oldPenalty = rs.getDouble("penalty"); // không cần nữa

                        // === TÍNH PHẠT MỚI ===
                        java.sql.Date returnDate = new java.sql.Date(System.currentTimeMillis()); // ngày trả hiện tại
                        long diff = returnDate.getTime() - dueDate.getTime();
                        long daysLate = diff / (1000 * 60 * 60 * 24);   // số ngày quá hạn

                        double penalty = 0;
                        if (daysLate > 0) {
                            penalty = daysLate * 20000;   // 20.000 VNĐ/ngày
                        }

                        // 1. Cập nhật ngày trả + tiền phạt
                        String sqlUpdate = "UPDATE borrowed SET return_date = ?, penalty = ? WHERE id = ?";
                        try (PreparedStatement psUpdate = conn.prepareStatement(sqlUpdate)) {
                            psUpdate.setDate(1, returnDate);
                            psUpdate.setDouble(2, penalty);
                            psUpdate.setInt(3, borrowId);
                            psUpdate.executeUpdate();
                        }

                        // 2. Tăng số lượng sách trong kho
                        String sqlBook = "UPDATE books SET quantity = quantity + 1 WHERE code = ?";
                        try (PreparedStatement psBook = conn.prepareStatement(sqlBook)) {
                            psBook.setString(1, bookCode);
                            psBook.executeUpdate();
                        }

                        conn.commit();
                        response.sendRedirect("user/return.jsp?success=1&penalty=" + penalty);
                        return;
                    }
                }
            }

            // Trường hợp không tìm thấy bản ghi hợp lệ
            conn.rollback();
            response.sendRedirect("user/return.jsp?error=not_found");

        } catch (NumberFormatException e) {
            response.sendRedirect("user/return.jsp?error=invalid_id");
        } catch (Exception e) {
            e.printStackTrace();
            try {
                // Nếu có transaction thì rollback
                // (cần lấy Connection ra ngoài try-with-resources nếu muốn rollback chi tiết)
            } catch (Exception ignored) {}
            response.sendRedirect("../user/return.jsp?error=system_error");
        }
    }

    // Chặn truy cập bằng GET
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("return.jsp");
    }
}