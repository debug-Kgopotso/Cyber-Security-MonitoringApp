package model;

import ejb.sb.SecurityEventFacadeLocal;
import ejb.sb.ThreatIntelligenceFacadeLocal;
import ejb.bl.SecurityEvent;
import ejb.bl.ThreatIntelligence;
import javax.ejb.EJB;
import javax.ejb.Stateless;
import java.util.Date;
import java.util.List;
import java.util.Random;

@Stateless
public class SecurityService {

    @EJB
    private SecurityEventFacadeLocal securityEventFacade;

    @EJB
    private ThreatIntelligenceFacadeLocal threatIntelligenceFacade;

    private Random random = new Random();

    public SecurityEvent createEvent(SecurityEvent event) {
        event.setTimestamp(new Date());
        securityEventFacade.create(event);
        return event;
    }

    public List<SecurityEvent> getAllEvents() {
        List<SecurityEvent> events = securityEventFacade.findAll();
        events.sort((e1, e2) -> e2.getTimestamp().compareTo(e1.getTimestamp()));
        return events;
    }

    public List<SecurityEvent> getActiveEvents() {
        List<SecurityEvent> all = securityEventFacade.findAll();
        List<SecurityEvent> active = new java.util.ArrayList<>();
        for (SecurityEvent event : all) {
            if ("active".equals(event.getStatus()) || "investigating".equals(event.getStatus())) {
                active.add(event);
            }
        }
        active.sort((e1, e2) -> e2.getTimestamp().compareTo(e1.getTimestamp()));
        return active;
    }

    public long countEventsBySeverity(String severity) {
        List<SecurityEvent> all = securityEventFacade.findAll();
        long count = 0;
        for (SecurityEvent event : all) {
            if (severity.equals(event.getThreatLevel())) {
                count++;
            }
        }
        return count;
    }

    public ThreatIntelligence createThreat(ThreatIntelligence threat) {
        threat.setFirstSeen(new Date());
        threat.setLastSeen(new Date());
        threatIntelligenceFacade.create(threat);
        return threat;
    }

    public List<ThreatIntelligence> getAllThreats() {
        List<ThreatIntelligence> threats = threatIntelligenceFacade.findAll();
        threats.sort((t1, t2) -> {
            String s1 = t1.getSeverity() != null ? t1.getSeverity() : "low";
            String s2 = t2.getSeverity() != null ? t2.getSeverity() : "low";
            return s2.compareTo(s1);
        });
        return threats;
    }

    public void updateThreat(String ip) {
        List<ThreatIntelligence> threats = threatIntelligenceFacade.findAll();
        for (ThreatIntelligence threat : threats) {
            if (threat.getIpAddress().equals(ip)) {
                threat.setAttackCount(threat.getAttackCount() + 1);
                threat.setLastSeen(new Date());
                threatIntelligenceFacade.edit(threat);
                break;
            }
        }
    }

    public void blockIP(String ip) {
        List<ThreatIntelligence> threats = threatIntelligenceFacade.findAll();
        for (ThreatIntelligence threat : threats) {
            if (threat.getIpAddress().equals(ip)) {
                threat.setBlocked(true);
                threatIntelligenceFacade.edit(threat);
                break;
            }
        }
    }

    public void unblockIP(String ip) {
        List<ThreatIntelligence> threats = threatIntelligenceFacade.findAll();
        for (ThreatIntelligence threat : threats) {
            if (threat.getIpAddress().equals(ip)) {
                threat.setBlocked(false);
                threatIntelligenceFacade.edit(threat);
                break;
            }
        }
    }

    public SecurityEvent generateFakeAttack() {
        String[] eventTypes = {"Failed Login", "Suspicious Activity", "Malware Detected",
            "Brute Force", "Data Exfiltration", "Port Scan", "Phishing Attempt", "DDoS Attack"};
        String[] threatLevels = {"low", "medium", "high", "critical"};
        String[] sourceIps = {"10.0.0." + (100 + random.nextInt(155)),
            "192.168.1." + (1 + random.nextInt(254)),
            "203.0.113." + (1 + random.nextInt(100)),
            "198.51.100." + (1 + random.nextInt(100))};

        SecurityEvent event = new SecurityEvent();
        event.setEventType(eventTypes[random.nextInt(eventTypes.length)]);
        event.setSourceIp(sourceIps[random.nextInt(sourceIps.length)]);
        event.setThreatLevel(threatLevels[random.nextInt(threatLevels.length)]);
        event.setDescription("Automated attack simulation - " + event.getEventType());
        event.setFake(true);
        event.setTimestamp(new Date());

        securityEventFacade.create(event);
        return event;
    }

    public void createThreatFromEvent(SecurityEvent event) {
        ThreatIntelligence threat = new ThreatIntelligence();
        threat.setIpAddress(event.getSourceIp());
        threat.setThreatType(event.getEventType());
        threat.setSeverity(event.getThreatLevel());

        String[] countries = {"US", "CN", "RU", "UK", "DE", "FR", "Unknown"};
        String[] orgs = {"Unknown", "Botnet Network", "Malware C2", "Cyber Crime Group", "APT Group"};
        threat.setCountry(countries[random.nextInt(countries.length)]);
        threat.setOrganization(orgs[random.nextInt(orgs.length)]);

        threatIntelligenceFacade.create(threat);
    }
}
