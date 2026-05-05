import 'package:flutter/cupertino.dart';

import '../model/service_packages.dart';

class Cart with ChangeNotifier {
  Cart({this.items = const <ServicePackage, int>{}});

  Map<ServicePackage, int> items;

  int getTotalQuantity() {
    int total = 0;
    for (var v in items.entries) {
      total += v.value;
    }
    return total;
  }
}
