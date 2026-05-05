import 'dart:async';
import 'package:flutter/material.dart';
import '../coupon/coupon_data.dart';
import '../presentation/Service/model/cart_data.dart';
import '../repository/cart_data_repository.dart';
import '../repository/coupon_repository.dart';

class CartDataProvider with ChangeNotifier {
  final CartDataRepository cartDataRepository;

  CartDataProvider(this.cartDataRepository) {
    loadCartData();
  }

  CartData _cartData = CartData();
  bool isLoading = true;
  bool isWalletEnabled = true;
  bool hasError = false;

  CartData get cartData => _cartData;

  Future<void> loadCartData() async {
    isLoading = true;
    notifyListeners();

    try {
      _cartData = await cartDataRepository.loadItems();
      hasError = false;
    } catch (_) {
      hasError = true;
      _cartData = CartData();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateCart() async {
    if (isLoading) return;

    try {
      _cartData =
          await cartDataRepository.updateCart(_cartData, isWalletEnabled);
      notifyListeners();
    } catch (_) {
      hasError = true;
      notifyListeners();
    }
  }

  void updateBookingSlot(String bookingSlot) {
    if (isLoading) return;

    try {
      _cartData = cartDataRepository.updateBookingSlot(_cartData, bookingSlot);
      notifyListeners();
    } catch (_) {
      hasError = true;
      notifyListeners();
    }
  }

  Future<void> updateCoupon(CouponData coupon) async {
    if (isLoading) return;

    try {
      _cartData = await cartDataRepository.updateCoupon(_cartData, coupon);
      notifyListeners();
    } catch (_) {
      hasError = true;
      notifyListeners();
    }
  }

  void toggleWallet() {
    if (isWalletEnabled) {
      CouponRepository.instance.clearCouponInstance();
    }
    isWalletEnabled = !isWalletEnabled;
    updateCart();
  }
}
