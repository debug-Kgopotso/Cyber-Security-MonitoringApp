package web;

import ejb.bl.User;
import model.UserService;
import model.AuditService;
import javax.ejb.EJB;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @EJB
    private UserService userService;
    
    @EJB
    private AuditService auditService;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String ipAddress = request.getRemoteAddr();
        String userAgent = request.getHeader("User-Agent");

        if (username == null || password == null || username.trim().isEmpty() || password.trim().isEmpty()) {
            response.sendRedirect("login.jsp?error=1");
            return;
        }

        User user = userService.findUserByUsername(username);
        
        if (user != null && userService.authenticate(username, password)) {
            userService.updateLastLogin(user.getId());
            auditService.log(user, "Login", "User logged in successfully", ipAddress, userAgent, "success", "info");
            
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getId());
            session.setAttribute("role", user.getRole());
            session.setAttribute("fullName", user.getFullName());

            response.sendRedirect("security_dashboard.jsp");
        } else {
            if (user != null) {
                userService.incrementFailedAttempts(user.getId());
                auditService.log(user, "Failed Login", "Invalid password attempt", ipAddress, userAgent, "failure", "medium");
            } else {
                auditService.log(null, "Failed Login", "Unknown user attempted login: " + username, ipAddress, userAgent, "failure", "medium");
            }
            response.sendRedirect("login.jsp?error=1");
        }
    }
}