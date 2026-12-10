package ejb.sb;

import ejb.bl.ThreatIntelligence;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

@Stateless
public class ThreatIntelligenceFacade extends AbstractFacade<ThreatIntelligence> implements ThreatIntelligenceFacadeLocal {

    @PersistenceContext(unitName = "SecurityPU")
    private EntityManager em;

    @Override
    protected EntityManager getEntityManager() {
        return em;
    }

    public ThreatIntelligenceFacade() {
        super(ThreatIntelligence.class);
    }
}