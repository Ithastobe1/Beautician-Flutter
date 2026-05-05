import 'dart:async';
import 'package:beautician/cart_data/cart_data_provider.dart';
import 'package:flutter/material.dart';

import '../coupon/coupon_data.dart';
import '../presentation/Service/model/service_packages.dart';
import '../presentation/Service/model/shopping_repo.dart';
import '../presentation/Service/ui/cart.dart';

class CartProvider extends ChangeNotifier {
  final ShoppingRepository shoppingRepository;
  final CartDataProvider cartDataProvider;

  CartProvider(
      {required this.shoppingRepository, required this.cartDataProvider}) {
    loadCart();
  }

  // Initial cart state
  Cart _cart = Cart(items: {});
  bool _isLoading = true;
  bool _hasError = false;
  Coupons? coupons;

  Cart get cart => _cart;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  // Load cart items and coupons
  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();

    try {
      final items = await shoppingRepository.loadCartItems();
      _cart = Cart(items: {...items});
      coupons = await shoppingRepository.dioClient.getCoupons();
      coupons?.couponData?.sort((a, b) =>
          a.minimumPurchaseAmount!.toInt() - b.minimumPurchaseAmount!.toInt());
    } catch (error) {
      _hasError = true;
      print(error.toString());
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add item to cart
  Future<void> addItem(ServicePackage item) async {
    try {
      await shoppingRepository.addItemToCart(item);
      _cart.items[item] = 1 + (_cart.items[item] ?? 0);
      cartDataProvider.updateCart();
      notifyListeners();
    } catch (error) {
      _hasError = true;
      print(error.toString());
      notifyListeners();
    }
  }

  // Remove item from cart
  Future<void> removeItem(ServicePackage item) async {
    try {
      await shoppingRepository.removeItemFromCart(item);

      if (_cart.items[item] != null && _cart.items[item]! > 1) {
        _cart.items[item] = (_cart.items[item] ?? 0) - 1;
      } else if (_cart.items[item] != null && _cart.items[item]! == 1) {
        _cart.items.remove(item);
      }

      cartDataProvider.updateCart();
      notifyListeners();
    } catch (error) {
      _hasError = true;
      print(error.toString());
      notifyListeners();
    }
  }

  // Clear the cart
  Future<void> clearCart() async {
    try {
      await shoppingRepository.clearCart();
      _cart = Cart(items: {});
      cartDataProvider.isWalletEnabled =
          true; // Assuming wallet should be enabled
      cartDataProvider.updateCart();
      notifyListeners();
    } catch (error) {
      _hasError = true;
      print(error.toString());
      notifyListeners();
    }
  }

  // Get upcoming discount based on price
  CouponData getUpcomingDiscount(num price) {
    CouponData discount = CouponData.empty;

    coupons?.couponData?.forEach((element) {
      if (element.minimumPurchaseAmount! > price) discount = element;
    });

    return discount;
  }
}
