<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="ejb.bl.User" %>
<%@ page import="ejb.bl.ThreatIntelligence" %>
<%@ page import="model.SecurityService" %>
<%@ page import="java.util.List" %>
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

    List<ThreatIntelligence> threats = new java.util.ArrayList<ThreatIntelligence>();

    if (isAdmin || isAnalyst) {
        threats = securityService.getAllThreats();
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Threat Monitor</title>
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

            .threats-section {
                background: linear-gradient(135deg, #0d1b2a, #1b2838);
                border-radius: 10px;
                border: 1px solid #1a2a3a;
                padding: 20px;
            }
            .threats-section h2 { color: #00ff88; font-size: 18px; margin-bottom: 15px; }
            .threats-section h2 .count { color: #7a8a9a; font-size: 14px; font-weight: normal; }
            .no-access {
                text-align: center;
                padding: 60px;
                color: #7a8a9a;
            }
            .no-access .icon { font-size: 64px; display: block; margin-bottom: 15px; }
            .no-access p { font-size: 16px; }
            .no-access .sub { font-size: 13px; color: #5a6a7a; margin-top: 5px; }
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
            td { padding: 10px 12px; border-bottom: 1px solid #0d1b2a; font-size: 13px; }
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
            .blocked-true { color: #ff6b6b; font-weight: 600; }
            .blocked-false { color: #00ff88; font-weight: 600; }
            .btn-block {
                padding: 4px 12px;
                background: #ff6b6b;
                color: white;
                border: none;
                border-radius: 3px;
                cursor: pointer;
                font-size: 11px;
                font-weight: 600;
                transition: all 0.3s ease;
            }
            .btn-block:hover { background: #e55a5a; }
            .btn-unblock {
                padding: 4px 12px;
                background: #00ff88;
                color: #0a0e17;
                border: none;
                border-radius: 3px;
                cursor: pointer;
                font-size: 11px;
                font-weight: 600;
                transition: all 0.3s ease;
            }
            .btn-unblock:hover { background: #00cc6a; }
            @media (max-width: 768px) {
                .header { padding: 15px 20px; flex-direction: column; gap: 10px; }
                .nav-links { justify-content: center; }
                table { font-size: 11px; }
                th, td { padding: 6px 8px; }
            }
        </style>
    </head>
    <body>
        <div class="header">
            <div>
                <h1>🎯 <span>Threat</span> Intelligence</h1>
                <div class="nav-links">
                    <a href="security_dashboard.jsp">📊 Dashboard</a>
                    <a href="threat_monitor.jsp" class="active">🎯 Threats</a>
                    <a href="audit_logs.jsp" class="<%= isViewer ? "disabled" : ""%>">📋 Audit Logs</a>
                    <a href="user_activity.jsp" class="<%= isViewer ? "disabled" : ""%>">👤 Users</a>
                    <a href="attack_simulator.jsp" class="<%= isViewer ? "disabled" : ""%>">🎮 Simulator</a>
                    <% if (isAdmin) { %>
                    <a href="admin_dashboard.jsp">⚙️ Admin</a>
                    <% }%>
                </div>
            </div>
            <div class="header-user">
                <span>👋 <%= fullName%></span>
                <a href="logout">Logout</a>
            </div>
        </div>

        <div class="container">
            <div class="threats-section">
                <% if (isViewer) { %>
                <div class="no-access">
                    <span class="icon">🔒</span>
                    <p>You do not have permission to view threats.</p>
                    <p class="sub">Please contact an administrator or analyst for access.</p>
                </div>
                <% } else {%>
                <h2>🎯 Threat Intelligence <span class="count">(<%= threats.size()%> threats)</span></h2>
                <% if (threats.isEmpty()) { %>
                <div class="no-access" style="padding:20px;">
                    <span class="icon" style="font-size:40px;">🛡️</span>
                    <p>No threats detected in the system.</p>
                    <p class="sub">Go to Attack Simulator to generate some threats!</p>
                </div>
                <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>IP Address</th>
                            <th>Threat Type</th>
                            <th>Severity</th>
                            <th>Country</th>
                            <th>Organization</th>
                            <th>Attack Count</th>
                            <th>Last Seen</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (ThreatIntelligence threat : threats) {%>
                        <tr>
                            <td><%= threat.getIpAddress()%></td>
                            <td><%= threat.getThreatType() != null ? threat.getThreatType() : "Unknown"%></td>
                            <td>
                                <span class="severity-badge severity-<%= threat.getSeverity()%>">
                                    <%= threat.getSeverity() != null ? threat.getSeverity().toUpperCase() : "UNKNOWN"%>
                                </span>
                            </td>
                            <td><%= threat.getCountry() != null ? threat.getCountry() : "Unknown"%></td>
                            <td><%= threat.getOrganization() != null ? threat.getOrganization() : "Unknown"%></td>
                            <td><%= threat.getAttackCount() != null ? threat.getAttackCount() : 0%></td>
                            <td><%= threat.getLastSeen() != null ? threat.getLastSeen() : "-"%></td>
                            <td class="blocked-<%= threat.isBlocked()%>">
                                <%= threat.isBlocked() ? "🚫 BLOCKED" : "✅ ACTIVE"%>
                            </td>
                            <td>
                                <form action="security/block" method="POST" style="display:inline;">
                                    <input type="hidden" name="ip" value="<%= threat.getIpAddress()%>">
                                    <input type="hidden" name="action" value="<%= threat.isBlocked() ? "unblock" : "block"%>">
                                    <button type="submit" class="<%= threat.isBlocked() ? "btn-unblock" : "btn-block"%>">
                                        <%= threat.isBlocked() ? "Unblock" : "Block"%>
                                    </button>
                                </form>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
                <% } %>
                <% }%>
            </div>
        </div>
    </body>
</html>