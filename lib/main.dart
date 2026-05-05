import 'package:beautician/addons/bloc/addon_provider.dart';
import 'package:beautician/presentation/Dashboard/ui/dashboard.dart';
import 'package:beautician/presentation/Service/model/shopping_repo.dart';
import 'package:beautician/presentation/Service/provider/time_provider.dart';
import 'package:beautician/presentation/Service/ui/auth.dart';
import 'package:beautician/presentation/Service/ui/cart.dart';
import 'package:beautician/repository/cart_data_repository.dart';
import 'package:beautician/repository/coupon_repository.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'cart/cart_provider.dart';
import 'cart_data/cart_data_provider.dart';
import 'core/routes.dart';
import 'data/repositories/DioClient/dio_client.dart';
import 'data/repositories/LanguageChange/languagechange.dart';
import 'firebase_options.dart';
import 'presentation/Home/homepage.dart';
import 'presentation/Login/ui/loginpage.dart';

Uuid uuid = const Uuid();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize necessary classes and shared preferences
  Auth auth = Auth.instance;
  DioClient dioClient = DioClient.instance;
  SharedPreferences preferences = await SharedPreferences.getInstance();
  CouponRepository couponRepository = CouponRepository.instance;

  // Initialize ShoppingRepository
  ShoppingRepository shoppingRepository = ShoppingRepository(
    auth: auth,
    dioClient: dioClient,
    sharedPreferences: preferences,
  );

  CartDataRepository cartDataRepository = CartDataRepository(
      auth: auth,
      dioClient: dioClient,
      // cartDataBloc: cartDataBloc,
      shoppingRepository: shoppingRepository,
      couponRepository: couponRepository);
  CartDataProvider cartDataProvider = CartDataProvider(cartDataRepository);

  // Check for access token and user ID
  String? accessToken = preferences.getString("ACCESSTOKEN");
  String? userId = preferences.getString("USERID");

  // Run the appropriate app depending on user login state
  if (accessToken != null && userId != null) {
    runApp(MyAppLoggedIn(
      userid: userId,
      cartDataRepository: cartDataRepository,
      shoppingRepository: shoppingRepository,
      cartDataProvider: cartDataProvider,
    ));
  } else {
    runApp(const MyApp());
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateRoute: Routes.onGenerateRoute,
      locale: const Locale('en', 'US'),
      translations: Languages(),
      fallbackLocale: const Locale('en', 'US'),
      home: const LoginView(),
    );
  }
}

class MyAppLoggedIn extends StatelessWidget {
  final String userid;
  final CartDataRepository cartDataRepository;
  final ShoppingRepository shoppingRepository;
  final CartDataProvider cartDataProvider;

  const MyAppLoggedIn(
      {super.key,
      required this.userid,
      required this.cartDataRepository,
      required this.shoppingRepository,
      required this.cartDataProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TimeProvider>(
            create: (context) => TimeProvider()),
        ChangeNotifierProvider<CartDataProvider>(
            create: (context) => CartDataProvider(cartDataRepository)),
        ChangeNotifierProvider<CartProvider>(
            create: (context) => CartProvider(
                shoppingRepository: shoppingRepository,
                cartDataProvider: cartDataProvider)),
        ChangeNotifierProvider<Cart>(create: (context) => Cart()),
        ChangeNotifierProvider<AddonProvider>(
            create: (context) => AddonProvider(
                shoppingRepository: shoppingRepository,
                cartDataProvider: cartDataProvider)),
      ],
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateRoute: Routes.onGenerateRoute,
        locale: const Locale('en', 'US'),
        translations: Languages(),
        fallbackLocale: const Locale('en', 'US'),
        home: HomePage(
          pageindex: 0,
        ),
      ),
    );
  }
}
