<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, model.ConnectionDB" %>
<%
    String username = (String) session.getAttribute("username");
    String fullName = (String) session.getAttribute("full_name");
    String cardID = (String) session.getAttribute("card_number");
    if(username == null){ response.sendRedirect("../login.jsp"); return; }

    // Lấy danh sách sách có thể mượn
    List<String[]> availableBooks = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT code, title, quantity FROM books WHERE quantity > 0";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while(rs.next()) availableBooks.add(new String[]{rs.getString("code"), rs.getString("title"), String.valueOf(rs.getInt("quantity"))});
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }

    // Lấy danh sách sách đang mượn
    List<String[]> borrowedBooks = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT b.book_code, bo.title, b.borrow_date, b.due_date " +
                     "FROM borrowed b JOIN books bo ON b.book_code=bo.code " +
                     "WHERE b.reader_card_number=? AND b.return_date IS NULL";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, cardID);
        ResultSet rs = ps.executeQuery();
        while(rs.next()) borrowedBooks.add(new String[]{rs.getString("book_code"), rs.getString("title"), rs.getString("borrow_date"), rs.getString("due_date")});
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){ e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Mượn sách - Thư viện</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header { height:60px; background:#4a69ad; color:white; display:flex; justify-content: space-between; align-items:center; padding:0 20px; }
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

/* THAY THẾ TOÀN BỘ CSS MAIN + CARDS + TABLE */
.main { 
    flex:1; 
    padding:35px; 
    background: linear-gradient(135deg, #f8f9ff 0%, #e8f0fe 100%);
    min-height: calc(100vh - 60px);
    position: relative;
    overflow: hidden;
    border-radius: 0 25px 25px 0;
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
    font-size: 32px;
    font-weight: 700;
    color: #333;
    margin: 0;
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
}

/* BORROW BUTTON */
a[href="borrowForm.jsp"] {
    display: inline-flex;
    align-items: center;
    gap: 12px;
    padding:16px 32px;
    background: linear-gradient(135deg, #27ae60, #2ecc71);
    color:white;
    border-radius: 16px;
    text-decoration:none;
    font-weight: 600;
    font-size: 16px;
    margin-bottom:30px;
    box-shadow: 0 10px 30px rgba(39,174,96,0.3);
    transition: all 0.3s ease;
}

a[href="borrowForm.jsp"]:hover {
    transform: translateY(-3px);
    box-shadow: 0 20px 40px rgba(39,174,96,0.4);
}

/* TITLES */
.main h3 {
    color: #4a69ad;
    font-size: 24px;
    font-weight: 600;
    margin-bottom: 20px;
    padding-bottom: 10px;
    position: relative;
}

.main h3::after {
    content: '';
    position: absolute;
    bottom: 0;
    left: 0;
    width: 50px;
    height: 3px;
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    border-radius: 2px;
}

/* TABLE */
table { 
    width:100%; 
    border-collapse:collapse; 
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
    transform: translateX(4px);
}

/* EMPTY STATE */
<% if(borrowedBooks.isEmpty()) { %>
.main table {
    position: relative;
}
.main table::after {
    content: '📚 Hiện tại bạn chưa mượn sách nào!';
    position: absolute;
    top: 50%;
    left: 50%;
    transform: translate(-50%, -50%);
    color: #6c757d;
    font-size: 18px;
    font-weight: 500;
    background: rgba(255,255,255,0.9);
    padding: 40px 60px;
    border-radius: 16px;
    box-shadow: 0 10px 30px rgba(0,0,0,0.1);
    white-space: nowrap;
}
.main table tbody tr { display: none; }
<% } %>

/* MODAL FORM MƯỢN SÁCH */
.modal-overlay {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: rgba(0,0,0,0.6);
    backdrop-filter: blur(8px);
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 10000;
    opacity: 0;
    visibility: hidden;
    transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
}

.modal-overlay.show {
    opacity: 1;
    visibility: visible;
}

.modal-content {
    background: rgba(255,255,255,0.98);
    backdrop-filter: blur(20px);
    border-radius: 24px;
    padding: 40px;
    max-width: 500px;
    width: 90%;
    max-height: 90vh;
    overflow-y: auto;
    box-shadow: 0 30px 80px rgba(0,0,0,0.3);
    border: 1px solid rgba(74,105,173,0.2);
    transform: scale(0.7) translateY(50px);
    transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
}

.modal-overlay.show .modal-content {
    transform: scale(1) translateY(0);
}

.modal-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 25px;
    padding-bottom: 20px;
    border-bottom: 2px solid rgba(74,105,173,0.1);
}

.modal-title {
    color: #4a69ad;
    font-size: 26px;
    font-weight: 700;
    margin: 0;
}

.modal-close {
    background: none;
    border: none;
    font-size: 28px;
    cursor: pointer;
    color: #999;
    padding: 5px;
    border-radius: 50%;
    width: 40px;
    height: 40px;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.3s ease;
}

.modal-close:hover {
    background: rgba(231,76,60,0.1);
    color: #e74c3c;
    transform: rotate(90deg);
}

.modal-body label {
    display: block;
    margin: 12px 0 8px 0;
    color: #555;
    font-weight: 600;
    font-size: 14px;
    
}

.modal-body select,
.modal-body input {
    width: 100%;
    padding: 14px 18px;
    border: 2px solid rgba(74,105,173,0.2);
    border-radius: 14px;
    font-size: 15px;
    background: rgba(255,255,255,0.9);
    transition: all 0.3s ease;
    box-sizing: border-box;
}

.modal-body select:focus,
.modal-body input:focus {
    outline: none;
    border-color: #4a69ad;
    box-shadow: 0 0 0 4px rgba(74,105,173,0.1);
    transform: translateY(-1px);
}

.modal-notice {
    background: linear-gradient(135deg, rgba(39,174,96,0.1), rgba(46,204,113,0.1));
    border: 1px solid rgba(39,174,96,0.3);
    border-radius: 12px;
    padding: 16px 20px;
    margin: 20px 0;
    color: #27ae60;
    font-weight: 500;
    text-align: center;
    box-shadow: 0 4px 15px rgba(39,174,96,0.1);
}

.modal-actions {
    display: flex;
    gap: 15px;
    margin-top: 30px;
}

.btn-modal {
    flex: 1;
    padding: 16px 24px;
    border: none;
    border-radius: 16px;
    font-size: 16px;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.3s ease;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 10px;
}

.btn-confirm {
    background: linear-gradient(135deg, #27ae60, #2ecc71);
    color: white;
    box-shadow: 0 8px 25px rgba(39,174,96,0.3);
}

.btn-cancel {
    background: linear-gradient(135deg, #95a5a6, #7f8c8d);
    color: white;
    box-shadow: 0 8px 25px rgba(149,165,166,0.3);
}

.btn-modal:hover {
    transform: translateY(-3px);
    box-shadow: 0 15px 35px rgba(0,0,0,0.2);
}

@media (max-width: 768px) {
    .modal-content { margin: 20px; padding: 25px; }
    .modal-actions { flex-direction: column; }
}
.borrow-btn {
    display: inline-flex;
    align-items: center;
    gap: 12px;
    padding:18px 36px;
    background: linear-gradient(135deg, #27ae60, #2ecc71);
    color:white;
    border: none;
    border-radius: 20px;
    text-decoration:none;
    font-weight: 700;
    font-size: 16px;
    margin-bottom:30px;
    box-shadow: 0 12px 35px rgba(39,174,96,0.4);
    cursor: pointer;
    transition: all 0.3s ease;
}

.borrow-btn:hover {
    transform: translateY(-4px) scale(1.05);
    box-shadow: 0 20px 45px rgba(39,174,96,0.5);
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
        <a href="index.jsp" >🏠 Trang chủ</a>
        <a href="../user/quanlysach.jsp">📚 Danh sách sách có thể mượn</a>
        <a href="borrow.jsp" class="active">📚 Mượn sách</a>
        <a href="return.jsp">📖 Trả sách</a>
        <a href="history.jsp">📜 Lịch sử</a>
    </div>

    <div class="main">
            <div class="cards">
        <div class="card">
            <h3>Số sách có thể mượn</h3>
            <p><%= availableBooks.size() %> cuốn</p>
        </div>
        <div class="card">
            <h3>Số sách đang mượn</h3>
            <p><%= borrowedBooks.size() %> cuốn</p>
        </div>
    </div>

        <button onclick="openBorrowModal()" class="borrow-btn">
            ➕ Mượn sách mới
        </button>

        <h3>Sách đang mượn</h3>
        <table>
            <tr><th>Mã sách</th><th>Tiêu đề</th><th>Ngày mượn</th><th>Ngày hẹn trả</th></tr>
            <% for(String[] b : borrowedBooks) { %>
            <tr>
                <td><%=b[0]%></td>
                <td><%=b[1]%></td>
                <td><%=b[2]%></td>
                <td><%=b[3]%></td>
            </tr>
            <% } %>
        </table>
        
                <!-- FORM MƯỢN SÁCH -->
        <div id="borrowModal" class="modal-overlay">
            <div class="modal-content">
                <div class="modal-header">
                    <h2 class="modal-title">📚 Mượn sách mới</h2>
                    <button class="modal-close" onclick="closeBorrowModal()">×</button>
                </div>

                <div class="modal-body">
                    <div class="modal-notice">
                        💰 Phí mượn sách: <strong>50,000 VND</strong>
                    </div>

                    <form id="borrowForm" action="<%=request.getContextPath()%>/BorrowServlet" method="post">
                        <label>Chọn sách:</label>
                        <select name="book_code" required>
                            <% for(String[] b : availableBooks){ %>
                                <option value="<%=b[0]%>"><%=b[1]%> (Còn: <%=b[2]%> cuốn)</option>
                            <% } %>
                        </select>

                        <label>Thời gian mượn:</label>
                        <select name="due_option" required>
                            <option value="day">📅 1 Ngày</option>
                            <option value="week">📆 1 Tuần</option>
                            <option value="month">📅 1 Tháng</option>
                        </select>

                        <div class="modal-actions">
                            <button type="button" class="btn-modal btn-cancel" onclick="closeBorrowModal()">
                                ❌ Hủy
                            </button>
                            <button type="submit" class="btn-modal btn-confirm">
                                ✅ Xác nhận mượn
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
    <script>
    function openBorrowModal() {
        document.getElementById('borrowModal').classList.add('show');
        document.body.style.overflow = 'hidden';
    }

    function closeBorrowModal() {
        document.getElementById('borrowModal').classList.remove('show');
        document.body.style.overflow = 'auto';
    }

    // Đóng modal khi click overlay
    document.getElementById('borrowModal').addEventListener('click', function(e) {
        if(e.target.classList.contains('modal-overlay')) {
            closeBorrowModal();
        }
    });

    // Đóng bằng ESC
    document.addEventListener('keydown', function(e) {
        if(e.key === 'Escape') {
            closeBorrowModal();
        }
    });
    </script>
</html>