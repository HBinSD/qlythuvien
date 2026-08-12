<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="model.ConnectionDB" %>
<%
    String username = (String) session.getAttribute("username");
    String fullName = (String) session.getAttribute("full_name");
    String cardID = (String) session.getAttribute("card_number");
    if(username==null){ response.sendRedirect("../login.jsp"); return; }

    List<String[]> borrowedBooks = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT b.id, bo.title, b.borrow_date, b.due_date " +
                     "FROM borrowed b JOIN books bo ON b.book_code=bo.code " +
                     "WHERE b.reader_card_number=? AND b.return_date IS NULL";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, cardID);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
            borrowedBooks.add(new String[]{
                rs.getString("id"),
                rs.getString("title"),
                rs.getString("borrow_date"),
                rs.getString("due_date")
            });
        }
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }

    java.util.Date today = new java.util.Date();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Trả sách</title>
<style>
body { font-family: Arial; background:#f0f2f5; margin:0; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content: space-between; align-items:center; padding:0 20px; }
.header .right-menu { display:flex; gap:20px; align-items:center; }
.header a { color:white; text-decoration:none; padding:6px 12px; background:#337ab7; border-radius:4px; }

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
.container { display:flex; min-height:100vh; }
/* THAY THẾ TOÀN BỘ CSS TỪ .main ĐẾN CUỐI */
.main { 
    flex:1; 
    padding:35px; 
    background: linear-gradient(135deg, #f8f9ff 0%, #e8f0fe 100%);
    min-height: calc(100vh - 60px);
    position: relative;
    overflow: hidden;
    border-radius: 0 25px 25px 0;
    box-shadow: inset -15px 0 40px rgba(74,105,173,0.08);
}

.main::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 2px;
    background: linear-gradient(90deg, transparent, rgba(74,105,173,0.4), transparent);
}

.main h2 {
    color: #4a69ad;
    font-size: 28px;
    font-weight: 600;
    margin-bottom: 30px;
    padding-bottom: 12px;
    position: relative;
}

.main h2::after {
    content: '';
    position: absolute;
    bottom: 0;
    left: 0;
    width: 60px;
    height: 4px;
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    border-radius: 3px;
}

/* TABLE */
table { 
    width:100%; 
    border-collapse:collapse; 
    background: rgba(255,255,255,0.95);
    backdrop-filter: blur(15px);
    border-radius: 24px;
    overflow: hidden;
    box-shadow: 0 25px 50px rgba(0,0,0,0.12);
    border: 1px solid rgba(74,105,173,0.15);
    margin-top: 0;
}

th { 
    background: linear-gradient(135deg, #4a69ad, #5a7bd8) !important;
    color:white; 
    font-weight: 600;
    padding: 20px 18px;
    text-align: center;
    font-size: 14px;
    letter-spacing: 0.8px;
    text-transform: uppercase;
    position: sticky;
    top: 0;
    z-index: 20;
}

td { 
    padding:16px 18px; 
    text-align:center; 
    border-bottom: 1px solid rgba(74,105,173,0.08);
    font-weight: 500;
    font-size: 15px;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

tr:nth-child(even){ 
    background:rgba(74,105,173,0.025); 
}

tr:hover td {
    background: rgba(74,105,173,0.12);
    transform: translateX(6px);
    box-shadow: inset 8px 0 16px rgba(74,105,173,0.08);
}

/* THAY THẾ CSS STATUS TRONG .main */
.status { 
    font-weight:600; 
    font-size: 12px;
    padding: 6px 12px;
    border-radius: 20px;
    display: inline-block;
    width: 100%;
    box-sizing: border-box;
    text-align: center;
    font-family: -apple-system, sans-serif;
    box-shadow: 0 3px 10px rgba(0,0,0,0.08);
    line-height: 1.3;
}

.status.on-time { 
    background: linear-gradient(135deg, rgba(46,204,113,0.2), rgba(39,174,96,0.2));
    color: #27ae60;
    border: 1px solid rgba(46,204,113,0.3);
}

.status.late { 
    background: linear-gradient(135deg, rgba(231,76,60,0.25), rgba(192,57,43,0.25));
    color: #e74c3c;
    border: 1px solid rgba(231,76,60,0.4);
}


/* RETURN BUTTON */
input[type="submit"] {
    padding:12px 24px !important;
    background: linear-gradient(135deg, #e74c3c, #c0392b) !important;
    color: white !important;
    border: none !important;
    border-radius: 25px !important;
    font-weight: 600 !important;
    font-size: 14px !important;
    cursor: pointer !important;
    transition: all 0.3s ease !important;
    box-shadow: 0 6px 20px rgba(231,76,60,0.3) !important;
    text-transform: uppercase !important;
    letter-spacing: 0.5px !important;
    min-width: 100px;
    font-family: -apple-system, sans-serif;
}

input[type="submit"]:hover {
    transform: translateY(-2px) !important;
    box-shadow: 0 12px 30px rgba(231,76,60,0.4) !important;
}

input[type="submit"]:active {
    transform: translateY(0) !important;
}

/* FORM */
form {
    margin: 0 !important;
    display: inline-block;
}

/* EMPTY STATE */
<% if(borrowedBooks.isEmpty()) { %>
.main {
    flex: 1;
    padding: 40px 35px;
    background: linear-gradient(135deg, #f8f9ff 0%, #e8f0fe 100%);
    min-height: calc(100vh - 60px);
    position: relative;
    overflow: hidden;
    border-radius: 0 25px 25px 0;
    box-shadow: inset -15px 0 40px rgba(74,105,173,0.08);
}

/* Tiêu đề "Sách đang mượn" */
.main h2 {
    color: #4a69ad;
    font-size: 28px;
    font-weight: 600;
    margin-bottom: 40px;
    padding-bottom: 12px;
    position: relative;
    text-align: left;
}

.main h2::after {
    content: '';
    position: absolute;
    bottom: 0;
    left: 0;
    width: 70px;
    height: 4px;
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    border-radius: 3px;
}

.main table {
    display: none;
}

.main::after {
    content: 'Bạn chưa mượn sách nào hoặc đã trả hết tất cả sách.';
    display: block;
    margin: 30px auto 0;
    max-width: 520px;
    font-size: 18px;
    line-height: 1.7;
    color: #555;
    background: rgba(255,255,255,0.95);
    padding: 45px 40px;
    border-radius: 20px;
    box-shadow: 0 20px 40px rgba(0,0,0,0.1);
    backdrop-filter: blur(15px);
    border: 1px solid rgba(74,105,173,0.15);
    text-align: center;
    font-weight: 500;
}
<% } %>
</style>
</head>
<body>
<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="right-menu">
        👤 <%= fullName %>
        <a href="<%=request.getContextPath()%>/LogoutServlet">Đăng xuất</a>
    </div>
</div>
    
    <div class="container"> 
        <div class="sidebar">
            <a href="index.jsp">🏠 Trang chủ</a>
            <a href="../user/quanlysach.jsp">📚 Danh sách sách có thể mượn</a>
            <a href="borrow.jsp">📚 Mượn sách</a>
            <a href="return.jsp" class="active">📖 Trả sách</a>
            <a href="history.jsp">📜 Lịch sử</a>
        </div>
        <div class="main">
            <h2>Sách đang mượn</h2>
            <table>
            <tr>
                <th style="width: 18%;">Tiêu đề</th>
                <th style="width: 18%;">Ngày mượn</th>
                <th style="width: 18%;">Ngày hẹn trả</th>
                <th style="width: 16%;">Trạng thái</th>
                <th style="width: 30%;">Trả sách</th>
            </tr>
            <% for(String[] b : borrowedBooks) { 
                   java.sql.Date dueDate = java.sql.Date.valueOf(b[3]);
                   boolean late = today.after(dueDate);
            %>
            <tr>
                <td><%= b[1] %></td>
                <td><%= b[2] %></td>
                <td><%= b[3] %></td>
                <td><span class="status <%= late ? "late" : "on-time" %>">
                    <%= late ? "Quá hạn" : "Chưa đến hạn" %>
                </span></td>
                <td>
                    <form action="<%=request.getContextPath()%>/ReturnServlet" method="post">
                        <input type="hidden" name="borrow_id" value="<%= b[0] %>">
                        <input type="submit" value="Trả ngay">
                    </form>
                </td>
            </tr>
            <% } %>
            </table>    
        </div>
    </div>
</body>
</html>