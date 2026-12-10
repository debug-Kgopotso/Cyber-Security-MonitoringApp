package ejb.sb;

import ejb.bl.SecurityEvent;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

@Stateless
public class SecurityEventFacade extends AbstractFacade<SecurityEvent> implements SecurityEventFacadeLocal {

    @PersistenceContext(unitName = "SecurityPU")
    private EntityManager em;

    @Override
    protected EntityManager getEntityManager() {
        return em;
    }

    public SecurityEventFacade() {
        super(SecurityEvent.class);
    }
}