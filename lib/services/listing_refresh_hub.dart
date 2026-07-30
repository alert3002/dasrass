import 'package:flutter/foundation.dart';

/// Сигнал барои навсозии лента / категорияҳо пас аз публикация.
class ListingRefreshHub extends ChangeNotifier {
  ListingRefreshHub._();
  static final ListingRefreshHub instance = ListingRefreshHub._();

  int _epoch = 0;
  int get epoch => _epoch;

  String? _lastAdId;
  String? get lastAdId => _lastAdId;

  void bump({String? adId}) {
    _epoch++;
    _lastAdId = adId;
    notifyListeners();
  }
}
