import 'package:beautician/addons/addons_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../cart/cart_provider.dart';
import '../../../cart_data/cart_data_provider.dart';
import 'dimensions.dart';

class BottomServiceBar extends StatelessWidget {
  const BottomServiceBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, _) {
        return Consumer<CartDataProvider>(
          builder: (context, cartDataProvider, _) {
            if (cartProvider.cart.items.isEmpty) {
              return const SizedBox();
            } else {
              return ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Information about coupons and minimum amount to proceed
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.PADDING_SIZE_DEFAULT,
                        vertical: Dimensions.PADDING_SIZE_EXTRA_SMALL,
                      ),
                      color: Colors.white,
                      child: Text(
                        cartDataProvider.cartData.originalAmount! <
                                (cartDataProvider.cartData.mincheck ?? 0)
                            ? "Please add items worth ${cartDataProvider.cartData.mincheck} to proceed."
                            : cartProvider
                                        .getUpcomingDiscount(cartDataProvider
                                            .cartData.originalAmount!)
                                        .amount ==
                                    null
                                ? "Coupon Unlocked"
                                : "Add Services of Rs ${cartProvider.getUpcomingDiscount(cartDataProvider.cartData.originalAmount!).minimumPurchaseAmount! - cartDataProvider.cartData.originalAmount!} to unlock Coupon Code ${cartProvider.getUpcomingDiscount(cartDataProvider.cartData.originalAmount!).title}",
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.purple,
                          fontSize: Dimensions.fontSizeSmall,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    // Cart summary and action button
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.PADDING_SIZE_DEFAULT,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Display total quantity and original amount
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${cartProvider.cart.getTotalQuantity()} items(s) | ₹${cartDataProvider.cartData.originalAmount}",
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: Dimensions.fontSizeExtraLarge,
                                ),
                              ),
                            ],
                          ),

                          // Button to view cart
                          Flexible(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: Dimensions.PADDING_SIZE_SMALL),
                              child: SizedBox(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () {
                                        if (cartDataProvider
                                                .cartData.originalAmount !=
                                            null) {
                                          if (cartDataProvider
                                                  .cartData.originalAmount! >=
                                              599) {
                                            // Navigator.push(context, MaterialPageRoute(builder: (context)=>AddonsScreen()));
                                          } else {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'Please add items worth 599 to proceed.'),
                                                duration: Duration(seconds: 1),
                                              ),
                                            );
                                          }
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        backgroundColor: const Color.fromARGB(
                                            255, 37, 179, 56),
                                        animationDuration:
                                            const Duration(milliseconds: 1000),
                                        shadowColor: const Color(0xFFAF73E9),
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                      child: const Text(
                                        " View Cart ",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
          },
        );
      },
    );
  }
}
