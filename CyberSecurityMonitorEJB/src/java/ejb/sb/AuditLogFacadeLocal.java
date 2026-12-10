package ejb.sb;

import ejb.bl.AuditLog;
import java.util.List;
import javax.ejb.Local;

@Local
public interface AuditLogFacadeLocal {

    void create(AuditLog auditLog);

    void edit(AuditLog auditLog);

    void remove(AuditLog auditLog);

    AuditLog find(Object id);

    List<AuditLog> findAll();

    List<AuditLog> findRange(int[] range);

    int count();
}
