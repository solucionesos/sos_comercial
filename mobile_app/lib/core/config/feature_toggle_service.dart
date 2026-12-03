class FeatureToggleService {
  // En memoria por ahora. Esto se poblará desde Hive después del Login en Odoo.
  final Map<String, bool> _activeFeatures = {
    'catalog': true,
    'customers': true,
    'visits': false, // Ejemplo: Visitas desactivadas para este usuario
    'orders': true,
    'payments': true,
  };

  void updateFeatures(Map<String, bool> newFeatures) {
    _activeFeatures.clear();
    _activeFeatures.addAll(newFeatures);
    // TODO: Guardar configuración en Hive para acceso Offline
  }

  bool isFeatureEnabled(String featureName) {
    return _activeFeatures[featureName] ?? false;
  }
}
