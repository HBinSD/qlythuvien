package dao;

import java.sql.*;
import java.util.*;
import model.ConnectionDB;

public class StatisticsDAO {

    private Connection conn;

    public StatisticsDAO() {
        this.conn = ConnectionDB.getConnection();
    }

    // Tổng số sách
    public int getTotalBooks() {
        int total = 0;
        try {
            String sql = "SELECT SUM(quantity) AS total FROM books";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) total = rs.getInt("total");
            rs.close(); ps.close();
        } catch(Exception e) { e.printStackTrace(); }
        return total;
    }

    // Tổng số độc giả
    public int getTotalReaders() {
        int total = 0;
        try {
            String sql = "SELECT COUNT(*) AS total FROM users WHERE role='user'";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) total = rs.getInt("total");
            rs.close(); ps.close();
        } catch(Exception e) { e.printStackTrace(); }
        return total;
    }

    // Số sách đang mượn
    public int getBooksBorrowed() {
        int total = 0;
        try {
            String sql = "SELECT COUNT(*) AS total FROM borrowed WHERE return_date IS NULL";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) total = rs.getInt("total");
            rs.close(); ps.close();
        } catch(Exception e) { e.printStackTrace(); }
        return total;
    }

    // Số sách quá hạn
    public int getLateBooks() {
        int count = 0;
        try {
            String sql = "SELECT COUNT(*) FROM borrowed WHERE return_date IS NULL AND due_date < GETDATE()";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) count = rs.getInt(1);
            rs.close(); ps.close();
        } catch(Exception e) { e.printStackTrace(); }
        return count;
    }

    // Số sách mượn theo tháng
    public int[] getMonthlyBorrow() {
        int[] monthly = new int[12];
        try {
            String sql = "SELECT MONTH(borrow_date) AS month, COUNT(*) AS cnt FROM borrowed GROUP BY MONTH(borrow_date)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while(rs.next()){
                int m = rs.getInt("month");
                if(m >= 1 && m <= 12) monthly[m-1] = rs.getInt("cnt");
            }
            rs.close(); ps.close();
        } catch(Exception e){ e.printStackTrace(); }
        return monthly;
    }

    // Top 5 sách mượn nhiều nhất
    public List<Object[]> getTopBooks() {
        List<Object[]> list = new ArrayList<>();
        try {
            String sql = "SELECT TOP 5 b.title, COUNT(br.book_code) AS total " +
                         "FROM borrowed br JOIN books b ON br.book_code = b.code " +
                         "GROUP BY b.title ORDER BY total DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while(rs.next()){
                list.add(new Object[]{ rs.getString("title"), rs.getInt("total") });
            }
            rs.close(); ps.close();
        } catch(Exception e){ e.printStackTrace(); }
        return list;
    }

    // Thống kê số sách theo thể loại
    public Map<String,Integer> getBooksByCategory() {
        Map<String,Integer> map = new LinkedHashMap<>();
        try {
            String sql = "SELECT c.name AS category_name, SUM(b.quantity) AS total " +
                         "FROM books b JOIN categories c ON b.categories=c.code " +
                         "GROUP BY c.name ORDER BY total DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while(rs.next()){
                map.put(rs.getString("category_name"), rs.getInt("total"));
            }
            rs.close(); ps.close();
        } catch(Exception e){ e.printStackTrace(); }
        return map;
    }

    // Thống kê sách đúng hạn / quá hạn
    public Map<String,Integer> getOnTimeLateBooks() {
        Map<String,Integer> map = new LinkedHashMap<>();
        try {
            String sqlOnTime = "SELECT COUNT(*) FROM borrowed WHERE return_date IS NULL AND due_date >= GETDATE()";
            String sqlLate   = "SELECT COUNT(*) FROM borrowed WHERE return_date IS NULL AND due_date < GETDATE()";

            Statement st = conn.createStatement();
            ResultSet rs = st.executeQuery(sqlOnTime);
            if(rs.next()) map.put("Đúng hạn", rs.getInt(1));
            rs.close();

            rs = st.executeQuery(sqlLate);
            if(rs.next()) map.put("Quá hạn", rs.getInt(1));
            rs.close();
            st.close();
        } catch(Exception e){ e.printStackTrace(); }
        return map;
    }
}