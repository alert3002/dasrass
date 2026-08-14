// «Одежда и вещи»:
// — Мужская / Женская / Обувь — полный набор.
// — Остальные — только Город, Цена, Состояние.

String _norm(String? slug) => (slug ?? '').trim().toLowerCase();

List<String> _buildSlugList(
  String? categorySlug,
  String? subcategorySlug,
  List<String> subcategoryPathSlugs,
) {
  final path = subcategoryPathSlugs;
  return {
    if (_norm(subcategorySlug).isNotEmpty) _norm(subcategorySlug),
    ...path.reversed.map(_norm).where((s) => s.isNotEmpty),
    if (_norm(categorySlug).isNotEmpty) _norm(categorySlug),
  }.toList();
}

bool isClothingCategory(String? categorySlug) {
  final s = _norm(categorySlug);
  return s.contains('odezhda') ||
      s.contains('odezhda-i-vesh') ||
      s.contains('odezhda-i-veshi') ||
      s.contains('veshch') ||
      s.contains('veshi');
}

/// Мужская / женская / обувь — полный набор.
bool isClothingCoreBoardSlug(String slug) {
  final s = _norm(slug);
  if (s.isEmpty) return false;
  if (s.contains('muzhskaya') && s.contains('odezhd')) return true;
  if (s.contains('zhenskaya') && s.contains('odezhd')) return true;
  if (s == 'obuv' ||
      s.startsWith('obuv-') ||
      (s.contains('obuv') && !s.contains('avto'))) {
    return true;
  }
  return false;
}

bool isClothingCoreBoardContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  if (!isClothingCategory(categorySlug)) return false;
  final slugs = _buildSlugList(categorySlug, subcategorySlug, subcategoryPathSlugs);
  return slugs.any(isClothingCoreBoardSlug);
}

const _clothingSimpleExact = {
  'aksessuary-sharfy-golovnye-ubory',
  'chasy-i-ukrasheniya',
  'dlya-svadba',
  'parfyumeriya-i-kosmetika',
};

bool isClothingAccessoryBoardSlug(String slug) {
  final s = _norm(slug);
  if (s.isEmpty || isClothingCoreBoardSlug(s)) return false;
  if (_clothingSimpleExact.contains(s)) return true;
  return s.contains('aksessuary-sharfy') ||
      s.contains('sharfy-golovnye') ||
      s.contains('golovnye-ubor') ||
      s.contains('chasy-i-ukrashen') ||
      s.startsWith('chasy-i-ukrasheniya-') ||
      s == 'dlya-svadba' ||
      s.contains('dlya-svad') ||
      s.contains('parfyumer') ||
      s.contains('kosmetik') ||
      s.contains('yuvelir') ||
      s.contains('ukrashen');
}

bool isClothingAccessoryBoardContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  return isClothingSimpleBoardContext(
    categorySlug,
    subcategorySlug,
    subcategoryPathSlugs,
  );
}

bool isClothingBoardSlug(String slug) => isClothingCoreBoardSlug(slug);

bool isClothingBoardContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  return isClothingCoreBoardContext(
    categorySlug,
    subcategorySlug,
    subcategoryPathSlugs,
  );
}

/// Остальные подкатегории: только Состояние.
bool isClothingSimpleBoardContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  return isClothingCategory(categorySlug) &&
      !isClothingCoreBoardContext(
        categorySlug,
        subcategorySlug,
        subcategoryPathSlugs,
      );
}
