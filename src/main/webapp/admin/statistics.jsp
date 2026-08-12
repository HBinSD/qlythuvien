<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.StatisticsDAO, java.util.*" %>
<%
    // Kiểm tra session role
    String role = (String) session.getAttribute("role");
    if(role == null){
        response.sendRedirect("../login.jsp");
        return;
    }

    String username = (String) session.getAttribute("full_name");

    // Lấy dữ liệu thống kê
    StatisticsDAO statsDAO = new StatisticsDAO();
    int totalBooks = statsDAO.getTotalBooks();
    int totalReaders = statsDAO.getTotalReaders();
    int borrowedBooks = statsDAO.getBooksBorrowed();
    int lateBooks = statsDAO.getLateBooks();
    int[] monthlyBorrow = statsDAO.getMonthlyBorrow();
    List<Object[]> topBooks = statsDAO.getTopBooks();
    Map<String,Integer> booksByCategory = statsDAO.getBooksByCategory();
    Map<String,Integer> onTimeLate = statsDAO.getOnTimeLateBooks();
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Thống kê nâng cao - Thư viện</title>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
body { margin:0; font-family: Arial; background:#f0f2f5; }
.header {
    height:60px; background:#4a69ad; color:white; display:flex;
    justify-content: space-between; align-items:center; padding:0 20px;
}
.header .user { background:#d3d6db; color:#333; padding:5px 10px; border-radius:5px; }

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

.main { flex:1; padding:20px; }
.cards { display:flex; gap:20px; margin-bottom:20px; }
.card { 
    flex:1; 
    background:white; 
    padding:20px; 
    border-radius:12px;
    display:flex; 
    flex-direction:column; 
    align-items:center; 
    gap:10px; 
    box-shadow:0 4px 15px rgba(0,0,0,0.08);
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
    background: linear-gradient(90deg, #4a69ad, #5dade2);
}
.card:hover {
    transform: translateY(-5px);
    box-shadow: 0 10px 30px rgba(0,0,0,0.15);
}

.chart-container {
    background:white; 
    padding:50px; 
    border-radius:12px; 
    box-shadow:0 4px 15px rgba(0,0,0,0.08);
    height:350px; 
    margin-top:25px;
    position: relative;
}
.chart-container h3 {
    margin: 0 0 20px 0;
    color: #333;
    font-size: 18px;
    font-weight: 600;
}

.top-books {
    background:white; 
    padding:25px; 
    border-radius:12px; 
    box-shadow:0 4px 15px rgba(0,0,0,0.08);
    margin-top:25px;
}
.top-books h3 {
    margin: 0 0 20px 0;
    color: #333;
    font-size: 18px;
    font-weight: 600;
}
.top-books table { 
    width:100%; 
    border-collapse: collapse; 
    font-size: 14px;
}
.top-books th, .top-books td { 
    padding:12px 15px; 
    text-align:left; 
    border-bottom: 1px solid #eee;
}
.top-books th { 
    background: linear-gradient(135deg, #4a69ad, #5dade2);
    color:white; 
    font-weight: 600;
}
.top-books tr:hover {
    background: #f8f9ff;
}
</style>
</head>
<body>

<div class="header">
    <div>HỆ THỐNG QUẢN LÝ THƯ VIỆN</div>
    <div class="user" style="display:flex; align-items:center; gap:10px;">
        👤 <%= username %>
        <a href="<%=request.getContextPath()%>/LogoutServlet" 
           style="background:#d9534f; color:white; padding:6px 12px; border-radius:6px; text-decoration:none; font-size:14px;">
           Đăng xuất
        </a>
    </div>
</div>

<div class="container">
    <div class="sidebar">
        <a href="index.jsp">🏠 Trang chủ</a>
        <a href="quanlysach.jsp">📊 Quản lý sách</a>
        <a href="manageReaders.jsp">👥 Quản lý độc giả</a>
        <a href="statistics.jsp" class="active">📈 Thống kê</a>
    </div>

    <div class="main">
        <div class="cards">
            <div class="card">
                📚<br>
                <span style="font-size:28px; font-weight:700; color:#4a69ad;"><%= totalBooks %></span><br>
                <span style="font-size:14px; color:#666;">Tổng sách</span>
            </div>
            <div class="card">
                👥<br>
                <span style="font-size:28px; font-weight:700; color:#4a69ad;"><%= totalReaders %></span><br>
                <span style="font-size:14px; color:#666;">Tổng độc giả</span>
            </div>
            <div class="card">
                📖<br>
                <span style="font-size:28px; font-weight:700; color:#27ae60;"><%= borrowedBooks %></span><br>
                <span style="font-size:14px; color:#666;">Đang mượn</span>
            </div>
            <div class="card">
                ⏰<br>
                <span style="font-size:28px; font-weight:700; color:#e74c3c;"><%= lateBooks %></span><br>
                <span style="font-size:14px; color:#666;">Quá hạn</span>
            </div>
        </div>

        <!-- Biểu đồ mượn sách theo tháng -->
        <div class="chart-container">
            <h3>📊 Số sách mượn theo tháng</h3>
            <canvas id="monthlyBorrowChart"></canvas>
        </div>

        <div style="display:flex; gap:25px;">
            <!-- Biểu đồ Pie: sách đúng hạn / quá hạn -->
            <div class="chart-container" style="flex:1;">
                <h3>✅ Trả sách đúng hạn / Quá hạn</h3>
                <canvas id="onTimeLateChart"></canvas>
            </div>

            <!-- Biểu đồ số sách theo thể loại -->
            <div class="chart-container" style="flex:1;">
                <h3>📚 Sách theo thể loại</h3>
                <canvas id="categoryChart"></canvas>
            </div>
        </div>

        <!-- Top 5 sách mượn nhiều nhất -->
        <div class="top-books">
            <h3>⭐ Top 5 sách được mượn nhiều nhất</h3>
            <table>
                <tr>
                    <th>STT</th>
                    <th>Tiêu đề sách</th>
                    <th>Số lần mượn</th>
                </tr>
                <% 
                for(int i = 0; i < topBooks.size(); i++) {
                    Object[] book = topBooks.get(i);
                %>
                <tr>
                    <td style="width:50px; text-align:center; font-weight:600; color:#4a69ad;"><%= i+1 %></td>
                    <td><%= book[0] %></td>
                    <td style="text-align:center; font-weight:600; color:#27ae60;"><%= book[1] %></td>
                </tr>
                <% } %>
            </table>
        </div>
    </div>
</div>

<script>
const ctxMonthly = document.getElementById('monthlyBorrowChart').getContext('2d');
new Chart(ctxMonthly, {
    type: 'bar',
    data: {
        labels: ['T1','T2','T3','T4','T5','T6','T7','T8','T9','T10','T11','T12'],
        datasets: [{ 
            label:'Số sách mượn', 
            data:<%= java.util.Arrays.toString(monthlyBorrow) %>, 
            backgroundColor: 'rgba(74, 105, 173, 0.8)',
            borderColor: '#4a69ad',
            borderWidth: 2,
            borderRadius: 8
        }]
    },
    options:{
        responsive:true, 
        maintainAspectRatio:false, 
        scales:{
            y:{beginAtZero:true}
        },
        plugins: {
            legend: {
                display: false
            }
        }
    }
});

const ctxOnTimeLate = document.getElementById('onTimeLateChart').getContext('2d');
new Chart(ctxOnTimeLate, {
    type: 'doughnut',
    data: {
        labels: [<% for(String key : onTimeLate.keySet()){ %>'<%= key %>', <% } %>],
        datasets: [{
            data: [<% for(Integer val : onTimeLate.values()){ %><%= val %>, <% } %>],
            backgroundColor:['#27ae60','#e74c3c'],
            borderWidth: 0
        }]
    },
    options:{
        responsive:true, 
        maintainAspectRatio:false,
        plugins: {
            legend: {
                position: 'bottom'
            }
        }
    }
});

const ctxCategory = document.getElementById('categoryChart').getContext('2d');
new Chart(ctxCategory, {
    type: 'bar',
    data: {
        labels: [<% for(String key : booksByCategory.keySet()){ %>'<%= key %>', <% } %>],
        datasets: [{
            label: 'Số sách',
            data: [<% for(Integer val : booksByCategory.values()){ %><%= val %>, <% } %>],
            backgroundColor:'rgba(241, 196, 15, 0.8)',
            borderColor: '#f1c40f',
            borderWidth: 2,
            borderRadius: 8
        }]
    },
    options:{
        responsive:true, 
        maintainAspectRatio:false, 
        scales:{y:{beginAtZero:true}},
        plugins: {
            legend: {
                display: false
            }
        }
    }
});
</script>

</body>
</html>