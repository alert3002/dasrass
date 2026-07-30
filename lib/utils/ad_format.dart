import 'package:intl/intl.dart';

final _structuredSpecPrefix = RegExp(
  r'^\s*(?:Состояние|Тип товара|Тип материала|Тип оборудования|Тип|Вид услуги|Вид работ|Вид бизнеса|Вид растения|Вид / порода|Вид|Регион / зона|Регион выезда|Регион|Опыт / стаж|Опыт|Срок выполнения|Срок|Стаж вождения|Маршрут / зона|Район / город|Языки|Память|RAM|Размер|Игрушки|Материал|Цвет|Объём / количество|Объём|Марка / модель|Марка|Модель|Порода|Возраст|Пол|Инструмент|Доход / оборот|Событие|Дата|Кузов|Цена)\s*:',
  caseSensitive: false,
);

String stripStructuredSpecsFromDescription(String? description) {
  var text = (description ?? '').trim();
  final wpMeta = RegExp(
    r'---\s*wp-meta\s*---',
    caseSensitive: false,
  ).firstMatch(text);
  if (wpMeta != null) {
    text = text.substring(0, wpMeta.start).trim();
  }
  return text
      .split('\n')
      .where((line) => !_structuredSpecPrefix.hasMatch(line))
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

/// Медиа с API часто `http://api.dasrass.com/...` — на Android нужен HTTPS.
String normalizeMediaUrl(String? raw) {
  var url = (raw ?? '').trim();
  if (url.isEmpty) return '';

  if (url.startsWith('http://api.dasrass.com')) {
    return 'https://${url.substring('http://'.length)}';
  }
  if (url.startsWith('http://api.dastrass.com')) {
    return url
        .replaceFirst('http://', 'https://')
        .replaceFirst('api.dastrass.com', 'api.dasrass.com');
  }

  try {
    final u = Uri.parse(url);
    final host = u.host.toLowerCase();
    if (host == '127.0.0.1' || host == 'localhost' || host == '10.0.2.2') {
      final path = u.path;
      if (path.startsWith('/media')) {
        return 'https://api.dasrass.com$path';
      }
    }
  } catch (_) {}

  if (url.startsWith('/media/')) {
    return 'https://api.dasrass.com$url';
  }

  return url;
}

/// Формат нарх дар рӯйхатҳо: 0 → «договорная», TJS → «c».
String formatAdListingPrice(
  dynamic price,
  String currency, {
  bool homeStyle = false,
}) {
  final n = num.tryParse('$price') ?? 0;
  if (n == 0) return 'договорная';
  final cur = currency.trim().toUpperCase();
  final formatted = NumberFormat.decimalPattern('ru_RU').format(n);
  if (cur.isEmpty || cur == 'TJS') return '$formatted c';
  return '$formatted ${currency.trim()}';
}

/// URL-и асосии сурат аз `image_url` ё массиви `images`.
String resolveAdImageUrl(Map<String, dynamic> ad) {
  final direct = normalizeMediaUrl('${ad['image_url'] ?? ''}');
  if (direct.isNotEmpty) return direct;

  final images = ad['images'];
  if (images is List && images.isNotEmpty) {
    final first = images.first;
    if (first is String) {
      final s = normalizeMediaUrl(first);
      if (s.isNotEmpty) return s;
    }
    if (first is Map) {
      final m = Map<String, dynamic>.from(first);
      final u = normalizeMediaUrl(
        '${m['image_url'] ?? m['url'] ?? m['src'] ?? ''}',
      );
      if (u.isNotEmpty) return u;
    }
  }
  return '';
}

/// Объявление с фото для ленты и карточек (App Store 2.1(a)).
bool adHasListingPhoto(Map<String, dynamic> ad) =>
    resolveAdImageUrl(ad).isNotEmpty;

List<Map<String, dynamic>> adsWithListingPhotos(Iterable<dynamic> ads) {
  final out = <Map<String, dynamic>>[];
  final seen = <String>{};
  for (final item in ads) {
    if (item is! Map) continue;
    final m = Map<String, dynamic>.from(item);
    final id = '${m['id'] ?? ''}'.trim();
    if (id.isNotEmpty && !seen.add(id)) continue;
    if (adHasListingPhoto(m)) out.add(m);
  }
  return out;
}
