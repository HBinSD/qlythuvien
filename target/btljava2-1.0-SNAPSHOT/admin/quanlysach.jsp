<%@page import="java.sql.ResultSet"%>
<%@page import="java.sql.PreparedStatement"%>
<%@page import="java.sql.Connection"%>
<%@page import="model.ConnectionDB"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, model.Book, dao.BookDAO" %>

<%
    String username = (String) session.getAttribute("full_name");
    
    String searchTitle = request.getParameter("title");
    String searchAuthor = request.getParameter("author");
    String searchCategory = request.getParameter("category");
    String searchPublisher = request.getParameter("publisher");
    String searchYear = request.getParameter("year");

    BookDAO dao = new BookDAO();
    List<Book> booksList = dao.searchBooks(searchTitle, searchAuthor, searchCategory, searchPublisher, searchYear);

    // Lấy danh sách categories cho modal thêm sách
    List<String[]> categories = new ArrayList<>();
    try {
        Connection conn = ConnectionDB.getConnection();
        String sql = "SELECT code, name FROM categories ORDER BY name";
        PreparedStatement ps = conn.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();
        while(rs.next()) {
            categories.add(new String[]{rs.getString("code"), rs.getString("name")});
        }
        rs.close(); ps.close(); conn.close();
    } catch(Exception e) {
        e.printStackTrace();
    }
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
.search-section {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    gap: 20px;
    margin-bottom: 30px;
}

.search-form {
    flex: 1;
    background: rgba(255,255,255,0.9);
    backdrop-filter: blur(15px);
    padding:25px 30px;
    border-radius: 20px;
    box-shadow: 0 15px 35px rgba(0,0,0,0.1);
    border: 1px solid rgba(74,105,173,0.15);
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
    min-width: 140px;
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
    padding:12px 24px; 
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

.add-book-btn {
    background: linear-gradient(135deg, #27ae60, #2ecc71);
    color: white;
    padding: 25px 30px;
    text-decoration: none;
    border-radius: 20px;
    font-weight: 600;
    font-size: 16px;
    display: flex;
    align-items: center;
    gap: 12px;
    box-shadow: 0 15px 35px rgba(39,174,96,0.4);
    transition: all 0.3s ease;
    white-space: nowrap;
    border: none;
    cursor: pointer;
    flex-shrink: 0;
}

.add-book-btn:hover {
    transform: translateY(-5px);
    box-shadow: 0 25px 45px rgba(39,174,96,0.5);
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

/* ==================== MODAL STYLES (đồng bộ với modal độc giả) ==================== */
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
    width: 560px;                    /* ← Đã sửa thành 480px giống modal độc giả */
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
    padding: 12px 25px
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

.open-add-modal {
    background: linear-gradient(135deg, #27ae60, #2ecc71) !important;
    color: white !important;
    padding: 25px 30px !important;
    text-decoration: none !important;
    border-radius: 20px !important;
    font-weight: 600 !important;
    font-size: 16px !important;
    display: flex !important;
    align-items: center !important;
    gap: 12px !important;
    box-shadow: 0 15px 35px rgba(39,174,96,0.4) !important;
    transition: all 0.3s ease !important;
    white-space: nowrap !important;
    border: none !important;
    cursor: pointer !important;
    flex-shrink: 0 !important;
    margin-left: auto !important;
}

.open-add-modal:hover {
    transform: translateY(-5px) !important;
    box-shadow: 0 25px 45px rgba(39,174,96,0.5) !important;
}
.add-modal { z-index: 1001; } 
.edit-modal { z-index: 1000; }
</style>
</head>
<body>
<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="user" style="display:flex; align-items:center; gap:10px;">
        👤 <%= username %>
        <a href="<%=request.getContextPath()%>/LogoutServlet"
           style="background:#d9534f; color:white; padding:4px 8px; border-radius:4px; text-decoration:none;">
           Đăng xuất
        </a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="index.jsp" >🏠 Trang chủ</a>
        <a href="quanlysach.jsp" class="active">📊 Quản lý sách</a>
        <a href="manageReaders.jsp">👥 Quản lý độc giả</a>
        <a href="#">📈 Thống kê</a>
    </div>

    <div class="main">
        <div class="search-section">
            <div class="search-form">
                <form method="get" action="quanlysach.jsp" class="search-left">
                    <input type="text" name="title" placeholder="Tên sách" value="<%= request.getParameter("title") != null ? request.getParameter("title") : "" %>">
                    <input type="text" name="author" placeholder="Tác giả" value="<%= request.getParameter("author") != null ? request.getParameter("author") : "" %>">
                    <select name="category">
                        <option value="">Lĩnh vực</option>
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
                        <option value="">Nhà XB</option>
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
                        <option value="">Năm XB</option>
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

                    <button type="submit">🔍 Tìm kiếm</button>
                </form>
            </div>
            
            <button onclick="openAddBookModal()" class="open-add-modal">
                ➕ Thêm sách mới
            </button>
        </div>
        
        <table>
            <thead>
                <tr>
                    <th>STT</th>
                    <th>Mã sách</th>
                    <th>Tên sách</th>
                    <th>Thể loại</th>
                    <th>Tác giả</th>
                    <th>Năm XB</th>
                    <th>Nhà XB</th>
                    <th>Số lượng</th>
                    <th>Hành động</th>
                </tr>
            </thead>
            <tbody>
            <%
                if(booksList != null && !booksList.isEmpty()){
                    int stt = 1;
                    for(Book b : booksList){
            %>
                <tr>
                    <td><%= stt++    %></td>
                    <td><%= b.getCode() %></td>
                    <td><%= b.getTitle() %></td>
                    <td><%= b.getCategories() %></td>
                    <td><%= b.getAuthor() %></td>
                    <td><%= b.getYear() %></td>         
                    <td><%= b.getPublisher() %></td>
                    <td><%= b.getQuantity() %></td>
                    <td>
                        <button onclick="openEditBookModal('<%= b.getCode() %>', 
                            '<%= b.getTitle().replace("'", "\\'") %>', 
                            '<%= b.getAuthor().replace("'", "\\'") %>', 
                            '<%= b.getCategories() %>', 
                            '<%= b.getYear() %>', 
                            '<%= b.getPublisher().replace("'", "\\'") %>', 
                            '<%= b.getQuantity() %>')" 
                            style="padding:8px 16px; background: linear-gradient(135deg, #f39c12, #e67e22); color:white; border:none; border-radius:10px; font-weight:600; cursor:pointer; transition:all 0.3s;">
                            ✏️ Sửa
                        </button>
                    </td>
                </tr>
            <%
                    }
                } else {
            %>
                <tr><td colspan="9">📚 Chưa có sách nào phù hợp với tiêu chí tìm kiếm</td></tr>
            <%
                }
            %>
            </tbody>
        </table>
            
           <!-- ==================== MODAL SỬA SÁCH ==================== -->
            <div id="editBookModal" class="modal">
                <div class="modal-content">
                    <div class="modal-header">
                        <h3>✏️ Sửa thông tin sách</h3>
                        <span class="close-btn" onclick="closeEditBookModal()">×</span>
                    </div>

                    <form action="<%=request.getContextPath()%>/EditBookServlet" method="post">
                        <input type="hidden" id="modal_book_code" name="code">

                        <div class="form-group">
                            <label>Mã sách</label>
                            <input type="text" id="modal_display_code" readonly>
                        </div>

                        <div class="form-group">
                            <label>Tên sách <span class="required">*</span></label>
                            <input type="text" id="modal_title" name="title" required>
                        </div>

                        <div class="form-group">
                            <label>Tác giả <span class="required">*</span></label>
                            <input type="text" id="modal_author" name="author" required>
                        </div>

                        <div class="form-group">
                            <label>Thể loại <span class="required">*</span></label>
                            <select id="modal_category" name="category" required>
                                <%
                                    try {
                                        conn = ConnectionDB.getConnection();
                                        String sql = "SELECT code, name FROM categories";
                                        PreparedStatement ps = conn.prepareStatement(sql);
                                        ResultSet rs = ps.executeQuery();
                                        while(rs.next()) {
                                %>
                                    <option value="<%= rs.getString("code") %>"><%= rs.getString("name") %></option>
                                <% 
                                        }
                                        rs.close(); ps.close(); conn.close();
                                    } catch(Exception e) { e.printStackTrace(); }
                                %>
                            </select>
                        </div>

                        <div class="form-group">
                            <label>Năm xuất bản <span class="required">*</span></label>
                            <input type="number" id="modal_year" name="year" min="1800" max="2100" required>
                        </div>

                        <div class="form-group">
                            <label>Nhà xuất bản <span class="required">*</span></label>
                            <input type="text" id="modal_publisher" name="publisher" required>
                        </div>

                        <div class="form-group">
                            <label>Số lượng <span class="required">*</span></label>
                            <input type="number" id="modal_quantity" name="quantity" min="0" required>
                        </div>

                        <div class="modal-footer">
                            <button type="button" class="btn-cancel" onclick="closeEditBookModal()">Hủy</button>
                            <button type="submit" class="btn-save">✅ Cập nhật sách</button>
                        </div>
                    </form>
                </div>
            </div>
            
<!--            MODAL thêm-->
            <div id="addBookModal" class="modal add-modal">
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
                        <input type="number" name="year" min="1800" max="2100" required>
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
</body>
    <script>
    // Modal Sửa Sách (GIỮ NGUYÊN)
    function openEditBookModal(code, title, author, category, year, publisher, quantity) {
        document.getElementById('modal_book_code').value = code;
        document.getElementById('modal_display_code').value = code;
        document.getElementById('modal_title').value = title;
        document.getElementById('modal_author').value = author;
        document.getElementById('modal_category').value = category;
        document.getElementById('modal_year').value = year;
        document.getElementById('modal_publisher').value = publisher;
        document.getElementById('modal_quantity').value = quantity;
        document.getElementById('editBookModal').style.display = 'block';
    }

    function closeEditBookModal() {
        document.getElementById('editBookModal').style.display = 'none';
    }

    // ✅ MỚI: Modal Thêm Sách
    function openAddBookModal() {
        document.getElementById('addBookModal').style.display = 'block';
        document.getElementById('addBookForm').reset();
    }

    function closeAddBookModal() {
        document.getElementById('addBookModal').style.display = 'none';
    }

    // Đóng cả 2 modal khi click ngoài (ưu tiên modal thêm vì z-index cao hơn)
    window.onclick = function(event) {
        const addModal = document.getElementById('addBookModal');
        const editModal = document.getElementById('editBookModal');
        
        if (event.target === addModal) {
            closeAddBookModal();
        } else if (event.target === editModal) {
            closeEditBookModal();
        }
    }
    </script>
</html>