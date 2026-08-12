<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, model.ConnectionDB" %>
<%
    // Kiểm tra session
    String username = (String) session.getAttribute("username");
    String cardID = (String) session.getAttribute("card_number");
    if(username == null){
        response.sendRedirect("../login.jsp");
        return;
    }

    // Lấy thông tin user từ DB
    String fullName = username;
    String dob = "";
    String phone = "";
    String email = "";
    String numberID = "";

    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT full_name, dob, phone, email, card_number FROM user_info WHERE username=?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, username);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            fullName = rs.getString("full_name");
            dob = rs.getString("dob");
            phone = rs.getString("phone");
            email = rs.getString("email");
            numberID = rs.getString("card_number");
        }
        rs.close(); ps.close(); conn.close();
    } catch(Exception e){
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Thông tin User</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header {
    height:60px; background:#4a69ad; color:white; display:flex;
    justify-content: space-between; align-items:center; padding:0 20px;
}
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

.main { 
    flex:1; 
    padding:30px; 
    margin:20px; 
    border-radius:12px;
    position: relative;
    overflow: hidden;
    box-shadow: 0 15px 35px rgba(74, 105, 173, 0.3);
}

.user-info { 
    max-width:550px; 
    margin:auto; 
    background: rgba(255,255,255,0.95);
    border-radius: 20px;
    padding: 35px;
    backdrop-filter: blur(15px);
    border: 1px solid rgba(255,255,255,0.2);
    box-shadow: 0 20px 40px rgba(0,0,0,0.15);
    position: relative;
}

.user-info h2 { 
    margin-bottom:25px; 
    color: #4a69ad;
    font-size: 26px;
    font-weight: 600;
    text-align: center;
    position: relative;
}
.user-info h2::after {
    content: '';
    position: absolute;
    bottom: -8px;
    left: 50%;
    transform: translateX(-50%);
    width: 60px;
    height: 3px;
    background: linear-gradient(90deg, #4a69ad, #5a7bd8);
    border-radius: 2px;
}

.user-info table { 
    width:100%; 
    border-collapse: collapse; 
    margin-bottom:15px;
    border-radius: 12px;
    overflow: hidden;
    box-shadow: 0 8px 25px rgba(0,0,0,0.1);
}
.user-info th { 
    color: black;
    font-weight: 600;
    padding: 15px 12px;
    text-align: left;
    font-size: 14px;
    letter-spacing: 0.5px;
}
.user-info td { 
    padding: 16px 12px;
    color: #333;
    font-weight: 500;
    font-size: 15px;
    border-bottom: 1px solid rgba(74,105,173,0.1);
    transition: all 0.2s ease;
}
.user-info tr:hover td {
    background: rgba(74,105,173,0.05);
    transform: translateX(5px);
}

.edit-btn {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    padding:16px 28px;
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    color:white;
    border: none;
    border-radius: 16px;
    font-weight: 600;
    font-size: 15px;
    margin: 25px auto 0;
    box-shadow: 0 10px 30px rgba(74,105,173,0.3);
    cursor: pointer;
    transition: all 0.3s ease;
}

.edit-btn:hover {
    transform: translateY(-3px);
    box-shadow: 0 18px 40px rgba(74,105,173,0.4);
}

/* MODAL STYLES */
.modal-overlay {
    display: none;
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: rgba(0,0,0,0.6);
    backdrop-filter: blur(8px);
    z-index: 1000;
    align-items: center;
    justify-content: center;
    animation: fadeIn 0.3s ease;
}

.modal-overlay.show {
    display: flex;
}

@keyframes fadeIn {
    from { opacity: 0; }
    to { opacity: 1; }
}

.modal-content {
    background: rgba(255,255,255,0.98);
    border-radius: 24px;
    width: 100%;
    max-width: 600px;
    max-height: 90vh;
    overflow-y: auto;
    box-shadow: 0 25px 60px rgba(0,0,0,0.3);
    transform: scale(0.7);
    animation: modalSlideIn 0.3s cubic-bezier(0.4, 0, 0.2, 1) forwards;
    border: 1px solid rgba(255,255,255,0.2);
    backdrop-filter: blur(20px);
}

@keyframes modalSlideIn {
    to {
        transform: scale(1);
        opacity: 1;
    }
}

.modal-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 25px 30px 20px;
    border-bottom: 1px solid rgba(74,105,173,0.1);
}

.modal-title {
    margin: 0;
    font-size: 24px;
    font-weight: 600;
    color: #4a69ad;
    display: flex;
    align-items: center;
    gap: 12px;
}

.modal-close {
    background: none;
    border: none;
    font-size: 28px;
    color: #999;
    cursor: pointer;
    width: 40px;
    height: 40px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.3s ease;
}

.modal-close:hover {
    background: rgba(74,105,173,0.1);
    color: #4a69ad;
    transform: rotate(90deg);
}

.modal-body {
    padding: 30px;
}

.modal-body label {
    display: block;
    margin: 20px 0 8px;
    font-weight: 600;
    color: #333;
    font-size: 15px;
}

.modal-body input[type="text"],
.modal-body input[type="date"],
.modal-body input[type="email"] {
    width: 95%;
    padding: 14px 16px;
    border: 2px solid rgba(74,105,173,0.1);
    border-radius: 12px;
    font-size: 16px;
    transition: all 0.3s ease;
    background: rgba(255,255,255,0.8);
    backdrop-filter: blur(10px);
}

.modal-body input:focus {
    outline: none;
    border-color: #4a69ad;
    box-shadow: 0 0 0 3px rgba(74,105,173,0.1);
    transform: translateY(-1px);
}

.modal-actions {
    display: flex;
    gap: 15px;
    margin-top: 30px;
    justify-content: flex-end;
}

.btn-modal {
    padding: 14px 28px;
    border: none;
    border-radius: 12px;
    font-weight: 600;
    font-size: 15px;
    cursor: pointer;
    transition: all 0.3s ease;
    display: inline-flex;
    align-items: center;
    gap: 8px;
}

.btn-cancel {
    background: #f8f9fa;
    color: #6c757d;
    flex: 1;
}

.btn-cancel:hover {
    background: #e9ecef;
    transform: translateY(-2px);
}

.btn-confirm {
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    color: white;
    flex: 1;
    box-shadow: 0 8px 25px rgba(74,105,173,0.3);
}

.btn-confirm:hover {
    transform: translateY(-3px);
    box-shadow: 0 15px 35px rgba(74,105,173,0.4);
}

/* Responsive */
@media (max-width: 768px) {
    .modal-content {
        margin: 20px;
        width: calc(100% - 40px);
    }
    
    .modal-body {
        padding: 20px;
    }
}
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
        <a href="../user/index.jsp" class="active">🏠 Trang chủ</a>
        <a href="../user/quanlysach.jsp">📚 Danh sách sách có thể mượn</a>
        <a href="../user/borrow.jsp">📚 Mượn sách</a>
        <a href="../user/return.jsp">📖 Trả sách</a>
        <a href="../user/history.jsp">📜 Lịch sử</a>
    </div>

    <div class="main">
        <div class="user-info">
            <h2>Thông tin người dùng</h2>
            <table>
                <tr><th>Họ tên</th><td><%= fullName %></td></tr>
                <tr><th>Mã số thẻ: </th><td><%= numberID %></td></tr>
                <tr><th>Username</th><td><%= username %></td></tr>
                <tr><th>Ngày sinh</th><td><%= dob %></td></tr>
                <tr><th>Số điện thoại</th><td><%= phone %></td></tr>
                <tr><th>Email</th><td><%= email %></td></tr>
            </table>
            <!-- Nút cập nhật -->
            <button onclick="openEditModal()" class="edit-btn">
                 Cập nhật thông tin
            </button>
        </div>
    </div>
</div>

<!-- EDIT MODAL -->
<div id="editModal" class="modal-overlay">
    <div class="modal-content">
        <div class="modal-header">
            <h2 class="modal-title">✏️ Cập nhật thông tin cá nhân</h2>
            <button class="modal-close" onclick="closeEditModal()">×</button>
        </div>

        <div class="modal-body">
            <form id="editForm" action="<%=request.getContextPath()%>/EditUserServlet" method="post">
                <input type="hidden" name="username" value="<%= username %>">
                
                <label>Họ tên:</label>
                <input type="text" name="full_name" value="<%= fullName %>" required>

                <label>Ngày sinh:</label>
                <input type="date" name="dob" value="<%= dob != null ? dob : "" %>">

                <label>Số điện thoại:</label>
                <input type="text" name="phone" value="<%= phone %>">

                <label>Email:</label>
                <input type="email" name="email" value="<%= email %>">

                <div class="modal-actions">
                    <button type="button" class="btn-modal btn-cancel" onclick="closeEditModal()">
                        ❌ Hủy
                    </button>
                    <button type="submit" class="btn-modal btn-confirm">
                        ✅ Cập nhật thông tin
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    // Edit Modal Functions
    function openEditModal() {
        document.getElementById('editModal').classList.add('show');
        document.body.style.overflow = 'hidden';
    }

    function closeEditModal() {
        document.getElementById('editModal').classList.remove('show');
        document.body.style.overflow = 'auto';
    }

    // Đóng modal khi click overlay
    document.getElementById('editModal').addEventListener('click', function(e) {
        if(e.target.classList.contains('modal-overlay')) {
            closeEditModal();
        }
    });

    // Đóng bằng ESC
    document.addEventListener('keydown', function(e) {
        if(e.key === 'Escape') {
            closeEditModal();
        }
    });

    // Form validation
    document.getElementById('editForm').addEventListener('submit', function(e) {
        const fullName = document.querySelector('input[name="full_name"]').value.trim();
        if(!fullName) {
            e.preventDefault();
            alert('Vui lòng nhập họ tên!');
            return false;
        }
        if(!/^[0-9]{10,11}$/.test(document.querySelector('input[name="phone"]').value.replace(/\s/g, ''))) {
            e.preventDefault();
            alert('Vui lòng nhập số điện thoại hợp lệ (10-11 số)!');
            return false;
        }
    });
</script>

</body>
</html>