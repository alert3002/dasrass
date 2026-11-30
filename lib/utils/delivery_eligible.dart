import 'passenger_car.dart';
import 'real_estate_profiles.dart';
import 'services_profiles.dart';
import 'transport_profiles.dart';
import 'work_profiles.dart';

/// Доставка: есть/нет — ба ғайр аз Недвижимость, Работа, Услуги,
/// легковые автомобили ва коммерческий транспорт.
bool isDeliveryEligibleContext(
  String? categorySlug,
  String? subcategorySlug, [
  List<String> subcategoryPathSlugs = const [],
]) {
  if (isRealEstateCategory(categorySlug)) return false;
  if (isWorkCategory(categorySlug)) return false;
  if (isServicesCategory(categorySlug)) return false;
  if (isPassengerCarContext(categorySlug, subcategorySlug, subcategoryPathSlugs)) {
    return false;
  }
  if (isCommercialTransportContext(
    categorySlug,
    subcategorySlug,
    subcategoryPathSlugs,
  )) {
    return false;
  }
  return true;
}

String deliveryFormValue(bool hasDelivery) => hasDelivery ? '1' : '0';

bool adHasDelivery(Map<String, dynamic>? ad) {
  final v = ad?['has_delivery'];
  return v == true || v == 1 || v == '1';
}
