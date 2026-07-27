<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Login - SOC Monitor</title>
    <meta charset="UTF-8">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #0a0e17;
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }
        .login-container {
            background: linear-gradient(135deg, #0d1b2a, #1b2838);
            border-radius: 20px;
            padding: 45px 40px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.5);
            width: 420px;
            border: 1px solid #1a2a3a;
        }
        .login-header { text-align: center; margin-bottom: 30px; }
        .login-header h1 { color: #00ff88; font-size: 26px; font-weight: 700; }
        .login-header h1 span { color: #ff6b6b; }
        .login-header p { color: #7a8a9a; font-size: 14px; margin-top: 5px; }
        .form-group { margin-bottom: 20px; }
        .form-group label { display: block; font-weight: 600; margin-bottom: 6px; color: #a0b0c0; font-size: 14px; }
        .form-group input {
            width: 100%;
            padding: 12px 15px;
            border: 2px solid #1a2a3a;
            border-radius: 10px;
            font-size: 14px;
            transition: all 0.3s ease;
            background: #0a0e17;
            color: #e0e0e0;
        }
        .form-group input:focus {
            outline: none;
            border-color: #00ff88;
            box-shadow: 0 0 20px rgba(0,255,136,0.1);
        }
        .btn-login {
            width: 100%;
            padding: 14px;
            background: #00ff88;
            color: #0a0e17;
            border: none;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 20px rgba(0,255,136,0.2);
        }
        .btn-login:hover { background: #00cc6a; transform: translateY(-2px); }
        .register-link { text-align: center; margin-top: 20px; font-size: 14px; color: #7a8a9a; }
        .register-link a { color: #00ff88; text-decoration: none; font-weight: 600; }
        .register-link a:hover { text-decoration: underline; }
        .error-message {
            background: rgba(255,107,107,0.1);
            color: #ff6b6b;
            padding: 12px;
            border-radius: 10px;
            margin-bottom: 20px;
            text-align: center;
            font-size: 14px;
            border: 1px solid #ff6b6b;
            display: <%= request.getParameter("error") != null ? "block" : "none" %>;
        }
        .success-message {
            background: rgba(0,255,136,0.1);
            color: #00ff88;
            padding: 12px;
            border-radius: 10px;
            margin-bottom: 20px;
            text-align: center;
            font-size: 14px;
            border: 1px solid #00ff88;
            display: <%= request.getParameter("registered") != null ? "block" : "none" %>;
        }
        .back-link { display: inline-block; margin-top: 15px; color: #5a6a7a; text-decoration: none; font-size: 13px; }
        .back-link:hover { color: #00ff88; }
        .divider { text-align: center; margin: 20px 0; color: #3a4a5a; font-size: 13px; }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="login-header">
            <h1>🛡️ <span>Login</span></h1>
            <p>Access the Security Operations Center</p>
        </div>
        
        <%
            String error = request.getParameter("error");
            if (error != null) {
        %>
        <div class="error-message">❌ Invalid username or password. Please try again.</div>
        <%
            }
            String registered = request.getParameter("registered");
            if (registered != null) {
        %>
        <div class="success-message">✅ Registration successful! Please login.</div>
        <%
            }
        %>
        
        <form action="login" method="POST">
            <div class="form-group">
                <label for="username">Username</label>
                <input type="text" id="username" name="username" placeholder="Enter your username" required>
            </div>
            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" placeholder="Enter your password" required>
            </div>
            <button type="submit" class="btn-login">Login</button>
        </form>
        
        <div class="divider">— or —</div>
        <div class="register-link">Don't have an account? <a href="register.jsp">Register here</a></div>
        <div style="text-align:center;"><a href="index.html" class="back-link">← Back to Home</a></div>
    </div>
</body>
</html>