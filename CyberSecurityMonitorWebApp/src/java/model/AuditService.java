package model;

import ejb.sb.AuditLogFacadeLocal;
import ejb.bl.AuditLog;
import ejb.bl.User;
import javax.ejb.EJB;
import javax.ejb.Stateless;
import java.util.Date;
import java.util.List;

@Stateless
public class AuditService {

    @EJB
    private AuditLogFacadeLocal auditLogFacade;

    public void log(User user, String action, String description, String ip, String userAgent, String status, String severity) {
        AuditLog log = new AuditLog();
        log.setUser(user);
        log.setAction(action);
        log.setDescription(description);
        log.setIpAddress(ip);
        log.setUserAgent(userAgent);
        log.setStatus(status);
        log.setSeverity(severity);
        log.setTimestamp(new Date());
        auditLogFacade.create(log);
    }

    public List<AuditLog> getAllLogs() {
        List<AuditLog> logs = auditLogFacade.findAll();
        logs.sort((l1, l2) -> l2.getTimestamp().compareTo(l1.getTimestamp()));
        return logs;
    }

    public List<AuditLog> getLogsByUser(User user) {
        List<AuditLog> all = auditLogFacade.findAll();
        List<AuditLog> userLogs = new java.util.ArrayList<>();
        for (AuditLog log : all) {
            if (log.getUser() != null && user.getId().equals(log.getUser().getId())) {
                userLogs.add(log);
            }
        }
        userLogs.sort((l1, l2) -> l2.getTimestamp().compareTo(l1.getTimestamp()));
        return userLogs;
    }

    public long countLogsByStatus(String status) {
        List<AuditLog> all = auditLogFacade.findAll();
        long count = 0;
        for (AuditLog log : all) {
            if (status.equals(log.getStatus())) {
                count++;
            }
        }
        return count;
    }

    public long countFailedLoginsLastHour() {
        List<AuditLog> all = auditLogFacade.findAll();
        long count = 0;
        Date oneHourAgo = new Date(System.currentTimeMillis() - 3600000);
        for (AuditLog log : all) {
            if ("failure".equals(log.getStatus())
                    && "Failed Login".equals(log.getAction())
                    && log.getTimestamp().after(oneHourAgo)) {
                count++;
            }
        }
        return count;
    }
}
