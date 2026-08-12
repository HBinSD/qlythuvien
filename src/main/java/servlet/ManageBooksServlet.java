// servlet/ManageBooksServlet.java
package servlet;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;
import dao.BookDAO;
import model.Book;

public class ManageBooksServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        BookDAO dao = new BookDAO();
        List<Book> booksList = dao.getAllBooks();

        // In ra console kiểm tra
        System.out.println("Số sách lấy được: " + booksList.size());

        // Set attribute sang JSP
        request.setAttribute("booksList", booksList);

        // Forward sang JSP
        request.getRequestDispatcher("manageBooks.jsp").forward(request, response);
    }
}