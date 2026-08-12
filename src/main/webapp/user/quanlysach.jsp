<%@page import="model.ConnectionDB"%>
<%@page import="java.sql.*"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, model.Book, dao.BookDAO" %>

<%
    // Lấy dữ liệu trực tiếp từ DAO
    String searchTitle = request.getParameter("title");
    String searchAuthor = request.getParameter("author");
    String searchCategory = request.getParameter("category");
    String searchPublisher = request.getParameter("publisher");
    String searchYear = request.getParameter("year");

    BookDAO dao = new BookDAO();
    List<Book> booksList = dao.searchBooks(searchTitle, searchAuthor, searchCategory, searchPublisher, searchYear);
    
    String fullName = (String) session.getAttribute("full_name");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Quản lý sách</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header {
    height: 60px; background:#4a69ad; color:white; display:flex;
    justify-content: space-between; align-items:center; padding:0 20px;
}
.header .user { background:#d3d6db; color:#333; padding:5px 10px; border-radius:5px; }
.header .right-menu { display:flex; gap:20px; align-items:center; }
.header a { color:white; text-decoration:none; padding:6px 12px; background:#337ab7; border-radius:4px; }

.container { display:flex; min-height: calc(100vh - 60px); }
.sidebar {
    width:220px; 
    background: linear-gradient(180deg, #3a5999 0%, #2d4373 100%);
    color:white; 
    display:flex; 
    flex-direction:column; 
    padding:25px 0;
    position: relative;
    overflow: hidden;
    box-shadow: 4px 0 25px rgba(58,89,153,0.3);
}

.sidebar::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: linear-gradient(45deg, transparent 30%, rgba(255,255,255,0.1) 50%, transparent 70%);
    animation: shine 3s infinite;
}

@keyframes shine {
    0% { transform: translateX(-100%) translateY(-100%) rotate(45deg); }
    100% { transform: translateX(100%) translateY(100%) rotate(45deg); }
}

.sidebar a { 
    padding:14px 25px; 
    color:rgba(255,255,255,0.9);
    text-decoration:none; 
    display:flex; 
    align-items:center; 
    gap:12px;
    margin: 4px 12px;
    border-radius: 0 16px 16px 0;
    font-weight: 500;
    font-size: 15px;
    position: relative;
    overflow: hidden;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
    transform: translateX(0);
}

.sidebar a::before {
    content: '';
    position: absolute;
    left: 0;
    top: 0;
    bottom: 0;
    width: 0;
    background: linear-gradient(135deg, rgba(255,255,255,0.2), rgba(255,255,255,0.1));
    transition: width 0.3s ease;
    z-index: 0;
}

.sidebar a::after {
    content: '';
    position: absolute;
    left: 8px;
    top: 50%;
    width: 0;
    height: 0;
    border-radius: 50%;
    background: rgba(255,255,255,0.3);
    transition: all 0.4s ease;
    transform: translateY(-50%);
}

.sidebar a span { 
    position: relative; 
    z-index: 2; 
    transition: all 0.3s ease;
}

.sidebar a.active, .sidebar a:hover { 
    background: rgba(255,255,255,0.15);
    transform: translateX(8px) scale(1.02);
    box-shadow: 0 8px 25px rgba(0,0,0,0.2);
}

.sidebar a.active::before,
.sidebar a:hover::before {
    width: 100%;
}

.sidebar a.active::after,
.sidebar a:hover::after {
    width: 8px;
    height: 8px;
    animation: pulse 1.5s infinite;
}

@keyframes pulse {
    0% { box-shadow: 0 0 0 0 rgba(255,255,255,0.7); }
    70% { box-shadow: 0 0 0 8px rgba(255,255,255,0); }
    100% { box-shadow: 0 0 0 0 rgba(255,255,255,0); }
}

/* ACTIVE INDICATOR */
.sidebar a.active {
    position: relative;
}
.sidebar a.active::before {
    background: linear-gradient(135deg, #4a69ad, #5a7bd8) !important;
    width: 4px !important;
    border-radius: 0 2px 2px 0;
}

/* THAY THẾ TOÀN BỘ CSS MAIN + SEARCH + TABLE */
.main { 
    flex:1; 
    padding:30px; 
    background: linear-gradient(135deg, #f8f9ff 0%, #e8f0fe 100%);
    min-height: calc(100vh - 60px);
    position: relative;
    overflow: hidden;
}

.main::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 1px;
    background: linear-gradient(90deg, transparent, rgba(74,105,173,0.3), transparent);
}

/* SEARCH FORM */
.search-form {
    background: rgba(255,255,255,0.9);
    backdrop-filter: blur(15px);
    padding:25px 30px;
    border-radius: 20px;
    box-shadow: 0 15px 35px rgba(0,0,0,0.1);
    border: 1px solid rgba(74,105,173,0.15);
    margin-bottom: 30px;
}

.search-left { 
    display:flex; 
    gap:12px; 
    flex-wrap:wrap; 
    align-items: end;
}

.search-left input, 
.search-left select { 
    padding:12px 16px; 
    border: 2px solid rgba(74,105,173,0.2);
    border-radius: 12px;
    font-size: 14px;
    min-width: 160px;
    transition: all 0.3s ease;
    background: rgba(255,255,255,0.8);
}

.search-left input:focus,
.search-left select:focus {
    outline: none;
    border-color: #4a69ad;
    box-shadow: 0 0 0 3px rgba(74,105,173,0.1);
    transform: translateY(-1px);
}

.search-left button { 
    padding:14px 24px; 
    cursor:pointer; 
    border:none; 
    color:white; 
    border-radius: 12px; 
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    font-weight: 600;
    font-size: 14px;
    transition: all 0.3s ease;
    box-shadow: 0 5px 15px rgba(74,105,173,0.3);
    white-space: nowrap;
}

.search-left button:hover {
    transform: translateY(-2px);
    box-shadow: 0 10px 25px rgba(74,105,173,0.4);
}

/* TABLE */
table { 
    width:100%; 
    border-collapse:collapse; 
    margin-top:0;
    background: rgba(255,255,255,0.95);
    border-radius: 20px;
    overflow: hidden;
    box-shadow: 0 20px 40px rgba(0,0,0,0.1);
    border: 1px solid rgba(74,105,173,0.15);
}

th { 
    background: linear-gradient(135deg, #4a69ad, #5a7bd8) !important;
    color:white; 
    font-weight: 600;
    padding: 18px 16px;
    text-align: center;
    font-size: 14px;
    letter-spacing: 0.5px;
    position: sticky;
    top: 0;
    z-index: 10;
    text-transform: uppercase;
}

td { 
    padding:14px 16px; 
    text-align:center; 
    border-bottom: 1px solid rgba(74,105,173,0.08);
    font-weight: 500;
    font-size: 14px;
    transition: all 0.25s ease;
}

tr:nth-child(even){ 
    background:rgba(74,105,173,0.02); 
}

tr:hover td {
    background: rgba(74,105,173,0.1);
    transform: translateX(3px);
}

/* EMPTY STATE */
<% if((booksList == null || booksList.isEmpty())) { %>
.main table tbody tr td {
    background: linear-gradient(135deg, #f8f9ff, #e8f0fe);
    color: #6c757d;
    font-style: italic;
    font-size: 16px;
    padding: 60px 20px;
    text-align: center;
}
<% } %>
</style>
</head>
<body>
<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="right-menu">
        <span>👤 <%= fullName %></span>
        <a href="<%=request.getContextPath()%>/LogoutServlet">Đăng xuất</a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="../user/index.jsp">🏠 Trang chủ</a>
        <a href="../user/quanlysach.jsp" class="active">📚 Danh sách sách có thể mượn</a>
        <a href="../user/borrow.jsp">📚 Mượn sách</a>
        <a href="../user/return.jsp">📖 Trả sách</a>
        <a href="../user/history.jsp">📜 Lịch sử</a>
    </div>

    <div class="main">
        <div class="search-form">
            <form method="get" action="quanlysach.jsp" class="search-left">
                    <input type="text" name="title" placeholder="Tên sách" value="<%= request.getParameter("title") != null ? request.getParameter("title") : "" %>">
                    <input type="text" name="author" placeholder="Tác giả" value="<%= request.getParameter("author") != null ? request.getParameter("author") : "" %>">
                    <select name="category">
                        <option value="">Lĩnh vực</option>
                        <%-- Load categories từ DB --%>
                        <%
                            Connection conn = ConnectionDB.getConnection();
                            PreparedStatement psCat = conn.prepareStatement("SELECT code, name FROM categories");
                            ResultSet rsCat = psCat.executeQuery();
                            while(rsCat.next()){
                                String code = rsCat.getString("code");
                                String name = rsCat.getString("name");
                                String selected = code.equals(request.getParameter("category")) ? "selected" : "";
                        %>
                            <option value="<%= code %>" <%= selected %>><%= name %></option>
                        <% } rsCat.close(); psCat.close(); conn.close(); %>
                    </select>

                    <select name="publisher">
                        <option value="">Nhà xb</option>
                        <%-- Load distinct publisher từ books --%>
                        <%
                            conn = ConnectionDB.getConnection();
                            psCat = conn.prepareStatement("SELECT DISTINCT publisher FROM books");
                            rsCat = psCat.executeQuery();
                            while(rsCat.next()){
                                String pub = rsCat.getString("publisher");
                                String selected = pub.equals(request.getParameter("publisher")) ? "selected" : "";
                        %>
                            <option value="<%= pub %>" <%= selected %>><%= pub %></option>
                        <% } rsCat.close(); psCat.close(); conn.close(); %>
                    </select>

                    <select name="year">
                        <option value="">Năm xb</option>
                        <%
                            conn = ConnectionDB.getConnection();
                            psCat = conn.prepareStatement("SELECT DISTINCT year FROM books ORDER BY year DESC");
                            rsCat = psCat.executeQuery();
                            while(rsCat.next()){
                                String y = rsCat.getString("year");
                                String selected = y.equals(request.getParameter("year")) ? "selected" : "";
                        %>
                            <option value="<%= y %>" <%= selected %>><%= y %></option>
                        <% } rsCat.close(); psCat.close(); conn.close(); %>
                    </select>

                    <button type="submit">Tìm kiếm</button>
                </form>
        </div>

        <table>
            <thead>
                <tr>
                    <th>STT</th>
                    <th>Mã sách</th>
                    <th>Tên sách</th>
                    <th>Thể loại</th>
                    <th>Tên tác giả</th>
                    <th>Năm xuất bản</th>
                    <th>NXB</th>
                    <th>SL</th>
                </tr>
            </thead>
            <tbody>
            <%
                if(booksList != null && !booksList.isEmpty()){
                    int stt = 1;
                    for(Book b : booksList){
            %>
                <tr>
                    <td><%= stt++ %></td>
                    <td><%= b.getCode() %></td>
                    <td><%= b.getTitle() %></td>
                    <td><%= b.getCategories() %></td>
                    <td><%= b.getAuthor() %></td>
                    <td><%= b.getYear() %></td>
                    <td><%= b.getPublisher() %></td>
                    <td><%= b.getQuantity() %></td>
                </tr>
            <%
                    }
                } else {
            %>
                <tr><td colspan="7">Chưa có dữ liệu</td></tr>
            <%
                }
            %>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>