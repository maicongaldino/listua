import 'dart:convert';

import 'package:http/http.dart' as http;

/// Valida códigos EAN/UPC e consulta opcionalmente o Open Food Facts para sugerir o nome do produto.
class BarcodeLookupService {
  BarcodeLookupService({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  static String sanitize(String raw) => raw.replaceAll(RegExp(r'\D'), '');

  static bool isValidCode(String raw) {
    final digits = sanitize(raw);
    return digits.length >= 8 && digits.length <= 14;
  }

  Future<String?> lookupProductName(String rawCode) async {
    final code = sanitize(rawCode);
    if (!isValidCode(code)) return null;

    try {
      final response = await _http
          .get(
            Uri.parse(
              'https://world.openfoodfacts.org/api/v2/product/$code.json?fields=product_name,product_name_pt,brands',
            ),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode != 200) return null;
      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic>) return null;
      final product = json['product'];
      if (product is! Map<String, dynamic>) return null;

      final ptName = (product['product_name_pt'] as String?)?.trim();
      final name = (product['product_name'] as String?)?.trim();
      final brand = (product['brands'] as String?)?.trim();
      final bestName = (ptName != null && ptName.isNotEmpty) ? ptName : name;
      if (bestName == null || bestName.isEmpty) return null;

      if (brand != null && brand.isNotEmpty && !bestName.toLowerCase().contains(brand.toLowerCase())) {
        return '$bestName ($brand)';
      }
      return bestName;
    } catch (_) {
      return null;
    }
  }
}
