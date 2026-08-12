// dao/BookDAO.java
package dao;

import java.sql.*;
import java.util.*;
import model.Book;
import model.ConnectionDB;

public class BookDAO {

    private Connection conn;

    public BookDAO() {
        this.conn = ConnectionDB.getConnection();
    }

    // Lấy tất cả sách
    public List<Book> getAllBooks() {
        List<Book> books = new ArrayList<>();
        String sql = "SELECT b.code, b.title, c.name AS category_name, b.author, b.year, b.publisher, b.quantity\n" +
                    "FROM books b\n" +
                    "JOIN categories c ON b.categories = c.code\n" +
                    "ORDER BY b.code;";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while(rs.next()) {
                Book b = new Book();
                b.setCode(rs.getString("code"));
                b.setTitle(rs.getString("title"));
                b.setCategories(rs.getString("category_name"));
                b.setAuthor(rs.getString("author"));
                b.setYear(rs.getInt("year"));
                b.setPublisher(rs.getString("publisher"));
                b.setQuantity(rs.getInt("quantity"));
                books.add(b);
            }
        } catch(Exception e) {
            e.printStackTrace();
        }
        return books;
    }
    public List<Book> searchBooks(String title, String author, String category, String publisher, String year){
    List<Book> list = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT b.code, b.title, c.name AS category_name, b.author, b.year, b.publisher, b.quantity " +
                     "FROM books b JOIN categories c ON b.categories = c.code WHERE 1=1";

        if(title != null && !title.trim().isEmpty()) sql += " AND LOWER(b.title) LIKE LOWER(?)";
        if(author != null && !author.trim().isEmpty()) sql += " AND LOWER(b.author) LIKE LOWER(?)";
        if(category != null && !category.trim().isEmpty()) sql += " AND b.categories=?";
        if(publisher != null && !publisher.trim().isEmpty()) sql += " AND b.publisher=?";
        if(year != null && !year.trim().isEmpty()) sql += " AND b.year=?";
        
        sql += " ORDER BY b.code";

        PreparedStatement ps = conn.prepareStatement(sql);
        int index = 1;
        if(title != null && !title.trim().isEmpty()) ps.setString(index++, "%" + title + "%");
        if(author != null && !author.trim().isEmpty()) ps.setString(index++, "%" + author + "%");
        if(category != null && !category.trim().isEmpty()) ps.setString(index++, category);
        if(publisher != null && !publisher.trim().isEmpty()) ps.setString(index++, publisher);
        if(year != null && !year.trim().isEmpty()) ps.setInt(index++, Integer.parseInt(year));

        ResultSet rs = ps.executeQuery();
        while(rs.next()){
            Book b = new Book();
            b.setCode(rs.getString("code"));
            b.setTitle(rs.getString("title"));
            b.setCategories(rs.getString("category_name"));
            b.setAuthor(rs.getString("author"));
            b.setYear(rs.getInt("year"));
            b.setPublisher(rs.getString("publisher"));
            b.setQuantity(rs.getInt("quantity"));
            list.add(b);
        }
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }
    return list;
}
}