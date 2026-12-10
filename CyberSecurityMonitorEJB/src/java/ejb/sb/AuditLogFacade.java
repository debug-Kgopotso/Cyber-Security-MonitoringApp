package ejb.sb;

import ejb.bl.AuditLog;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

@Stateless
public class AuditLogFacade extends AbstractFacade<AuditLog> implements AuditLogFacadeLocal {

    @PersistenceContext(unitName = "SecurityPU")
    private EntityManager em;

    @Override
    protected EntityManager getEntityManager() {
        return em;
    }

    public AuditLogFacade() {
        super(AuditLog.class);
    }
}