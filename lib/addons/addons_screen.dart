// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../cart/cart_provider.dart';
// import '../data/repositories/DioClient/dio_client.dart';
// import '../presentation/Service/model/addon_datum.dart';
// import '../presentation/Service/ui/customer_error.dart';
// import '../presentation/Service/ui/dimensions.dart';
// import '../presentation/Service/ui/loading_screen.dart';
// import 'bloc/addon_provider.dart';
// import 'model/addons_model.dart';
//
// class AddonsScreen extends StatefulWidget {
//   const AddonsScreen({Key? key}) : super(key: key);
//
//   @override
//   State<AddonsScreen> createState() => _AddonsScreenState();
// }
//
// class _AddonsScreenState extends State<AddonsScreen> {
//   late Future<AddonModel?> _future;
//
//   @override
//   void initState() {
//     _future = DioClient.instance.getAddons();
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         elevation: 0,
//         title: const Text("SELECT ADD-ONS"),
//       ),
//       body: FutureBuilder<AddonModel?>(
//         future: _future,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             print("data wait------");
//             return const LoadingScreen();
//           } else if (snapshot.connectionState == ConnectionState.done) {
//             AddonModel addonData = const AddonModel();
//             if (snapshot.hasData) {
//               addonData = snapshot.data!;
//               List<AddonDatum> addonList = addonData.addonData ?? [];
//
//               return Consumer<AddonProvider>(
//                 builder: (context, addonProvider, child) {
//                   return ListView.builder(
//                     shrinkWrap: true,
//                     itemCount: addonList.length,
//                     itemBuilder: (context, index) {
//                       return InkWell(
//                         onTap: () {
//                           setState(() {
//                             addonProvider.isAddonSelected(addonList[index])
//                                 ? addonProvider.removeAddon(addonList[index])
//                                 : addonProvider.addAddon(addonList[index]);
//                           });
//                         },
//                         child: Card(
//                           surfaceTintColor: Colors.white,
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12)),
//                           color: addonProvider.isAddonSelected(addonList[index])
//                               ? const Color(0xFFA854FC)
//                               : Colors.white,
//                           child: Padding(
//                             padding: const EdgeInsets.all(20.0),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Expanded(
//                                   child: Text(
//                                     "${addonList[index].name}",
//                                     style: TextStyle(
//                                         fontSize: Dimensions.fontSizeLarge,
//                                         color: addonProvider.isAddonSelected(
//                                                 addonList[index])
//                                             ? Colors.white
//                                             : Colors.black),
//                                   ),
//                                 ),
//                                 Text(
//                                   "₹${addonList[index].price}",
//                                   style: TextStyle(
//                                       fontSize: Dimensions.fontSizeLarge,
//                                       color: addonProvider
//                                               .isAddonSelected(addonList[index])
//                                           ? Colors.white
//                                           : Colors.black),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               );
//             } else {
//               return const CustomError();
//             }
//           } else {
//             return const CustomError();
//           }
//         },
//       ),
//       bottomNavigationBar: Consumer<CartProvider>(
//         builder: (context, cartProvider, child) {
//           if (cartProvider.isLoading) {
//             return const LoadingScreen();
//           } else if (cartProvider.c != null) {
//             return BottomAppBar(
//               color: Colors.white,
//               surfaceTintColor: Colors.white,
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         const Text(
//                           "Total Price",
//                           style: TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                         Text(
//                           "Rs. ${cartProvider.cartData?.originalAmount}",
//                           style: const TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Expanded(
//                     child: Padding(
//                       padding:
//                           const EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
//                       child: TextButton(
//                         style: TextButton.styleFrom(
//                           shape: const RoundedRectangleBorder(
//                               borderRadius:
//                                   BorderRadius.all(Radius.circular(5))),
//                           backgroundColor: const Color(0xFFA854FC),
//                           minimumSize: const Size(
//                               double.infinity, Dimensions.PADDING_SIZE_DEFAULT),
//                           padding: const EdgeInsets.symmetric(
//                               vertical: Dimensions.PADDING_SIZE_DEFAULT),
//                           textStyle: TextStyle(
//                               fontSize: Dimensions.fontSizeExtraLarge),
//                         ),
//                         onPressed: () {
//                           Navigator.pushNamed(context, '/booking-data');
//                         },
//                         child: const Text("Next"),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           } else {
//             return const CustomError();
//           }
//         },
//       ),
//     );
//   }
// }
