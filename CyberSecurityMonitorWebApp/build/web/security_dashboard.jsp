<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="ejb.bl.User" %>
<%@ page import="ejb.bl.SecurityEvent" %>
<%@ page import="model.SecurityService" %>
<%@ page import="model.AuditService" %>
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
    AuditService auditService = (AuditService) ctx.lookup("java:global/CyberSecurityMonitorWebApp/AuditService");
    
    boolean isAdmin = "admin".equals(role);
    boolean isAnalyst = "analyst".equals(role);
    boolean isViewer = "viewer".equals(role);
    
    List<SecurityEvent> allEvents = securityService.getAllEvents();
    List<SecurityEvent> activeEvents = new ArrayList<SecurityEvent>();
    
    for (SecurityEvent event : allEvents) {
        if ("active".equals(event.getStatus()) || "investigating".equals(event.getStatus())) {
            activeEvents.add(event);
        }
    }
    
    long criticalCount = securityService.countEventsBySeverity("critical");
    long highCount = securityService.countEventsBySeverity("high");
    long mediumCount = securityService.countEventsBySeverity("medium");
    long lowCount = securityService.countEventsBySeverity("low");
    long totalEvents = allEvents.size();
    long failedLogins = auditService.countFailedLoginsLastHour();
%>
<!DOCTYPE html>
<html>
<head>
    <title>Security Operations Center</title>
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
            box-shadow: 0 0 20px rgba(0,255,136,0.1);
        }
        .header h1 { font-size: 24px; color: #00ff88; font-weight: 700; letter-spacing: 2px; }
        .header h1 span { color: #ff6b6b; }
        .header-user { display: flex; align-items: center; gap: 20px; }
        .header-user span { color: #a0b0c0; }
        .header-user .role-badge {
            background: #00ff88;
            color: #0a0e17;
            padding: 2px 12px;
            border-radius: 12px;
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
        }
        .header-user a {
            color: #00ff88;
            text-decoration: none;
            padding: 8px 20px;
            border: 1px solid #00ff88;
            border-radius: 5px;
            font-weight: 600;
            transition: all 0.3s ease;
            font-size: 14px;
        }
        .header-user a:hover { background: #00ff88; color: #0a0e17; }
        .container { max-width: 1400px; margin: 30px auto; padding: 0 20px; }
        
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
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(6, 1fr);
            gap: 15px;
            margin-bottom: 30px;
        }
        .stat-card {
            background: linear-gradient(135deg, #0d1b2a, #1b2838);
            padding: 18px;
            border-radius: 10px;
            border: 1px solid #1a2a3a;
            text-align: center;
            transition: all 0.3s ease;
        }
        .stat-card:hover { transform: translateY(-5px); box-shadow: 0 10px 30px rgba(0,255,136,0.05); }
        .stat-card .number { font-size: 28px; font-weight: 700; margin-bottom: 3px; }
        .stat-card .label { color: #7a8a9a; font-size: 11px; text-transform: uppercase; letter-spacing: 1px; }
        .stat-card .icon { font-size: 20px; margin-bottom: 5px; display: block; }
        .stat-critical .number { color: #ff6b6b; }
        .stat-high .number { color: #ffa94d; }
        .stat-medium .number { color: #ffd93d; }
        .stat-low .number { color: #6bcb77; }
        .stat-total .number { color: #4d96ff; }
        .stat-failed .number { color: #ff6b6b; }
        
        .events-section {
            background: linear-gradient(135deg, #0d1b2a, #1b2838);
            border-radius: 10px;
            border: 1px solid #1a2a3a;
            padding: 20px;
            margin-bottom: 30px;
        }
        .events-section h2 {
            color: #00ff88;
            font-size: 18px;
            margin-bottom: 15px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .events-section h2 .badge {
            background: #ff6b6b;
            color: white;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
        }
        table { width: 100%; border-collapse: collapse; }
        th {
            text-align: left;
            padding: 10px 12px;
            border-bottom: 1px solid #1a2a3a;
            color: #7a8a9a;
            font-size: 11px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }
        td {
            padding: 10px 12px;
            border-bottom: 1px solid #0d1b2a;
            font-size: 13px;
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
        .status-active { color: #ff6b6b; }
        .status-investigating { color: #ffd93d; }
        .status-resolved { color: #6bcb77; }
        .fake-badge {
            background: #4d96ff;
            color: white;
            padding: 2px 8px;
            border-radius: 3px;
            font-size: 10px;
            font-weight: 600;
            margin-left: 5px;
        }
        .no-data {
            text-align: center;
            padding: 30px;
            color: #7a8a9a;
        }
        @media (max-width: 768px) {
            .stats-grid { grid-template-columns: repeat(3, 1fr); }
            .header { padding: 15px 20px; flex-direction: column; gap: 10px; }
        }
        @media (max-width: 500px) {
            .stats-grid { grid-template-columns: 1fr 1fr; }
            table { font-size: 11px; }
            th, td { padding: 6px 8px; }
        }
    </style>
</head>
<body>
    <div class="header">
        <div>
            <h1>🛡️ SOC <span>Monitor</span></h1>
            <div class="nav-links">
                <a href="security_dashboard.jsp" class="active">📊 Dashboard</a>
                <a href="threat_monitor.jsp" class="<%= isViewer ? "disabled" : "" %>">🎯 Threats</a>
                <a href="audit_logs.jsp" class="<%= isViewer ? "disabled" : "" %>">📋 Audit Logs</a>
                <a href="user_activity.jsp" class="<%= isViewer ? "disabled" : "" %>">👤 Users</a>
                <a href="attack_simulator.jsp" class="<%= isViewer ? "disabled" : "" %>">🎮 Simulator</a>
                <% if (isAdmin) { %>
                <a href="admin_dashboard.jsp">⚙️ Admin</a>
                <% } %>
            </div>
        </div>
        <div class="header-user">
            <span>👋 <strong><%= fullName %></strong></span>
            <span class="role-badge"><%= role %></span>
            <a href="logout">Logout</a>
        </div>
    </div>
    
    <div class="container">
        <div class="stats-grid">
            <div class="stat-card stat-total">
                <span class="icon">📊</span>
                <div class="number"><%= totalEvents %></div>
                <div class="label">Total Events</div>
            </div>
            <div class="stat-card stat-critical">
                <span class="icon">🔴</span>
                <div class="number"><%= criticalCount %></div>
                <div class="label">Critical</div>
            </div>
            <div class="stat-card stat-high">
                <span class="icon">🟠</span>
                <div class="number"><%= highCount %></div>
                <div class="label">High</div>
            </div>
            <div class="stat-card stat-medium">
                <span class="icon">🟡</span>
                <div class="number"><%= mediumCount %></div>
                <div class="label">Medium</div>
            </div>
            <div class="stat-card stat-low">
                <span class="icon">🟢</span>
                <div class="number"><%= lowCount %></div>
                <div class="label">Low</div>
            </div>
            <div class="stat-card stat-failed">
                <span class="icon">🚫</span>
                <div class="number"><%= failedLogins %></div>
                <div class="label">Failed Logins (1hr)</div>
            </div>
        </div>
        
        <div class="events-section">
            <h2>
                <span>🔔 Active Security Events</span>
                <span class="badge"><%= activeEvents.size() %> Active</span>
            </h2>
            <table>
                <thead>
                    <tr>
                        <th>Event Type</th>
                        <th>Source IP</th>
                        <th>Threat Level</th>
                        <th>Description</th>
                        <th>Status</th>
                        <th>Time</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (activeEvents.isEmpty()) { %>
                    <tr><td colspan="6" class="no-data">✅ No active threats detected</td></tr>
                    <% } else { 
                        for (SecurityEvent event : activeEvents) { 
                    %>
                    <tr>
                        <td>
                            <%= event.getEventType() %>
                            <% if (event.isFake()) { %>
                            <span class="fake-badge">🎮 FAKE</span>
                            <% } %>
                        </td>
                        <td><%= event.getSourceIp() != null ? event.getSourceIp() : "-" %></td>
                        <td>
                            <span class="severity-badge severity-<%= event.getThreatLevel() %>">
                                <%= event.getThreatLevel() != null ? event.getThreatLevel().toUpperCase() : "UNKNOWN" %>
                            </span>
                        </td>
                        <td><%= event.getDescription() %></td>
                        <td class="status-<%= event.getStatus() %>">
                            <%= event.getStatus() != null ? event.getStatus().toUpperCase() : "UNKNOWN" %>
                        </td>
                        <td><%= event.getTimestamp() != null ? event.getTimestamp() : "-" %></td>
                    </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>