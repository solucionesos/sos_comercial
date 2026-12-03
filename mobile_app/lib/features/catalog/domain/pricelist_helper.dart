import 'dart:convert';

import '../../../core/database/app_database.dart';

class PricelistHelper {
  /// Calcula el precio unitario efectivo de un producto según la tarifa asignada al cliente.
  static double computeUnitPrice({
    required Product product,
    required double quantity,
    Pricelist? pricelist,
  }) {
    if (pricelist == null) return product.listPrice;

    try {
      final rawItems = jsonDecode(pricelist.itemsJson);
      if (rawItems is! List) return product.listPrice;

      for (final entry in rawItems) {
        if (entry is! Map) continue;
        final minQty = (entry['min_quantity'] as num?)?.toDouble() ?? 0.0;
        if (quantity < minQty) continue;

        final appliedOn = (entry['applied_on'] ?? '').toString();
        final matches = (appliedOn == '0_product_variant' &&
                (entry['product_id'] as num?)?.toInt() == product.id) ||
            (appliedOn == '1_product' &&
                (entry['product_tmpl_id'] as num?)?.toInt() == product.productTmplId) ||
            (appliedOn == '2_product_category' &&
                (entry['categ_id'] as num?)?.toInt() == product.categoryId) ||
            appliedOn == '3_global';

        if (!matches) continue;

        final compute = (entry['compute_price'] ?? 'fixed').toString();
        if (compute == 'fixed') {
          return (entry['fixed_price'] as num?)?.toDouble() ?? product.listPrice;
        } else if (compute == 'percentage') {
          final pct = (entry['percent_price'] as num?)?.toDouble() ?? 0.0;
          return product.listPrice * (1.0 - (pct / 100.0));
        }
      }
    } catch (_) {
      return product.listPrice;
    }

    return product.listPrice;
  }

  /// Retorna porcentaje total de impuestos del producto (ej. 19.0 para IVA 19%).
  static double totalTaxPercent(Product product) {
    try {
      final raw = jsonDecode(product.taxesJson);
      if (raw is! List) return 0.0;
      double total = 0.0;
      for (final item in raw) {
        if (item is Map) {
          total += (item['amount'] as num?)?.toDouble() ?? 0.0;
        }
      }
      return total;
    } catch (_) {
      return 0.0;
    }
  }
}
