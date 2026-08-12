<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Đăng ký</title>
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

.register-box {
    max-width:900px;
    width:100%;
    background: rgba(255,255,255,0.95);
    border-radius: 20px;
    overflow: hidden;
    box-shadow: 0 20px 40px rgba(0,0,0,0.15);
    border: 1px solid rgba(255,255,255,0.2);
    backdrop-filter: blur(15px);
}

.register-header {
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    color:white;
    text-align: center;
    padding: 25px 20px;
}

.register-header h2 {
    margin:0 0 5px 0;
    font-size: 24px;
    font-weight: 600;
}

.register-header p {
    margin:0;
    font-size: 14px;
    opacity: 0.9;
}

.form-container {
    padding: 30px 25px;
}

.form-row {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
    margin-bottom: 20px;
}

.form-group {
    margin-bottom: 20px;
}

.form-group.full-width {
    grid-column: 1 / -1;
}

.form-group label {
    display:block;
    margin-bottom: 6px;
    font-weight: 600;
    color: #333;
    font-size: 14px;
}

.form-group input[type="text"],
.form-group input[type="password"],
.form-group input[type="email"],
.form-group input[type="date"] {
    width:100%;
    padding: 14px 16px;
    border: 2px solid rgba(74,105,173,0.1);
    border-radius: 10px;
    box-sizing: border-box;
    font-size: 15px;
    background: rgba(255,255,255,0.9);
    transition: all 0.3s ease;
}

.form-group input:focus {
    outline: none;
    border-color: #4a69ad;
    box-shadow: 0 0 0 3px rgba(74,105,173,0.1);
    transform: translateY(-1px);
}

.form-container input[type="submit"] {
    width:100%;
    padding: 16px;
    background: linear-gradient(135deg, #4a69ad, #5a7bd8);
    color:white;
    font-weight: 600;
    border: none;
    border-radius: 12px;
    cursor: pointer;
    font-size: 15px;
    box-shadow: 0 8px 25px rgba(74,105,173,0.3);
    transition: all 0.3s ease;
    margin-top: 5px;
}

.form-container input[type="submit"]:hover {
    transform: translateY(-2px);
    box-shadow: 0 15px 35px rgba(74,105,173,0.4);
}

.error {
    background: rgba(231, 76, 60, 0.1);
    color: #c53030;
    padding: 12px 16px;
    border-radius: 10px;
    border-left: 4px solid #e53e3e;
    margin-bottom: 20px;
    font-weight: 500;
    text-align: center;
    font-size: 14px;
}

.form-footer {
    display: flex;
    justify-content: center;
    text-align: center;
    padding: 20px 0 25px 0;
    border-top: 1px solid rgba(74,105,173,0.1);
}

.form-footer p {
    color: #666;
    font-size: 14px;
    margin: 0px 8px 0px 0px;;

}

.form-footer a {
    color: #4a69ad;
    text-decoration: none;
    font-weight: 600;
    font-size: 14px;
}

.form-footer a:hover {
    color: #5a7bd8;
}

/* Responsive */
@media (max-width: 768px) {
    .form-row {
        grid-template-columns: 1fr;
        gap: 15px;
    }
    
    .register-box {
        margin: 20px;
        max-width: 95%;
    }
}
</style>
</head>
<body>

<div class="register-box">
    <div class="register-header">
        <h2>📝 Đăng ký tài khoản</h2>
        <p>Điền thông tin để tạo tài khoản mới</p>
    </div>

    <div class="form-container">
        <% if(request.getParameter("error") != null){ %>
            <div class="error">
                Tài khoản đã tồn tại hoặc thông tin không hợp lệ!
            </div>
        <% } %>

        <form action="RegisterServlet" method="post">
            <div class="form-row">
                <div class="form-group">
                    <label>👤 Tên đăng nhập</label>
                    <input type="text" name="username" placeholder="Tên đăng nhập" required>
                </div>
                <div class="form-group">
                    <label>🔒 Mật khẩu</label>
                    <input type="password" name="password" placeholder="Mật khẩu" required>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>👨‍💼 Họ tên</label>
                    <input type="text" name="full_name" placeholder="Họ và tên" required>
                </div>
                <div class="form-group">
                    <label>🎂 Ngày sinh</label>
                    <input type="date" name="dob">
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>📧 Email</label>
                    <input type="email" name="email" placeholder="example@email.com">
                </div>
                <div class="form-group">
                    <label>📱 Số ĐT</label>
                    <input type="text" name="phone" placeholder="0123456789">
                </div>
            </div>

            <input type="submit" value="Đăng ký">
        </form>

        <div class="form-footer">
            <p>Đã có tài khoản? </p>
            <a href="login.jsp">   Đăng nhập</a>
        </div>
    </div>
</div>

</body>
</html>