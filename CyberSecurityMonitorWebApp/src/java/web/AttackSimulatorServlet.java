package web;

import model.SecurityService;
import ejb.bl.SecurityEvent;
import ejb.bl.ThreatIntelligence;
import javax.ejb.EJB;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.Random;

@WebServlet("/simulate/*")
public class AttackSimulatorServlet extends HttpServlet {

    @EJB
    private SecurityService securityService;

    private Random random = new Random();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getPathInfo();

        if ("/block".equals(action)) {
            String ip = request.getParameter("ip");
            if (ip != null && !ip.isEmpty()) {
                securityService.blockIP(ip);
            }
            response.sendRedirect("../attack_simulator.jsp?blocked=1");
            return;
        }

        if ("/generate".equals(action)) {
            SecurityEvent event = securityService.generateFakeAttack();
            createThreatFromEvent(event);
            response.sendRedirect("../attack_simulator.jsp?success=1");

        } else if ("/generate_multiple".equals(action)) {
            String countParam = request.getParameter("count");
            int count = countParam != null ? Integer.parseInt(countParam) : 5;
            for (int i = 0; i < count; i++) {
                SecurityEvent event = securityService.generateFakeAttack();
                createThreatFromEvent(event);
            }
            response.sendRedirect("../attack_simulator.jsp?success=2");

        } else if ("/trigger".equals(action)) {
            String attackType = request.getParameter("type");
            triggerSpecificAttack(attackType);
            response.sendRedirect("../security_dashboard.jsp?attackTriggered=1");

        } else {
            response.sendRedirect("../attack_simulator.jsp");
        }
    }

    private void createThreatFromEvent(SecurityEvent event) {
        ThreatIntelligence threat = new ThreatIntelligence();
        threat.setIpAddress(event.getSourceIp());
        threat.setThreatType(event.getEventType());
        threat.setSeverity(event.getThreatLevel());

        String[] countries = {"US", "CN", "RU", "UK", "DE", "FR", "Unknown"};
        String[] orgs = {"Unknown", "Botnet Network", "Malware C2", "Cyber Crime Group", "APT Group"};
        threat.setCountry(countries[random.nextInt(countries.length)]);
        threat.setOrganization(orgs[random.nextInt(orgs.length)]);

        securityService.createThreat(threat);
    }

    private void triggerSpecificAttack(String attackType) {
        if ("ddos".equals(attackType)) {
            for (int i = 0; i < 5; i++) {
                SecurityEvent event = new SecurityEvent();
                event.setEventType("DDoS Attack");
                event.setSourceIp("198.51.100." + (20 + random.nextInt(30)));
                event.setThreatLevel("critical");
                event.setDescription("Large scale DDoS attack detected - " + (i + 1) + " of 5");
                event.setFake(true);
                securityService.createEvent(event);

                ThreatIntelligence threat = new ThreatIntelligence();
                threat.setIpAddress(event.getSourceIp());
                threat.setThreatType("DDoS Attack");
                threat.setSeverity("critical");
                threat.setCountry("CN");
                threat.setOrganization("DDoS Botnet Network");
                securityService.createThreat(threat);
            }
        } else if ("malware".equals(attackType)) {
            String[] malwareTypes = {"Ransomware", "Trojan", "Spyware"};
            for (int i = 0; i < 3; i++) {
                SecurityEvent event = new SecurityEvent();
                event.setEventType("Malware Detected");
                event.setSourceIp("203.0.113." + (10 + random.nextInt(50)));
                event.setThreatLevel("high");
                event.setDescription(malwareTypes[i] + " malware detected on endpoint");
                event.setFake(true);
                securityService.createEvent(event);

                ThreatIntelligence threat = new ThreatIntelligence();
                threat.setIpAddress(event.getSourceIp());
                threat.setThreatType(malwareTypes[i]);
                threat.setSeverity("high");
                threat.setCountry("RU");
                threat.setOrganization("Cyber Crime Group");
                securityService.createThreat(threat);
            }
        } else if ("bruteforce".equals(attackType)) {
            for (int i = 0; i < 8; i++) {
                SecurityEvent event = new SecurityEvent();
                event.setEventType("Brute Force");
                event.setSourceIp("192.168.1." + (100 + random.nextInt(50)));
                event.setThreatLevel("medium");
                event.setDescription("Brute force attack detected on SSH port " + (22 + i));
                event.setFake(true);
                securityService.createEvent(event);
            }
        }
    }
}
