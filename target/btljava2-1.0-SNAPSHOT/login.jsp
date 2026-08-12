<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Đăng nhập hệ thống</title>
<style>
body {
    margin:0;
    font-family: Arial;
    background:#f0f2f5;
    display:flex;
    justify-content: center;
    align-items: center;
    min-height: 100vh;
    padding: 20px;
}

.login-box {
    max-width:900px;
    width:100%;
    background: rgba(255,255,255,0.95);
    border-radius: 20px;
    overflow: hidden;
    box-shadow: 0 20px 40px rgba(0,0,0,0.15);
    border: 1px solid rgba(255,255,255,0.2);
    backdrop-filter: blur(15px);
}

.login-header {
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    color:white;
    text-align: center;
    padding: 30px 20px;
    position: relative;
}

.login-header::after {
    content: '';
    position: absolute;
    bottom: 0;
    left: 0;
    right: 0;
    height: 4px;
    background: rgba(255,255,255,0.3);
}

.login-header h2 {
    margin:0 0 10px 0;
    font-size: 26px;
    font-weight: 600;
}

.login-header p {
    margin:0;
    font-size: 15px;
    opacity: 0.9;
}

.login-body {
    padding: 35px 30px;
}

.login-body label {
    display:block;
    margin-bottom: 8px;
    font-weight: 600;
    color: #333;
    font-size: 15px;
}

.login-body input[type="text"],
.login-body input[type="password"] {
    width:100%;
    padding: 16px 20px;
    margin-bottom: 20px;
    border: 2px solid rgba(74,105,173,0.1);
    border-radius: 12px;
    box-sizing: border-box;
    font-size: 16px;
    background: rgba(255,255,255,0.9);
    transition: all 0.3s ease;
}

.login-body input:focus {
    outline: none;
    border-color: #4a69ad;
    box-shadow: 0 0 0 3px rgba(74,105,173,0.1);
    transform: translateY(-2px);
}

.login-body input[type="submit"] {
    width:100%;
    padding: 18px;
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    color:white;
    border: none;
    border-radius: 16px;
    cursor: pointer;
    font-size: 16px;
    font-weight: 600;
    box-shadow: 0 10px 30px rgba(74,105,173,0.3);
    transition: all 0.3s ease;
}

.login-body input[type="submit"]:hover {
    transform: translateY(-3px);
    box-shadow: 0 18px 40px rgba(74,105,173,0.4);
}

.error-message {
    background: rgba(231, 76, 60, 0.1);
    color: #c53030;
    padding: 15px;
    border-radius: 12px;
    border-left: 4px solid #e53e3e;
    margin-bottom: 20px;
    font-weight: 500;
}

.login-footer {
    text-align: center;
    padding: 25px 30px;
    font-size: 15px;
    color: #666;
    border-top: 1px solid rgba(74,105,173,0.1);
}

.login-footer a {
    color: #4a69ad;
    text-decoration: none;
    font-weight: 600;
    transition: color 0.3s ease;
}

.login-footer a:hover {
    color: #5a7bd8;
}
</style>
</head>
<body>

<div class="login-box">
    <div class="login-header">
        <h2>📚 HỆ THỐNG QUẢN LÝ THƯ VIỆN</h2>
        <p>Vui lòng đăng nhập để tiếp tục</p>
    </div>

    <div class="login-body">
        <form action="LoginServlet" method="post">
            <label>Tên đăng nhập</label>
            <input type="text" name="username" required>
            
            <label>Mật khẩu</label>
            <input type="password" name="password" required>

            <% if(request.getParameter("error") != null){ %>
                <div class="error-message">
                    Tên đăng nhập hoặc mật khẩu sai!
                </div>
            <% } %>

            <input type="submit" value="ĐĂNG NHẬP">
        </form>
    </div>

    <div class="login-footer">
        Chưa có tài khoản? <a href="register.jsp">Đăng ký ngay</a>
    </div>
</div>

</body>
</html>