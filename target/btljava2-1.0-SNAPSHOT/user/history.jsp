<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="model.ConnectionDB" %>
<%
    String username = (String) session.getAttribute("username");
        String cardID = (String) session.getAttribute("card_number");
    if(username == null){
        response.sendRedirect("../login.jsp");
        return;
    }
    
    String fullName = (String) session.getAttribute("full_name");

    List<String[]> historyList = new ArrayList<>();
    try{
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT b.book_code, bo.title, b.borrow_date, b.due_date, b.return_date, b.penalty " +
                     "FROM borrowed b JOIN books bo ON b.book_code=bo.code " +
                     "WHERE b.reader_card_number = ? ORDER BY b.borrow_date DESC";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, cardID);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
            historyList.add(new String[]{
                rs.getString("book_code"),
                rs.getString("title"),
                rs.getString("borrow_date"),
                rs.getString("due_date"),
                rs.getString("return_date"),
                String.valueOf(rs.getDouble("penalty"))
            });
        }
        rs.close(); ps.close(); conn.close();
    }catch(Exception e){ e.printStackTrace(); }

    java.util.Date today = new java.util.Date();
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Lịch sử mượn/trả sách</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content:space-between; align-items:center; padding:0 20px; }
.header .right-menu { display:flex; gap:20px; align-items:center; }
.header a { color:white; text-decoration:none; padding:6px 12px; background:#337ab7; border-radius:4px; }

.container { display:flex; min-height:100vh; }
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

/* CARDS */
.cards { 
    display:flex; 
    gap:25px; 
    margin-bottom:35px; 
}

.card { 
    flex:1; 
    background: rgba(255,255,255,0.95);
    backdrop-filter: blur(15px);
    padding:30px 25px;
    border-radius: 20px;
    box-shadow: 0 20px 40px rgba(0,0,0,0.1);
    border: 1px solid rgba(74,105,173,0.15);
    text-align: center;
    transition: all 0.3s ease;
    position: relative;
    overflow: hidden;
}

.card::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: 4px;
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
}

.card:hover {
    transform: translateY(-8px);
    box-shadow: 0 30px 60px rgba(0,0,0,0.15);
}

.card h3 {
    color: #4a69ad;
    font-size: 18px;
    font-weight: 600;
    margin-bottom: 10px;
}

.card p {
    font-size: 36px;
    font-weight: 700;
    color: #333;
    margin: 0;
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
}

/* TITLES */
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
    width: 70px;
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
}

th { 
    background: linear-gradient(135deg, #4a69ad, #5a7bd8) !important;
    color:white; 
    font-weight: 600;
    padding: 20px 16px;
    text-align: center;
    font-size: 13px;
    letter-spacing: 0.8px;
    text-transform: uppercase;
    position: sticky;
    top: 0;
    z-index: 20;
}

td { 
    padding:16px 16px; 
    text-align:center; 
    border-bottom: 1px solid rgba(74,105,173,0.08);
    font-weight: 500;
    font-size: 14px;
    transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

tr:nth-child(even){ 
    background:rgba(74,105,173,0.025); 
}

tr:hover td {
    background: rgba(74,105,173,0.12);
    transform: translateX(6px);
}

/* STATUS */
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
    margin: 5% 0px;
}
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
        <a href="quanlysach.jsp">📚 Danh sách sách có thể mượn</a>
        <a href="borrow.jsp">📚 Mượn sách</a>
        <a href="return.jsp">📖 Trả sách</a>
        <a href="history.jsp" class="active">📜 Lịch sử</a>
    </div>

    <div class="main">
        <div class="cards">
            <div class="card">
                <h3>Tổng sách mượn</h3>
                <p><%= historyList.size() %> cuốn</p>
            </div>
        </div>

        <h2>Lịch sử mượn/trả sách</h2>
        <table>
            <tr>
                <th>Mã sách</th>
                <th>Tiêu đề</th>
                <th>Ngày mượn</th>
                <th>Ngày hẹn trả</th>
                <th>Ngày trả</th>
                <th>Trạng thái</th>
                <th>Phạt (VND)</th>
            </tr>
            <% 
                for(String[] h : historyList){
                    String bookCode   = h[0];
                    String title      = h[1];
                    String borrowDate = h[2];
                    String dueStr     = h[3];
                    String returnStr  = h[4];
                    // double storedPenalty = Double.parseDouble(h[5]); // cũ, không dùng nữa

                    java.sql.Date dueDate = java.sql.Date.valueOf(dueStr);
                    java.sql.Date returnDate = (returnStr != null && !returnStr.trim().isEmpty()) 
                                               ? java.sql.Date.valueOf(returnStr) : null;

                    boolean isReturned = (returnDate != null);
                    double fine = 0;
                    String statusText = "";
                    String statusClass = "on-time";

                    if (isReturned) {
                        // Đã trả sách → tính phạt dựa trên ngày trả thực tế
                        long diff = returnDate.getTime() - dueDate.getTime();
                        long daysLate = diff / (1000 * 60 * 60 * 24);

                        if (daysLate > 0) {
                            fine = daysLate * 20000;
                            statusText = "Quá hạn " + daysLate + " ngày";
                            statusClass = "late";
                        } else {
                            statusText = "Đúng hạn";
                            statusClass = "on-time";
                        }
                    } else {
                        // Chưa trả sách
                        long diff = today.getTime() - dueDate.getTime();
                        long daysLate = diff / (1000 * 60 * 60 * 24);

                        if (daysLate > 0) {
                            statusText = "Chưa trả - Quá hạn " + daysLate + " ngày";
                            statusClass = "late";
                            // fine = 0;  // hoặc có thể tính tạm nếu muốn
                        } else {
                            statusText = "Đang mượn - Chưa đến hạn";
                            statusClass = "on-time";
                        }
                    }
                %>
                <tr>
                    <td><%= bookCode %></td>
                    <td><%= title %></td>
                    <td><%= borrowDate %></td>
                    <td><%= dueStr %></td>
                    <td><%= isReturned ? returnStr : "-" %></td>
                    <td class="status <%= statusClass %>">
                        <%= statusText %>
                    </td>
                    <td><%= String.format("%,.0f", fine) %> đ</td>
                </tr>
                <% } %>
        </table>
    </div>
</div>

</body>
</html>