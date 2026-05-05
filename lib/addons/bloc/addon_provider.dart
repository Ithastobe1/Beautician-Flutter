import 'dart:async';
import 'package:flutter/material.dart';
import '../../cart_data/cart_data_provider.dart';
import '../../presentation/Service/model/addon_datum.dart';
import '../../presentation/Service/model/shopping_repo.dart';

class AddonProvider extends ChangeNotifier {
  final ShoppingRepository shoppingRepository;
  final CartDataProvider cartDataProvider;

  AddonProvider(
      {required this.shoppingRepository, required this.cartDataProvider}) {
    loadAddons();
  }

  List<AddonDatum> _addonList = [];
  bool _isLoading = false;
  bool _hasError = false;

  List<AddonDatum> get addonList => _addonList;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  // Load addons
  Future<void> loadAddons() async {
    _isLoading = true;
    _hasError = false;
    notifyListeners();

    try {
      final addons = await shoppingRepository.loadAddonItems();
      _addonList = [...addons];
    } catch (_) {
      _hasError = true;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add addon
  Future<void> addAddon(AddonDatum item) async {
    try {
      if (item.name != null && item.name == "I don't require any add-ons") {
        _addonList.clear();
        await shoppingRepository.addAddonToCart(null);
      } else {
        await shoppingRepository.addAddonToCart(item);
        _addonList.add(item);
      }
      cartDataProvider.updateCart();
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  // Remove addon
  Future<void> removeAddon(AddonDatum item) async {
    try {
      await shoppingRepository.removeAddonFromCart(item);
      _addonList.remove(item);
      cartDataProvider.updateCart();
      notifyListeners();
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  // Check if an addon is selected
  bool isAddonSelected(AddonDatum addon) {
    return _addonList.contains(addon);
  }
}
