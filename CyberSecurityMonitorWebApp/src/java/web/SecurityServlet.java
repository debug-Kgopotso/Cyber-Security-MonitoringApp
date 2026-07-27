package web;

import model.SecurityService;
import ejb.bl.SecurityEvent;
import javax.ejb.EJB;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet("/security/*")
public class SecurityServlet extends HttpServlet {

    @EJB
    private SecurityService securityService;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getPathInfo();
        String ip = request.getParameter("ip");
        String action = request.getParameter("action");

        if (ip == null || ip.isEmpty()) {
            response.sendRedirect("../threat_monitor.jsp");
            return;
        }

        if ("/block".equals(path)) {
            if ("block".equals(action)) {
                securityService.blockIP(ip);
            } else if ("unblock".equals(action)) {
                securityService.unblockIP(ip);
            }
            response.sendRedirect("../threat_monitor.jsp");

        } else if ("/block_from_simulator".equals(path)) {
            securityService.blockIP(ip);
            for (SecurityEvent event : securityService.getAllEvents()) {
                if (ip.equals(event.getSourceIp())) {
                    event.setStatus("blocked");
                    securityService.createEvent(event);
                }
            }
            response.sendRedirect("../attack_simulator.jsp?blocked=1");

        } else {
            response.sendRedirect("../threat_monitor.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getPathInfo();
        String ip = request.getParameter("ip");

        if (ip == null || ip.isEmpty()) {
            response.sendRedirect("../threat_monitor.jsp");
            return;
        }

        if ("/block".equals(path)) {
            securityService.blockIP(ip);
            response.sendRedirect("../threat_monitor.jsp");
        } else {
            response.sendRedirect("../threat_monitor.jsp");
        }
    }
}
