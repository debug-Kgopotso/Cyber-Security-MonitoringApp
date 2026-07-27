<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
    <head>
        <title>Page Not Found</title>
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
            .error-container {
                background: linear-gradient(135deg, #0d1b2a, #1b2838);
                padding: 50px;
                border-radius: 20px;
                text-align: center;
                border: 1px solid #1a2a3a;
                max-width: 500px;
            }
            .error-icon { font-size: 64px; margin-bottom: 10px; }
            h1 { color: #ffd93d; font-size: 28px; margin-bottom: 10px; }
            p { color: #7a8a9a; font-size: 16px; margin-bottom: 20px; }
            .btn {
                display: inline-block;
                padding: 12px 30px;
                background: #00ff88;
                color: #0a0e17;
                text-decoration: none;
                border-radius: 5px;
                font-weight: 600;
                transition: all 0.3s ease;
            }
            .btn:hover { background: #00cc6a; transform: translateY(-2px); }
        </style>
    </head>
    <body>
        <div class="error-container">
            <div class="error-icon">🔍</div>
            <h1>Page Not Found</h1>
            <p>The page you are looking for does not exist or has been moved.</p>
            <a href="index.html" class="btn">← Back to Home</a>
        </div>
    </body>
</html>