import 'package:hive_flutter/hive_flutter.dart';

class HiveSetup {
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Aquí registraremos los adaptadores generados posteriormente
    // Hive.registerAdapter(ProductAdapter());
    // Hive.registerAdapter(CustomerAdapter());
    // Hive.registerAdapter(VisitAdapter());
    
    // Abrir cajas (boxes) base
    await Hive.openBox('settings');
    await Hive.openBox('catalog');
    await Hive.openBox('customers');
    await Hive.openBox('offline_visits');
    await Hive.openBox('offline_orders');
    await Hive.openBox('offline_payments');
    await Hive.openBox('visit_concepts');
  }

  static Box get settingsBox => Hive.box('settings');
  static Box get catalogBox => Hive.box('catalog');
  static Box get customersBox => Hive.box('customers');
  static Box get offlineVisitsBox => Hive.box('offline_visits');
  static Box get offlineOrdersBox => Hive.box('offline_orders');
  static Box get offlinePaymentsBox => Hive.box('offline_payments');
  static Box get visitConceptsBox => Hive.box('visit_concepts');
}
