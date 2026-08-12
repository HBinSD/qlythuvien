<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="model.ConnectionDB" %>
<%
    String role = (String) session.getAttribute("role");
    if(role == null || !"admin".equals(role)) {
        response.sendRedirect("../login.jsp");
        return;
    }
    String fullName = (String) session.getAttribute("full_name");

    // Lấy danh sách thể loại
    List<String[]> categories = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT code, name FROM categories ORDER BY name";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            categories.add(new String[]{rs.getString("code"), rs.getString("name")});
        }
        rs.close(); ps.close(); conn.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Thêm sách mới</title>
<style>
body { 
    margin:0; 
    font-family: Arial; 
    background:#f0f2f5; 
    min-height: 100vh;
}
.header {
    height: 60px; 
    background:#4a69ad; 
    color:white; 
    display:flex;
    justify-content: space-between; 
    align-items:center; 
    padding:0 20px;
}
.header .user { 
    background:#d3d6db; 
    color:#333; 
    padding:5px 10px; 
    border-radius:5px; 
    display:flex; 
    align-items:center; 
    gap:10px;
}

.container { 
    display:flex; 
    min-height: calc(100vh - 60px); 
}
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

.back-btn {
    background: linear-gradient(135deg, #95a5a6, #7f8c8d);
    color: white;
    padding: 18px 30px;
    text-decoration: none;
    border-radius: 16px;
    font-weight: 600;
    font-size: 15px;
    display: inline-flex;
    align-items: center;
    gap: 10px;
    box-shadow: 0 10px 30px rgba(149,165,166,0.4);
    transition: all 0.3s ease;
    margin-bottom: 30px;
    border: none;
    cursor: pointer;
}

.back-btn:hover {
    transform: translateY(-3px);
    box-shadow: 0 15px 40px rgba(149,165,166,0.5);
}

/* ==================== MODAL STYLES (GIỐNG HỆT MODAL EDIT BOOK) ==================== */
.modal {
    display: none;
    position: fixed;
    z-index: 1000;
    left: 0;
    top: 0;
    width: 100%;
    height: 100%;
    background-color: rgba(0, 0, 0, 0.65);
    backdrop-filter: blur(8px);
}

.modal-content {
    background: white;
    margin: 3% auto;
    padding: 0;
    width: 560px;
    border-radius: 20px;
    box-shadow: 0 25px 60px rgba(0, 0, 0, 0.25);
    overflow: hidden;
    animation: modalPop 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
}

@keyframes modalPop {
    from { transform: scale(0.7) translateY(50px); opacity: 0; }
    to { transform: scale(1) translateY(0); opacity: 1; }
}

.modal-header {
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    color: white;
    padding: 20px 25px;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.modal-header h3 {
    margin: 0;
    font-size: 20px;
}

.close-btn {
    font-size: 28px;
    font-weight: bold;
    cursor: pointer;
    line-height: 1;
    opacity: 0.9;
}

.close-btn:hover {
    opacity: 1;
    transform: scale(1.2);
}

.form-group {
    padding: 12px 25px;
}

.form-group label {
    display: block;
    margin-bottom: 6px;
    font-weight: 600;
    color: #333;
    font-size: 14px;
}

.form-group input,
.form-group select {
    width: 100%;
    padding: 12px 14px;
    border: 2px solid #e0e0e0;
    border-radius: 12px;
    font-size: 15px;
    transition: all 0.3s ease;
    box-sizing: border-box;
}

.form-group input:focus,
.form-group select:focus {
    outline: none;
    border-color: #4a69ad;
    box-shadow: 0 0 0 4px rgba(74, 105, 173, 0.15);
}

.required {
    color: #e74c3c;
}

.modal-footer {
    padding: 20px 25px;
    background: #f8f9fa;
    display: flex;
    gap: 12px;
    justify-content: flex-end;
    border-top: 1px solid #eee;
}

.btn-cancel, .btn-save {
    padding: 12px 28px;
    border: none;
    border-radius: 12px;
    font-weight: 600;
    font-size: 15px;
    cursor: pointer;
    transition: all 0.3s ease;
}

.btn-cancel {
    background: #bdc3c7;
    color: #333;
}

.btn-cancel:hover {
    background: #a8b0b7;
    transform: translateY(-2px);
}

.btn-save {
    background: linear-gradient(135deg, #27ae60, #2ecc71);
    color: white;
    box-shadow: 0 8px 20px rgba(39, 174, 96, 0.3);
}

.btn-save:hover {
    transform: translateY(-3px);
    box-shadow: 0 12px 25px rgba(39, 174, 96, 0.4);
}
</style>
</head>
<body>
<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="user">
        👤 <%= fullName %>
        <a href="<%=request.getContextPath()%>/LogoutServlet"
           style="background:#d9534f; color:white; padding:4px 8px; border-radius:4px; text-decoration:none;">
           Đăng xuất
        </a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="index.jsp">🏠 Trang chủ</a>
        <a href="quanlysach.jsp" class="active">📊 Quản lý sách</a>
        <a href="manageReaders.jsp">👥 Quản lý độc giả</a>
        <a href="#">📈 Thống kê</a>
    </div>

    <div class="main">
        <a href="quanlysach.jsp" class="back-btn">
            ← Quay lại danh sách sách
        </a>

        <!-- ==================== MODAL THÊM SÁCH (GIỐNG HỆT MODAL EDIT) ==================== -->
        <div id="addBookModal" class="modal">
            <div class="modal-content">
                <div class="modal-header">
                    <h3>➕ Thêm sách mới</h3>
                    <span class="close-btn" onclick="closeAddBookModal()">×</span>
                </div>

                <form action="<%=request.getContextPath()%>/AddBookServlet" method="post" id="addBookForm">
                    <div class="form-group">
                        <label>Tên sách <span class="required">*</span></label>
                        <input type="text" name="title" required>
                    </div>

                    <div class="form-group">
                        <label>Tác giả <span class="required">*</span></label>
                        <input type="text" name="author" required>
                    </div>

                    <div class="form-group">
                        <label>Thể loại <span class="required">*</span></label>
                        <select name="category" required>
                            <option value="">Chọn thể loại</option>
                            <% for(String[] c : categories){ %>
                                <option value="<%= c[0] %>"><%= c[1] %></option>
                            <% } %>
                        </select>
                    </div>

                    <div class="form-group">
                        <label>Năm xuất bản <span class="required">*</span></label>
                        <input type="number" name="year" min="1900" max="2100" required>
                    </div>

                    <div class="form-group">
                        <label>Nhà xuất bản <span class="required">*</span></label>
                        <input type="text" name="publisher" required>
                    </div>

                    <div class="form-group">
                        <label>Số lượng <span class="required">*</span></label>
                        <input type="number" name="quantity" min="1" value="1" required>
                    </div>

                    <div class="modal-footer">
                        <button type="button" class="btn-cancel" onclick="closeAddBookModal()">Hủy</button>
                        <button type="submit" class="btn-save">✅ Thêm sách</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
    // Tự động mở modal khi vào trang
    window.onload = function() {
        document.getElementById('addBookModal').style.display = 'block';
    }

    function closeAddBookModal() {
        document.getElementById('addBookModal').style.display = 'none';
        // Reset form
        document.getElementById('addBookForm').reset();
        // Quay lại trang danh sách
        window.location.href = 'quanlysach.jsp';
    }

    // Đóng modal khi click ngoài
    window.onclick = function(event) {
        const modal = document.getElementById('addBookModal');
        if (event.target === modal) {
            closeAddBookModal();
        }
    }
</script>
</body>
</html>