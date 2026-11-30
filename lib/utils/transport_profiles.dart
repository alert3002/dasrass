// Профили транспорта — мисли frontend/src/utils/transportProfiles.js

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

const _partsCategorySlugs = {'zapchasti', 'oborudovanie-zapchasti-uslugi'};

bool _isPartsSlug(String slug) {
  final s = _norm(slug);
  if (s.isEmpty) return false;
  return s.contains('zapchast') ||
      s.contains('shiny') ||
      s.contains('disk') ||
      (s.contains('aksessuar') && s.contains('avto')) ||
      s.contains('prinadlezh') ||
      s == 'oborudovanie' ||
      s.contains('oborudovanie-zapchasti');
}

bool isMotoTransportContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  if (_norm(categorySlug) != 'transport') return false;
  final slugs = _buildSlugList(categorySlug, subcategorySlug, subcategoryPathSlugs);
  return slugs.any(
    (s) =>
        s.contains('moto-transport') ||
        s.contains('mototransport') ||
        (s.contains('moto') && !s.contains('legkovoy') && !s.contains('kommerch')) ||
        s.contains('mototehn') ||
        s.contains('moped') ||
        s.contains('skuter') ||
        s.contains('motocikl') ||
        s.contains('kvadrocikl') ||
        s.contains('motogruz'),
  );
}

bool isCommercialTransportSlug(String slug) {
  final s = _norm(slug);
  if (s.isEmpty) return false;
  const hints = [
    'komercheskiy-transport',
    'kommercheskiy-transport',
    'kommerchesk',
    'komerchesk',
    'selhoztehika',
    'selhoztehnika',
    'selhoz-teh',
    'selskohoz',
    'gruzovik',
    'stroitelnaya-spetstehnika',
    'spetstehnika',
    'spec-tehn',
    'spec_tehn',
  ];
  if (hints.any(s.contains)) {
    if (s.contains('mikroavtobus') || s.contains('motogruz')) return false;
    if (s.contains('avtobus') && s.contains('mikro')) return false;
    if (s.contains('zapchast')) return false;
    return true;
  }
  if (s.contains('avtobus') && !s.contains('mikro') && !s.contains('moto')) {
    return true;
  }
  return false;
}

/// Коммерческий транспорт: Сельхозтехника, Грузовик, Строительная спецтехника, Автобус.
bool isCommercialTransportContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  final slugs = _buildSlugList(categorySlug, subcategorySlug, subcategoryPathSlugs);
  if (slugs.isEmpty) return false;
  return slugs.any(isCommercialTransportSlug);
}

bool isPartsAccessoriesContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  final cat = _norm(categorySlug);
  if (_partsCategorySlugs.contains(cat)) return true;
  final slugs = _buildSlugList(categorySlug, subcategorySlug, subcategoryPathSlugs);
  return slugs.any(_isPartsSlug);
}

bool _isSimpleTransportListingSlug(String slug) {
  final s = _norm(slug);
  if (s.isEmpty) return false;
  return s == 'avtoservis-i-remont' ||
      s.contains('avtoservis') ||
      s.contains('avto-servis') ||
      s == 'printsepy-i-konteynery' ||
      s.contains('printsep') ||
      s.contains('pritsep') ||
      s.contains('pricep') ||
      s.contains('polupricep') ||
      s.contains('konteyner') ||
      s == 'drugoy-transport' ||
      s.contains('drugoy-transport');
}

/// Запчасти / автосервис / прицепы: в карточке только «Состояние».
bool isConditionOnlyTransportBoardContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
  String? categoryName,
  String? subcategoryName,
]) {
  if (isPartsAccessoriesContext(
        categorySlug,
        subcategorySlug,
        subcategoryPathSlugs,
      ) ||
      isSimpleTransportListingContext(
        categorySlug,
        subcategorySlug,
        subcategoryPathSlugs,
      )) {
    return true;
  }
  final names =
      '${categoryName ?? ''} ${subcategoryName ?? ''} ${categorySlug ?? ''} ${subcategorySlug ?? ''} ${subcategoryPathSlugs.join(' ')}'
          .toLowerCase();
  if (names.contains('запчаст') ||
      names.contains('принадлежн') ||
      names.contains('zapchast') ||
      names.contains('prinadlezh')) {
    return true;
  }
  if (names.contains('автосервис') ||
      names.contains('avtoservis') ||
      (names.contains('сервис') && names.contains('ремонт'))) {
    return true;
  }
  if (names.contains('прицеп') ||
      names.contains('контейнер') ||
      names.contains('pricep') ||
      names.contains('printsep') ||
      names.contains('pritsep') ||
      names.contains('konteyner')) {
    return true;
  }
  return false;
}

bool isSimpleTransportListingContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  if (_norm(categorySlug) != 'transport') return false;
  final slugs = _buildSlugList(categorySlug, subcategorySlug, subcategoryPathSlugs);
  return slugs.any(_isSimpleTransportListingSlug);
}

bool isCityPriceOnlyBoardContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  return isPartsAccessoriesContext(categorySlug, subcategorySlug, subcategoryPathSlugs) ||
      isSimpleTransportListingContext(categorySlug, subcategorySlug, subcategoryPathSlugs);
}
