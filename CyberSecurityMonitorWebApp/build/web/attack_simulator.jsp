<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="ejb.bl.User" %>
<%@ page import="ejb.bl.SecurityEvent" %>
<%@ page import="model.SecurityService" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="javax.naming.InitialContext" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    User loggedInUser = (User) session.getAttribute("user");
    String fullName = loggedInUser.getFullName();
    String role = loggedInUser.getRole();
    
    InitialContext ctx = new InitialContext();
    SecurityService securityService = (SecurityService) ctx.lookup("java:global/CyberSecurityMonitorWebApp/SecurityService");
    
    boolean isAdmin = "admin".equals(role);
    boolean isAnalyst = "analyst".equals(role);
    boolean isViewer = "viewer".equals(role);
    
    List<SecurityEvent> fakeEvents = new ArrayList<SecurityEvent>();
    List<SecurityEvent> allEvents = securityService.getAllEvents();
    for (SecurityEvent event : allEvents) {
        if (event.isFake()) {
            fakeEvents.add(event);
        }
    }
    
    int ddosCount = 0;
    int malwareCount = 0;
    int bruteForceCount = 0;
    for (SecurityEvent event : fakeEvents) {
        if ("DDoS Attack".equals(event.getEventType())) ddosCount++;
        else if ("Malware Detected".equals(event.getEventType())) malwareCount++;
        else if ("Brute Force".equals(event.getEventType())) bruteForceCount++;
    }
    
    String successParam = request.getParameter("success");
    String blockedParam = request.getParameter("blocked");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Attack Simulator</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
            background: #0a0e17; 
            color: #e0e0e0;
        }
        .header {
            background: linear-gradient(135deg, #0d1b2a, #1b2838);
            padding: 20px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 2px solid #00ff88;
        }
        .header h1 { font-size: 24px; color: #00ff88; }
        .header h1 span { color: #ff6b6b; }
        .header-user a {
            color: #00ff88;
            text-decoration: none;
            padding: 8px 20px;
            border: 1px solid #00ff88;
            border-radius: 5px;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        .header-user a:hover { background: #00ff88; color: #0a0e17; }
        .container { max-width: 1200px; margin: 30px auto; padding: 0 20px; }
        
        .nav-links {
            display: flex;
            gap: 10px;
            margin-top: 5px;
            flex-wrap: wrap;
        }
        .nav-links a {
            color: #7a8a9a;
            text-decoration: none;
            font-size: 13px;
            padding: 5px 15px;
            border-radius: 5px;
            transition: all 0.3s ease;
        }
        .nav-links a:hover { color: #00ff88; background: rgba(0,255,136,0.1); }
        .nav-links a.active { color: #00ff88; background: rgba(0,255,136,0.1); }
        .nav-links a.disabled {
            color: #3a4a5a;
            cursor: not-allowed;
            opacity: 0.5;
        }
        .nav-links a.disabled:hover { background: none; color: #3a4a5a; }
        
        .no-access {
            text-align: center;
            padding: 60px;
            background: linear-gradient(135deg, #0d1b2a, #1b2838);
            border-radius: 10px;
            border: 1px solid #1a2a3a;
        }
        .no-access .icon { font-size: 64px; display: block; margin-bottom: 15px; }
        .no-access p { font-size: 16px; color: #7a8a9a; }
        .no-access .sub { font-size: 13px; color: #5a6a7a; margin-top: 5px; }
        
        .simulator-card {
            background: linear-gradient(135deg, #0d1b2a, #1b2838);
            border-radius: 10px;
            border: 1px solid #1a2a3a;
            padding: 30px;
            text-align: center;
            margin-bottom: 30px;
        }
        .simulator-card h2 { color: #00ff88; margin-bottom: 10px; }
        .simulator-card p { color: #7a8a9a; margin-bottom: 20px; }
        .btn {
            padding: 12px 30px;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            margin: 5px;
            text-decoration: none;
            display: inline-block;
        }
        .btn-primary {
            background: #4d96ff;
            color: white;
        }
        .btn-primary:hover { background: #3a7bd5; transform: translateY(-2px); }
        .btn-danger {
            background: #ff6b6b;
            color: white;
        }
        .btn-danger:hover { background: #e55a5a; transform: translateY(-2px); }
        .btn-success {
            background: #00ff88;
            color: #0a0e17;
        }
        .btn-success:hover { background: #00cc6a; transform: translateY(-2px); }
        
        .attack-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 15px;
            margin-bottom: 30px;
        }
        .attack-card {
            background: linear-gradient(135deg, #0d1b2a, #1b2838);
            border-radius: 10px;
            border: 1px solid #1a2a3a;
            padding: 20px;
            text-align: center;
            transition: all 0.3s ease;
            cursor: pointer;
        }
        .attack-card:hover { transform: translateY(-5px); box-shadow: 0 10px 30px rgba(0,255,136,0.05); border-color: #00ff88; }
        .attack-card .icon { font-size: 40px; display: block; margin-bottom: 10px; }
        .attack-card .name { color: #00ff88; font-weight: 600; margin-bottom: 5px; }
        .attack-card .desc { color: #7a8a9a; font-size: 12px; }
        .attack-card .count { color: #ff6b6b; font-size: 14px; margin-top: 8px; }
        
        .events-section {
            background: linear-gradient(135deg, #0d1b2a, #1b2838);
            border-radius: 10px;
            border: 1px solid #1a2a3a;
            padding: 20px;
        }
        .events-section h3 { color: #ffd93d; margin-bottom: 15px; }
        table { width: 100%; border-collapse: collapse; }
        th {
            text-align: left;
            padding: 10px 12px;
            border-bottom: 1px solid #1a2a3a;
            color: #7a8a9a;
            font-size: 11px;
            text-transform: uppercase;
        }
        td { padding: 10px 12px; border-bottom: 1px solid #0d1b2a; font-size: 13px; }
        .fake-badge {
            background: #4d96ff;
            color: white;
            padding: 2px 8px;
            border-radius: 3px;
            font-size: 10px;
            font-weight: 600;
        }
        .severity-badge {
            padding: 3px 10px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 600;
        }
        .severity-critical { background: #ff6b6b; color: #0a0e17; }
        .severity-high { background: #ffa94d; color: #0a0e17; }
        .severity-medium { background: #ffd93d; color: #0a0e17; }
        .severity-low { background: #6bcb77; color: #0a0e17; }
        .success-message {
            background: rgba(0,255,136,0.1);
            color: #00ff88;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 15px;
            border: 1px solid #00ff88;
            display: <% if (successParam != null) { out.print("block"); } else { out.print("none"); } %>;
        }
        .blocked-message {
            background: rgba(255,107,107,0.1);
            color: #ff6b6b;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 15px;
            border: 1px solid #ff6b6b;
            display: <% if (blockedParam != null) { out.print("block"); } else { out.print("none"); } %>;
        }
        @media (max-width: 768px) {
            .header { padding: 15px 20px; flex-direction: column; gap: 10px; }
            .nav-links { justify-content: center; }
            .attack-grid { grid-template-columns: repeat(2, 1fr); }
        }
        @media (max-width: 500px) {
            .attack-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <div class="header">
        <div>
            <h1>🎮 <span>Attack</span> Simulator</h1>
            <div class="nav-links">
                <a href="security_dashboard.jsp">📊 Dashboard</a>
                <a href="threat_monitor.jsp" class="<%= isViewer ? "disabled" : "" %>">🎯 Threats</a>
                <a href="audit_logs.jsp" class="<%= isViewer ? "disabled" : "" %>">📋 Audit Logs</a>
                <a href="user_activity.jsp" class="<%= isViewer ? "disabled" : "" %>">👤 Users</a>
                <a href="attack_simulator.jsp" class="active">🎮 Simulator</a>
                <% if (isAdmin) { %>
                <a href="admin_dashboard.jsp">⚙️ Admin</a>
                <% } %>
            </div>
        </div>
        <div class="header-user">
            <span>👋 <%= fullName %></span>
            <a href="logout">Logout</a>
        </div>
    </div>
    
    <div class="container">
        <% if (isViewer) { %>
        <div class="no-access">
            <span class="icon">🔒</span>
            <p>You do not have permission to access the Attack Simulator.</p>
            <p class="sub">Please contact an administrator or analyst for access.</p>
        </div>
        <% } else { %>
        <%
            if (successParam != null) {
                if ("1".equals(successParam)) {
        %>
        <div class="success-message">✅ Single fake attack generated and added to threat intelligence!</div>
        <%
                } else if ("2".equals(successParam)) {
        %>
        <div class="success-message">✅ Multiple fake attacks generated and added to threat intelligence!</div>
        <%
                }
            }
            if (blockedParam != null) {
        %>
        <div class="blocked-message">🚫 IP address has been blocked successfully!</div>
        <%
            }
        %>
        
        <div class="attack-grid">
            <div class="attack-card" onclick="window.location.href='simulate/trigger?type=ddos'">
                <span class="icon">💥</span>
                <div class="name">DDoS Attack</div>
                <div class="desc">Simulate DDoS attack</div>
                <div class="count">Generated: <%= ddosCount %></div>
            </div>
            <div class="attack-card" onclick="window.location.href='simulate/trigger?type=malware'">
                <span class="icon">🦠</span>
                <div class="name">Malware Outbreak</div>
                <div class="desc">Simulate malware detection</div>
                <div class="count">Generated: <%= malwareCount %></div>
            </div>
            <div class="attack-card" onclick="window.location.href='simulate/trigger?type=bruteforce'">
                <span class="icon">🔐</span>
                <div class="name">Brute Force</div>
                <div class="desc">Simulate brute force attack</div>
                <div class="count">Generated: <%= bruteForceCount %></div>
            </div>
            <div class="attack-card" onclick="window.location.href='simulate/generate'">
                <span class="icon">🎯</span>
                <div class="name">Random Attack</div>
                <div class="desc">Generate random attack</div>
                <div class="count">Total: <%= fakeEvents.size() %></div>
            </div>
        </div>
        
        <div class="simulator-card">
            <h2>🚨 Generate Fake Cyber Attacks</h2>
            <p>Generate simulated security events for demonstration and testing purposes. These attacks appear on the dashboard!</p>
            <div>
                <a href="simulate/generate" class="btn btn-danger">🔴 Single Attack</a>
                <a href="simulate/generate_multiple?count=5" class="btn btn-primary">🔵 5 Attacks</a>
                <a href="simulate/generate_multiple?count=10" class="btn btn-success">🟢 10 Attacks</a>
            </div>
        </div>
        
        <div class="events-section">
            <h3>📋 Generated Fake Events (Total: <%= fakeEvents.size() %>)</h3>
            <table>
                <thead>
                    <tr>
                        <th>Event Type</th>
                        <th>Source IP</th>
                        <th>Threat Level</th>
                        <th>Description</th>
                        <th>Status</th>
                        <th>Time</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (fakeEvents.isEmpty()) { %>
                    <tr><td colspan="7" style="text-align:center; padding:30px; color:#7a8a9a;">No fake events generated yet. Click the buttons above to generate!</td></tr>
                    <% } else { 
                        for (SecurityEvent event : fakeEvents) { 
                    %>
                    <tr>
                        <td><%= event.getEventType() %> <span class="fake-badge">🎮 FAKE</span></td>
                        <td><%= event.getSourceIp() != null ? event.getSourceIp() : "-" %></td>
                        <td>
                            <span class="severity-badge severity-<%= event.getThreatLevel() %>">
                                <%= event.getThreatLevel() != null ? event.getThreatLevel().toUpperCase() : "UNKNOWN" %>
                            </span>
                        </td>
                        <td><%= event.getDescription() %></td>
                        <td><%= event.getStatus() != null ? event.getStatus().toUpperCase() : "UNKNOWN" %></td>
                        <td><%= event.getTimestamp() != null ? event.getTimestamp() : "-" %></td>
                        <td>
                            <form action="simulate/block" method="GET" style="display:inline;">
                                <input type="hidden" name="ip" value="<%= event.getSourceIp() %>">
                                <button type="submit" class="btn btn-danger" style="padding:4px 12px; font-size:11px; border:none; border-radius:3px; cursor:pointer;">🚫 Block IP</button>
                            </form>
                        </td>
                    </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
        <% } %>
    </div>
</body>
</html>