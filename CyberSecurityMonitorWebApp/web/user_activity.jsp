<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="ejb.bl.User" %>
<%@ page import="model.UserService" %>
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
    Long userId = loggedInUser.getId();

    InitialContext ctx = new InitialContext();
    UserService userService = (UserService) ctx.lookup("java:global/CyberSecurityMonitorWebApp/UserService");

    boolean isAdmin = "admin".equals(role);
    boolean isAnalyst = "analyst".equals(role);
    boolean isViewer = "viewer".equals(role);

    List<User> users = new java.util.ArrayList<User>();

    if (isAdmin || isAnalyst) {
        users = userService.findAllUsers();
    } else if (isViewer) {
        users.add(loggedInUser);
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>User Activity</title>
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

            .users-section {
                background: linear-gradient(135deg, #0d1b2a, #1b2838);
                border-radius: 10px;
                border: 1px solid #1a2a3a;
                padding: 20px;
            }
            .users-section h2 { color: #00ff88; font-size: 18px; margin-bottom: 15px; }
            .users-section h2 .count { color: #7a8a9a; font-size: 14px; font-weight: normal; }
            .viewer-note {
                color: #ffd93d;
                font-size: 13px;
                margin-bottom: 15px;
                padding: 10px;
                background: rgba(255,217,61,0.1);
                border-radius: 5px;
                border-left: 3px solid #ffd93d;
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
            td { padding: 10px 12px; border-bottom: 1px solid #0d1b2a; font-size: 13px; }
            .role-badge {
                padding: 3px 10px;
                border-radius: 20px;
                font-size: 11px;
                font-weight: 600;
            }
            .role-admin { background: #ff6b6b; color: #0a0e17; }
            .role-analyst { background: #ffd93d; color: #0a0e17; }
            .role-viewer { background: #4d96ff; color: white; }
            .status-active { color: #00ff88; }
            .status-inactive { color: #ff6b6b; }
            .status-locked { color: #ffa94d; }
            .no-data {
                text-align: center;
                padding: 40px;
                color: #7a8a9a;
            }
            .no-data .icon { font-size: 48px; display: block; margin-bottom: 10px; }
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
                <h1>👤 <span>User</span> Activity</h1>
                <div class="nav-links">
                    <a href="security_dashboard.jsp">📊 Dashboard</a>
                    <a href="threat_monitor.jsp" class="<%= isViewer ? "disabled" : ""%>">🎯 Threats</a>
                    <a href="audit_logs.jsp" class="<%= isViewer ? "disabled" : ""%>">📋 Audit Logs</a>
                    <a href="user_activity.jsp" class="active">👤 Users</a>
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
            <div class="users-section">
                <h2>👤 <%= isViewer ? "Your Profile" : "Active Users"%> <span class="count">(<%= users.size()%> users)</span></h2>
                <% if (isViewer) { %>
                <div class="viewer-note">👁️ You are viewing only your own user profile.</div>
                <% } %>

                <% if (users.isEmpty()) { %>
                <div class="no-data">
                    <span class="icon">👤</span>
                    <p>No users found</p>
                </div>
                <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>Username</th>
                            <th>Full Name</th>
                            <th>Email</th>
                            <th>Role</th>
                            <th>Password Strength</th>
                            <th>Failed Logins</th>
                            <th>Status</th>
                            <th>Last Login</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (User user : users) {%>
                        <tr>
                            <td><%= user.getUsername()%></td>
                            <td><%= user.getFullName()%></td>
                            <td><%= user.getEmail()%></td>
                            <td>
                                <span class="role-badge role-<%= user.getRole()%>">
                                    <%= user.getRole() != null ? user.getRole().toUpperCase() : "UNKNOWN"%>
                                </span>
                            </td>
                            <td><%= user.getPasswordStrength() != null ? user.getPasswordStrength().toUpperCase() : "UNKNOWN"%></td>
                            <td><%= user.getFailedLoginAttempts() != null ? user.getFailedLoginAttempts() : 0%></td>
                            <td>
                                <% if (!user.isActive()) { %>
                                <span class="status-inactive">❌ Inactive</span>
                                <% } else if (user.isLocked()) { %>
                                <span class="status-locked">🔒 Locked</span>
                                <% } else { %>
                                <span class="status-active">✅ Active</span>
                                <% }%>
                            </td>
                            <td><%= user.getLastLogin() != null ? user.getLastLogin() : "Never"%></td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
                <% }%>
            </div>
        </div>
    </body>
</html>