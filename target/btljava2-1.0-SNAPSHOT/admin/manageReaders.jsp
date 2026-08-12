<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.UserDAO, model.User, java.util.List" %>
<%
    String role = (String) session.getAttribute("role");
    if(role == null || !"admin".equals(role)){
        response.sendRedirect("../login.jsp");
        return;
    }
    String adminName = (String) session.getAttribute("full_name");

    UserDAO dao = new UserDAO();
    List<User> usersList = dao.getAllUsers();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Quản lý độc giả</title>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header {
    height: 60px; background:#4a69ad; color:white; display:flex;
    justify-content: space-between; align-items:center; padding:0 20px;
}
.header .user { background:#d3d6db; color:#333; padding:5px 10px; border-radius:5px; }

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

.sidebar a span { position: relative; z-index: 2; transition: all 0.3s ease; }

.sidebar a.active, .sidebar a:hover { 
    background: rgba(255,255,255,0.15);
    transform: translateX(8px) scale(1.02);
    box-shadow: 0 8px 25px rgba(0,0,0,0.2);
}

.sidebar a.active::before, .sidebar a:hover::before { width: 100%; }
.sidebar a.active::after, .sidebar a:hover::after {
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
    background: rgba(255,255,255,0.95);
    border-radius: 20px;
    box-shadow: 0 20px 40px rgba(0,0,0,0.1);
    border: 1px solid rgba(255,255,255,0.2);
    backdrop-filter: blur(15px);
    position: relative;
    overflow: hidden;
}

.main h2 {
    color: #4a69ad;
    font-size: 26px;
    font-weight: 600;
    margin-bottom: 25px;
    text-align: center;
    position: relative;
}

.main h2::after {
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

/* ACTION SECTION */
.action-section {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 30px;
    gap: 20px;
}

.btn-add {
    background: linear-gradient(135deg, #27ae60, #2ecc71);
    color: white;
    padding: 16px 28px;
    text-decoration: none;
    border-radius: 16px;
    font-weight: 600;
    font-size: 15px;
    display: flex;
    align-items: center;
    gap: 10px;
    box-shadow: 0 10px 30px rgba(39,174,96,0.3);
    transition: all 0.3s ease;
}

.btn-add:hover {
    transform: translateY(-3px);
    box-shadow: 0 18px 40px rgba(39,174,96,0.4);
}

/* TABLE */
.users-table { 
    width:100%; 
    border-collapse:collapse; 
    background: rgba(255,255,255,0.8);
    border-radius: 16px;
    overflow: hidden;
    box-shadow: 0 15px 35px rgba(0,0,0,0.08);
    border: 1px solid rgba(74,105,173,0.1);
}

.users-table th { 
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
}

.users-table td { 
    padding:16px 16px; 
    text-align:center; 
    border-bottom: 1px solid rgba(74,105,173,0.08);
    font-weight: 500;
    font-size: 14px;
    transition: all 0.25s ease;
}

.users-table tr:nth-child(even){ 
    background:rgba(74,105,173,0.02); 
}

.users-table tr:hover td {
    background: rgba(74,105,173,0.08);
    transform: translateX(5px);
}

/* BORROWED ROW */
.borrowed-details {
    background: rgba(248, 249, 250, 0.9);
    display: none;
    animation: slideDown 0.4s cubic-bezier(0.4, 0, 0.2, 1);
    border-radius: 12px;
    overflow: hidden;
    margin: 8px 0;
    box-shadow: 0 8px 25px rgba(0,0,0,0.1);
}

@keyframes slideDown {
    from { opacity: 0; max-height: 0; }
    to { opacity: 1; max-height: 400px; }
}

.borrowed-header {
    background: linear-gradient(135deg, #5dade2, #3498db);
    color: white;
    padding: 16px 20px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    font-weight: 600;
    font-size: 14px;
}

.borrowed-table { 
    width:100%; 
    border-collapse:collapse; 
    font-size:13px;
}
.borrowed-table th, .borrowed-table td { 
    border:1px solid rgba(74,105,173,0.2); 
    padding:10px 12px; 
    text-align:center; 
}
.borrowed-table th { 
    background:#3498db; 
    color:white; 
}
.borrowed-table tr:hover { background:rgba(52,152,219,0.1); }

/* ==================== SEARCH SECTION ==================== */
.search-section {
    margin-bottom: 25px;
}

.search-box {
    position: relative;
    max-width: 520px;
    margin: 0 auto;
}

.search-box input {
    width: 100%;
    padding: 16px 20px 16px 55px;
    border: 2px solid #e0e0e0;
    border-radius: 50px;
    font-size: 16px;
    background: white;
    box-shadow: 0 8px 25px rgba(0,0,0,0.08);
    transition: all 0.3s ease;
}

.search-box input:focus {
    outline: none;
    border-color: #4a69ad;
    box-shadow: 0 0 0 5px rgba(74, 105, 173, 0.15);
}

.search-icon {
    position: absolute;
    left: 22px;
    top: 50%;
    transform: translateY(-50%);
    font-size: 22px;
    color: #4a69ad;
    pointer-events: none;
}

/* Hiệu ứng khi có nội dung tìm kiếm */
.search-box input:not(:placeholder-shown) {
    border-color: #4a69ad;
}

/* BUTTONS */
.btn-edit {
    padding:8px 16px;
    background: linear-gradient(135deg, #f39c12, #e67e22);
    color:white;
    border:none;
    border-radius: 10px;
    text-decoration:none;
    font-weight: 600;
    font-size: 13px;
    transition: all 0.3s ease;
    display: inline-flex;
    align-items: center;
    gap: 6px;
}

.btn-delete {
    padding:8px 16px;
    background: linear-gradient(135deg, #e74c3c, #c0392b);
    color:white;
    border:none;
    border-radius: 10px;
    text-decoration:none;
    font-weight: 600;
    font-size: 13px;
    transition: all 0.3s ease;
    display: inline-flex;
    align-items: center;
    gap: 6px;
    margin-left: 8px;
}

.btn-edit:hover, .btn-delete:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(0,0,0,0.2);
}

.no-data {
    text-align: center;
    color: #6c757d;
    font-style: italic;
    padding: 60px 20px;
    background: linear-gradient(135deg, #f8f9ff, #e8f0fe);
    border-radius: 16px;
    border: 2px dashed rgba(74,105,173,0.2);
}

/* Responsive */
@media (max-width: 768px) {
    .action-section {
        flex-direction: column;
        gap: 15px;
        align-items: stretch;
    }
    
    .users-table {
        font-size: 12px;
    }
    
    .users-table th, .users-table td {
        padding: 12px 8px;
    }
}
/* ==================== MODAL STYLES ==================== */
.modal {
    display: none;
    position: fixed;
    z-index: 1000;
    left: 0;
    top: 0;
    width: 100%;
    height: 100%;
    background-color: rgba(0, 0, 0, 0.6);
    backdrop-filter: blur(8px);
    animation: fadeIn 0.3s ease;
}

.modal-content {
    background: white;
    margin: 5% auto;
    padding: 0;
    width: 480px;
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
    padding: 20px 25px;
}

.form-group label {
    display: block;
    margin-bottom: 6px;
    font-weight: 600;
    color: #333;
    font-size: 14px;
}

.form-group input {
    width: 100%;
    padding: 12px 14px;
    border: 2px solid #e0e0e0;
    border-radius: 12px;
    font-size: 15px;
    transition: all 0.3s ease;
    box-sizing: border-box;
}

.form-group input:focus {
    outline: none;
    border-color: #4a69ad;
    box-shadow: 0 0 0 4px rgba(74, 105, 173, 0.15);
}

.form-group input[readonly] {
    background: #f8f9fa;
    color: #666;
    cursor: not-allowed;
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

/* Animation */
@keyframes fadeIn {
    from { opacity: 0; }
    to { opacity: 1; }
}
</style>
</head>
<body>

<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="user" style="display:flex; align-items:center; gap:10px;">
        👤 <%= adminName %> 
        <a href="<%=request.getContextPath()%>/LogoutServlet"
           style="background:#d9534f; color:white; padding:4px 8px; border-radius:4px; text-decoration:none;">
           Đăng xuất
        </a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="../admin/index.jsp">🏠 Trang chủ</a>
        <a href="quanlysach.jsp">📚 Quản lý sách</a>
        <a href="manageReaders.jsp" class="active">👥 Quản lý độc giả</a>
        <a href="statistics.jsp">📈 Thống kê</a>
    </div>

        <div class="main">
        <h2>👥 Danh sách độc giả</h2>

        <!-- Phần tìm kiếm -->
        <div class="search-section">
            <div class="search-box">
                <input type="text" id="searchInput" 
                       placeholder="Tìm kiếm theo mã thẻ" 
                       onkeyup="searchUsers()">
                <span class="search-icon">⌕</span>
            </div>
        </div>

        <div class="action-section">
            <div></div> <!-- Spacer -->
            <button onclick="openAddModal()" class="btn-add">
                ➕ Thêm độc giả mới
            </button>
        </div>
        
        <% if(usersList != null && !usersList.isEmpty()) { %>
        <table class="users-table">
            <thead>
                <tr>
                    <th>Username</th>
                    <th>Họ tên</th>
                    <th>Mã thẻ</th>
                    <th>Ngày sinh</th>
                    <th>Điện thoại</th>
                    <th>Email</th>
                    <th>Đang mượn</th>
                    <th>Hành động</th>
                </tr>
            </thead>
            <tbody>
            <% for(User u : usersList) {
                List<String[]> borrowedBooks = dao.getBorrowedBooks(u.getCardNumber());
                boolean hasBorrowed = borrowedBooks != null && !borrowedBooks.isEmpty();
            %>
                <tr onclick="toggleBorrowed('<%= u.getCardNumber() %>')" style="cursor:pointer;">
                    <td><%= u.getUsername() %></td>
                    <td><%= u.getFullName() %></td>
                    <td><strong><%= u.getCardNumber() %></strong></td>
                    <td><%= u.getDob() != null ? u.getDob() : "-" %></td>
                    <td><%= u.getPhone() != null ? u.getPhone() : "-" %></td>
                    <td><%= u.getEmail() != null ? u.getEmail() : "-" %></td>
                    <td>
                        <span style="background:rgba(74,105,173,0.1); padding:4px 10px; border-radius:8px; color:#4a69ad; font-weight:600;">
                            <%= u.getBorrowedCount() %> sách
                        </span>
                    </td>
                    <td>
                        <button onclick="openEditModal('<%= u.getCardNumber() %>',
                            '<%= u.getUsername() %>',
                            '<%= u.getFullName() != null ? u.getFullName().replace("'", "\\'") : "" %>',
                            '<%= u.getDob() != null ? u.getDob() : "" %>',
                            '<%= u.getPhone() != null ? u.getPhone() : "" %>',
                            '<%= u.getEmail() != null ? u.getEmail() : "" %>')"
                            class="btn-edit">
                            ✏️ Sửa
                        </button>
                        <a href="<%=request.getContextPath()%>/DeleteUserServlet?username=<%=java.net.URLEncoder.encode(u.getUsername(), "UTF-8")%>&card_number=<%=java.net.URLEncoder.encode(u.getCardNumber(), "UTF-8")%>"
                            class="btn-delete"
                            onclick="event.stopPropagation(); return confirmDelete('<%=u.getCardNumber()%>', <%=u.getBorrowedCount()%>);">
                            🗑️ Xóa
                         </a>
                    </td>
                </tr>
                <% if(hasBorrowed) { %>
                <tr class="borrowed-details" id="borrowed-<%= u.getCardNumber() %>">
                    <td colspan="8" style="padding:0; border:0;">
                        <div class="borrowed-header">
                            📚 Sách đang mượn
                            <button onclick="toggleBorrowed('<%= u.getCardNumber() %>')" style="background:rgba(255,255,255,0.2); border:none; color:white; padding:6px 12px; border-radius:6px; cursor:pointer;">▲ Thu gọn</button>
                        </div>
                        <table class="borrowed-table">
                            <thead>
                                <tr>
                                    <th>Mã sách</th>
                                    <th>Tiêu đề</th>
                                    <th>Ngày mượn</th>
                                    <th>Hạn trả</th>
                                </tr>
                            </thead>
                            <tbody>
                            <% for(String[] b : borrowedBooks) { %>
                                <tr>
                                    <td><strong><%= b[0] %></strong></td>
                                    <td><%= b[1] %></td>
                                    <td><%= b[2] %></td>
                                    <td style="color: <%= (b[3].compareTo(new java.util.Date().toString()) < 0) ? "#e74c3c" : "#27ae60" %>;"><%= b[3] %></td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </td>
                </tr>
                <% } %>
            <% } %>
            </tbody>
        </table>
        <% } else { %>
        <div class="no-data">
            <div style="font-size:48px; margin-bottom:20px;">👥</div>
            <h3>Chưa có độc giả nào</h3>
            <p>Bấm <strong>"Thêm độc giả mới"</strong> để bắt đầu quản lý</p>
        </div>
        <% } %>
    </div>   <!-- Kết thúc .main -->

    <!-- ==================== MODALS (Đưa ra ngoài .main) ==================== -->
    
    <!-- Modal Sửa Độc Giả -->
    <div id="editModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>✏️ Sửa thông tin độc giả</h3>
                <span class="close-btn" onclick="closeEditModal()">×</span>
            </div>
            <form id="editForm" action="<%=request.getContextPath()%>/EditUserServlet" method="post">
                <input type="hidden" id="modal_username" name="username">
                <div class="form-group">
                    <label>Mã thẻ</label>
                    <input type="text" id="modal_card_number" name="card_number" readonly>
                </div>
                <div class="form-group">
                    <label>Họ và tên <span class="required">*</span></label>
                    <input type="text" id="modal_full_name" name="full_name" required>
                </div>
                <div class="form-group">
                    <label>Ngày sinh</label>
                    <input type="date" id="modal_dob" name="dob">
                </div>
                <div class="form-group">
                    <label>Số điện thoại</label>
                    <input type="text" id="modal_phone" name="phone" placeholder="0123456789">
                </div>
                <div class="form-group">
                    <label>Email</label>
                    <input type="email" id="modal_email" name="email">
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-cancel" onclick="closeEditModal()">Hủy</button>
                    <button type="submit" class="btn-save">Cập nhật thông tin</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Modal Thêm Độc Giả Mới -->
    <div id="addModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>➕ Thêm độc giả mới</h3>
                <span class="close-btn" onclick="closeAddModal()">×</span>
            </div>
            <form id="addForm" action="<%=request.getContextPath()%>/AddUserServlet" method="post">
                <div class="form-group">
                    <label>Username <span class="required">*</span></label>
                    <input type="text" id="add_username" name="username" required placeholder="Tên đăng nhập">
                </div>
                <div class="form-group">
                    <label>Họ và tên <span class="required">*</span></label>
                    <input type="text" id="add_full_name" name="full_name" required placeholder="Nhập họ tên đầy đủ">
                </div>
                <div class="form-group">
                    <label>Ngày sinh</label>
                    <input type="date" id="add_dob" name="dob">
                </div>
                <div class="form-group">
                    <label>Email</label>
                    <input type="email" id="add_email" name="email" placeholder="example@gmail.com">
                </div>
                <div class="form-group">
                    <label>Số điện thoại</label>
                    <input type="text" id="add_phone" name="phone" placeholder="0123456789">
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-cancel" onclick="closeAddModal()">Hủy</button>
                    <button type="submit" class="btn-save">✅ Thêm độc giả</button>
                </div>
            </form>
        </div>
    </div>
</div> 
</div>
    
    

<script>
function toggleBorrowed(cardNumber) {
    var row = document.getElementById("borrowed-" + cardNumber);
    if (row.style.display === "none" || row.style.display === "") {
        row.style.display = "table-row";
    } else {
        row.style.display = "none";
    }
}

function confirmDelete(card_number, borrowedCount) {
    if (borrowedCount > 0) {
        return confirm("⚠️ Người dùng đang mượn " + borrowedCount + " cuốn sách!\n\nBạn có chắc muốn xóa?");
    }
    return confirm("🗑️ Xóa độc giả này?");
}

// ==================== MODAL SỬA ====================
function openEditModal(cardNumber, username, fullName, dob, phone, email) {
    document.getElementById('modal_username').value = username;
    document.getElementById('modal_card_number').value = cardNumber;
    document.getElementById('modal_full_name').value = fullName;
    document.getElementById('modal_dob').value = dob;
    document.getElementById('modal_phone').value = phone;
    document.getElementById('modal_email').value = email;
    
    document.getElementById('editModal').style.display = 'block';
}

function closeEditModal() {
    document.getElementById('editModal').style.display = 'none';
}

// ==================== MODAL THÊM MỚI ====================
function openAddModal() {
    // Reset form khi mở modal thêm mới
    document.getElementById('addForm').reset();
    document.getElementById('addModal').style.display = 'block';
}

function closeAddModal() {
    document.getElementById('addModal').style.display = 'none';
}

// Đóng modal khi click ra ngoài
window.onclick = function(event) {
    const editModal = document.getElementById('editModal');
    const addModal = document.getElementById('addModal');
    
    if (event.target === editModal) {
        closeEditModal();
    }
    if (event.target === addModal) {
        closeAddModal();
    }
};

// ==================== TÌM KIẾM ĐỘC GIẢ ====================
function searchUsers() {
    const input = document.getElementById('searchInput').value.toLowerCase().trim();
    const rows = document.querySelectorAll('.users-table tbody tr:not(.borrowed-details)');
    
    rows.forEach(row => {
        if (row.classList.contains('borrowed-details')) return;
        
        const username = row.cells[0] ? row.cells[0].textContent.toLowerCase() : '';
        const fullName = row.cells[1] ? row.cells[1].textContent.toLowerCase() : '';
        const cardNumber = row.cells[2] ? row.cells[2].textContent.toLowerCase() : '';
        const phone = row.cells[4] ? row.cells[4].textContent.toLowerCase() : '';
        const email = row.cells[5] ? row.cells[5].textContent.toLowerCase() : '';
        
        const match = username.includes(input) || 
                      fullName.includes(input) || 
                      cardNumber.includes(input) || 
                      phone.includes(input) || 
                      email.includes(input);
        
        row.style.display = match ? '' : 'none';
        
        // Ẩn cả dòng chi tiết sách đang mượn nếu dòng chính bị ẩn
        const cardNumberMatch = row.cells[2] ? row.cells[2].textContent.trim() : '';
        if (cardNumberMatch) {
            const borrowedRow = document.getElementById('borrowed-' + cardNumberMatch);
            if (borrowedRow) {
                borrowedRow.style.display = match ? '' : 'none';
            }
        }
    });
    
    // Kiểm tra nếu không có kết quả nào
    checkNoResults();
}

function checkNoResults() {
    const visibleRows = Array.from(document.querySelectorAll('.users-table tbody tr:not(.borrowed-details)'))
                            .filter(row => row.style.display !== 'none');
    
    const noDataDiv = document.querySelector('.no-data');
    if (noDataDiv) {
        noDataDiv.style.display = visibleRows.length === 0 ? 'block' : 'none';
    }
}

// Thêm vào window.onload để reset khi cần
window.onload = function() {
    // Reset search khi load lại trang
    const searchInput = document.getElementById('searchInput');
    if (searchInput) searchInput.value = '';
};
</script>

</body>
</html>