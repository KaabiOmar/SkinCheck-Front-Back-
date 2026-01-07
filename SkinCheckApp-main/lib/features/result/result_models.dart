enum RiskLevel { benign, monitor, consult }

RiskLevel parseLabel(String label) {
  switch (label.toLowerCase()) {
    case 'benign': return RiskLevel.benign;
    case 'monitor': return RiskLevel.monitor;
    case 'consult': return RiskLevel.consult;
    default: return RiskLevel.monitor;
  }
}
