package ejb.sb;

import ejb.bl.ThreatIntelligence;
import java.util.List;
import javax.ejb.Local;

@Local
public interface ThreatIntelligenceFacadeLocal {

    void create(ThreatIntelligence threatIntelligence);

    void edit(ThreatIntelligence threatIntelligence);

    void remove(ThreatIntelligence threatIntelligence);

    ThreatIntelligence find(Object id);

    List<ThreatIntelligence> findAll();

    List<ThreatIntelligence> findRange(int[] range);

    int count();
}
