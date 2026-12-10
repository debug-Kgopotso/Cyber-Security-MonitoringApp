package ejb.bl;

import java.io.Serializable;
import java.util.Date;
import javax.persistence.*;

@Entity
@Table(name = "THREAT_INTELLIGENCE")
public class ThreatIntelligence implements Serializable {

    private static final long serialVersionUID = 1L;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "THREAT_ID")
    private Long id;

    @Column(name = "IP_ADDRESS", nullable = false, length = 45)
    private String ipAddress;

    @Column(name = "THREAT_TYPE", length = 50)
    private String threatType;

    @Column(name = "SEVERITY", length = 20)
    private String severity;

    @Column(name = "COUNTRY", length = 100)
    private String country;

    @Column(name = "ORGANIZATION", length = 200)
    private String organization;

    @Column(name = "LAST_SEEN")
    @Temporal(TemporalType.TIMESTAMP)
    private Date lastSeen;

    @Column(name = "FIRST_SEEN")
    @Temporal(TemporalType.TIMESTAMP)
    private Date firstSeen;

    @Column(name = "ATTACK_COUNT")
    private Integer attackCount;

    @Column(name = "IS_BLOCKED")
    private boolean blocked;

    public ThreatIntelligence() {
        this.attackCount = 1;
        this.blocked = false;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getIpAddress() {
        return ipAddress;
    }

    public void setIpAddress(String ipAddress) {
        this.ipAddress = ipAddress;
    }

    public String getThreatType() {
        return threatType;
    }

    public void setThreatType(String threatType) {
        this.threatType = threatType;
    }

    public String getSeverity() {
        return severity;
    }

    public void setSeverity(String severity) {
        this.severity = severity;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public String getOrganization() {
        return organization;
    }

    public void setOrganization(String organization) {
        this.organization = organization;
    }

    public Date getLastSeen() {
        return lastSeen;
    }

    public void setLastSeen(Date lastSeen) {
        this.lastSeen = lastSeen;
    }

    public Date getFirstSeen() {
        return firstSeen;
    }

    public void setFirstSeen(Date firstSeen) {
        this.firstSeen = firstSeen;
    }

    public Integer getAttackCount() {
        return attackCount;
    }

    public void setAttackCount(Integer attackCount) {
        this.attackCount = attackCount;
    }

    public boolean isBlocked() {
        return blocked;
    }

    public void setBlocked(boolean blocked) {
        this.blocked = blocked;
    }
}
