package dao;

import java.sql.*;
import java.util.*;
import model.ConnectionDB;
import model.User;

public class UserDAO {

    private Connection conn;

    public UserDAO() { 
        this.conn = ConnectionDB.getConnection(); 
    }

    // Lấy 1 user theo card_number
    public User getUserByCardNumber(String cardNumber) {
        User user = null;
        try {
            String sql = "SELECT u.username, u.role, ui.full_name, ui.phone, ui.email, ui.dob, ui.card_number, " +
                         "(SELECT COUNT(*) FROM borrowed b WHERE b.reader_card_number = ui.card_number AND b.return_date IS NULL) AS borrowed_count " +
                         "FROM users u " +
                         "LEFT JOIN user_info ui ON u.username=ui.username " +
                         "WHERE ui.card_number = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, cardNumber);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) {
                user = new User();
                user.setUsername(rs.getString("username"));
                user.setRole(rs.getString("role"));
                user.setFullName(rs.getString("full_name"));
                user.setPhone(rs.getString("phone"));
                user.setEmail(rs.getString("email"));
                user.setDob(rs.getDate("dob"));
                user.setCardNumber(rs.getString("card_number"));
                user.setBorrowedCount(rs.getInt("borrowed_count"));
            }
            rs.close(); ps.close();
        } catch(Exception e) { 
            e.printStackTrace(); 
        }
        return user;
    }

    // Lấy danh sách tất cả user (role='user')
    public List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        try {
            String sql = "SELECT u.username, u.role, ui.full_name, ui.dob, ui.phone, ui.email, ui.card_number, " +
                         "(SELECT COUNT(*) FROM borrowed b WHERE b.reader_card_number = ui.card_number AND b.return_date IS NULL) AS borrowed_count " +
                         "FROM users u " +
                         "LEFT JOIN user_info ui ON u.username=ui.username " +
                         "WHERE u.role='user'";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while(rs.next()) {
                User u = new User();
                u.setUsername(rs.getString("username"));
                u.setRole(rs.getString("role"));
                u.setFullName(rs.getString("full_name"));
                u.setDob(rs.getDate("dob"));
                u.setPhone(rs.getString("phone"));
                u.setEmail(rs.getString("email"));
                u.setCardNumber(rs.getString("card_number"));
                u.setBorrowedCount(rs.getInt("borrowed_count"));
                list.add(u);
            }
            rs.close(); ps.close();
        } catch(Exception e) { 
            e.printStackTrace(); 
        }
        return list;
    }

    // Lấy danh sách sách đang mượn của user theo card_number
    public List<String[]> getBorrowedBooks(String cardNumber){
        List<String[]> borrowed = new ArrayList<>();
        try (Connection conn = ConnectionDB.getConnection()){
            String sql = "SELECT b.book_code, bo.title, b.borrow_date, b.due_date " +
                         "FROM borrowed b " +
                         "JOIN books bo ON b.book_code = bo.code " +
                         "WHERE b.reader_card_number = ? AND b.return_date IS NULL " +
                         "ORDER BY b.borrow_date DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, cardNumber);
            ResultSet rs = ps.executeQuery();
            while(rs.next()){
                borrowed.add(new String[]{
                    rs.getString("book_code"),
                    rs.getString("title"),
                    rs.getString("borrow_date"),
                    rs.getString("due_date")
                });
            }
            rs.close(); ps.close();
        } catch(Exception e){ 
            e.printStackTrace(); 
        }
        return borrowed;
    }
}