import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../cart/cart_provider.dart';
import '../model/service_packages.dart';
import 'customer_error.dart';
import 'dimensions.dart';
import 'loading_screen.dart';

class CartCounter extends StatefulWidget {
  final ServicePackage? servicePackage;
  const CartCounter({Key? key, this.servicePackage}) : super(key: key);

  @override
  State<CartCounter> createState() => _CartCounterState();
}

class _CartCounterState extends State<CartCounter> {
  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        if (widget.servicePackage == null) {
          return const CustomError();
        }

        final isInCart = cartProvider.cart.items.containsKey(widget.servicePackage);
        final count = cartProvider.cart.items[widget.servicePackage] ?? 0;

        return !isInCart
            ? SizedBox(
          child: Container(
            width: 90,
            height: 30,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: const Color(0xFFA854FC),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(50, 50, 93, 0.25),
                    spreadRadius: -3,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.3),
                    spreadRadius: -3,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ]),
            child: OutlinedButton(
              style: ButtonStyle(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  side: MaterialStateProperty.all(
                    const BorderSide(
                      color: Colors.transparent,
                    ),
                  ),
                  shape: MaterialStateProperty.all(RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.0))),
                  splashFactory: InkRipple.splashFactory,
                  backgroundColor: MaterialStateProperty.all(
                    Colors.white,
                  )),
              onPressed: () {
                cartProvider.addItem(widget.servicePackage!);
              },
              child: Text(
                "ADD",
                style: TextStyle(
                    color: const Color(0xFF882EDF),
                    fontSize: Dimensions.fontSizeDefault),
              ),
            ),
          ),
        )
            : Container(
          width: 110,
          height: 40,
          decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(30),
              color: Colors.white,
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(50, 50, 93, 0.25),
                  spreadRadius: -2,
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.3),
                  spreadRadius: -3,
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                  onTap: () {
                    cartProvider.removeItem(widget.servicePackage!);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(
                        Dimensions.PADDING_SIZE_EXTRA_SMALL),
                    child: Icon(
                      Icons.remove,
                      size: Dimensions.fontSizeOverLarge,
                      color: Colors.black,
                    ),
                  )),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.PADDING_SIZE_SMALL,
                    vertical: Dimensions.PADDING_SIZE_EXTRA_SMALL),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    color: Colors.white),
                child: Text(
                  count.toString(),
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: Dimensions.fontSizeOverLarge),
                ),
              ),
              InkWell(
                onTap: () {
                  cartProvider.addItem(widget.servicePackage!);
                },
                child: Padding(
                  padding: const EdgeInsets.all(
                      Dimensions.PADDING_SIZE_EXTRA_SMALL),
                  child: Icon(
                    Icons.add,
                    size: Dimensions.fontSizeOverLarge,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
