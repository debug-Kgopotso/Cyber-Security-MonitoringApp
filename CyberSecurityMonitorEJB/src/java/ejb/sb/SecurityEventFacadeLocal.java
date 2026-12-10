package ejb.sb;

import ejb.bl.SecurityEvent;
import java.util.List;
import javax.ejb.Local;

@Local
public interface SecurityEventFacadeLocal {

    void create(SecurityEvent securityEvent);

    void edit(SecurityEvent securityEvent);

    void remove(SecurityEvent securityEvent);

    SecurityEvent find(Object id);

    List<SecurityEvent> findAll();

    List<SecurityEvent> findRange(int[] range);

    int count();
}
