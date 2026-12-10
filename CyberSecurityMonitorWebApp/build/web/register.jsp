<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Register - SOC Monitor</title>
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
            padding: 20px;
        }
        .register-container {
            background: linear-gradient(135deg, #0d1b2a, #1b2838);
            border-radius: 20px;
            padding: 45px 40px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.5);
            width: 480px;
            border: 1px solid #1a2a3a;
        }
        .register-header { text-align: center; margin-bottom: 30px; }
        .register-header h1 { color: #00ff88; font-size: 26px; font-weight: 700; }
        .register-header h1 span { color: #ff6b6b; }
        .register-header p { color: #7a8a9a; font-size: 14px; margin-top: 5px; }
        .form-group { margin-bottom: 16px; }
        .form-group label { display: block; font-weight: 600; margin-bottom: 6px; color: #a0b0c0; font-size: 13px; }
        .form-group input, .form-group select {
            width: 100%;
            padding: 11px 15px;
            border: 2px solid #1a2a3a;
            border-radius: 10px;
            font-size: 14px;
            transition: all 0.3s ease;
            background: #0a0e17;
            color: #e0e0e0;
        }
        .form-group input:focus, .form-group select:focus {
            outline: none;
            border-color: #00ff88;
            box-shadow: 0 0 20px rgba(0,255,136,0.1);
        }
        .form-group select option { background: #0d1b2a; }
        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; }
        .btn-register {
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
        .btn-register:hover { background: #00cc6a; transform: translateY(-2px); }
        .login-link { text-align: center; margin-top: 20px; font-size: 14px; color: #7a8a9a; }
        .login-link a { color: #00ff88; text-decoration: none; font-weight: 600; }
        .login-link a:hover { text-decoration: underline; }
        .error-message {
            background: rgba(255,107,107,0.1);
            color: #ff6b6b;
            padding: 12px;
            border-radius: 10px;
            margin-bottom: 20px;
            text-align: center;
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
            border: 1px solid #00ff88;
            display: <%= request.getParameter("success") != null ? "block" : "none" %>;
        }
        .back-link { display: inline-block; margin-top: 15px; color: #5a6a7a; text-decoration: none; font-size: 13px; }
        .back-link:hover { color: #00ff88; }
        .divider { text-align: center; margin: 20px 0; color: #3a4a5a; font-size: 13px; }
        .password-strength {
            margin-top: 5px;
            font-size: 12px;
        }
        .strength-weak { color: #ff6b6b; }
        .strength-medium { color: #ffd93d; }
        .strength-strong { color: #00ff88; }
        @media (max-width: 500px) { .register-container { padding: 30px 20px; width: 100%; } .form-row { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
    <div class="register-container">
        <div class="register-header">
            <h1>🛡️ <span>Create Account</span></h1>
            <p>Join the Security Operations Center</p>
        </div>
        
        <%
            String error = request.getParameter("error");
            if (error != null) {
        %>
        <div class="error-message">❌ <%= error %></div>
        <%
            }
            String success = request.getParameter("success");
            if (success != null) {
        %>
        <div class="success-message">✅ Registration successful! <a href="login.jsp" style="color:#00ff88;font-weight:600;">Login here</a></div>
        <%
            }
        %>
        
        <form action="register" method="POST" onsubmit="return validatePassword()">
            <div class="form-row">
                <div class="form-group">
                    <label for="fullName">Full Name</label>
                    <input type="text" id="fullName" name="fullName" placeholder="John Doe" required>
                </div>
                <div class="form-group">
                    <label for="username">Username</label>
                    <input type="text" id="username" name="username" placeholder="johndoe" required>
                </div>
            </div>
            <div class="form-group">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" placeholder="john@security.com" required>
            </div>
            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" placeholder="••••••••" required onkeyup="checkPasswordStrength(this.value)">
                <div class="password-strength" id="passwordStrength"></div>
            </div>
            <div class="form-group">
                <label for="role">Register as</label>
                <select id="role" name="role">
                    <option value="analyst">Security Analyst</option>
                    <option value="viewer">Viewer</option>
                </select>
            </div>
            <button type="submit" class="btn-register">Create Account</button>
        </form>
        
        <div class="divider">— or —</div>
        <div class="login-link">Already have an account? <a href="login.jsp">Login here</a></div>
        <div style="text-align:center;"><a href="index.html" class="back-link">← Back to Home</a></div>
    </div>
    
    <script>
        function checkPasswordStrength(password) {
            const strengthDiv = document.getElementById('passwordStrength');
            if (password.length === 0) {
                strengthDiv.textContent = '';
                return;
            }
            
            let strength = 0;
            if (password.length >= 8) strength++;
            if (password.match(/[a-z]+/)) strength++;
            if (password.match(/[A-Z]+/)) strength++;
            if (password.match(/[0-9]+/)) strength++;
            if (password.match(/[$@#&!]+/)) strength++;
            
            let text = '';
            let className = '';
            if (strength <= 2) { text = 'Weak'; className = 'strength-weak'; }
            else if (strength <= 3) { text = 'Medium'; className = 'strength-medium'; }
            else { text = 'Strong'; className = 'strength-strong'; }
            
            strengthDiv.textContent = 'Password Strength: ' + text;
            strengthDiv.className = 'password-strength ' + className;
        }
        
        function validatePassword() {
            const password = document.getElementById('password').value;
            if (password.length < 8) {
                alert('Password must be at least 8 characters long.');
                return false;
            }
            return true;
        }
    </script>
</body>
</html>