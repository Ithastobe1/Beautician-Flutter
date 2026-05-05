import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../addons/model/addons_model.dart';
import '../../../coupon/coupon_data.dart';
import '../../../presentation/Login/model/loginpagemodel.dart';
import '../../../presentation/Service/model/additional_fee_model.dart';
import '../../../presentation/Service/model/home_page_model.dart';
import '../../../presentation/Service/model/main_categories_model.dart';
import '../../../presentation/Service/model/packages_model.dart';
import '../../../presentation/Service/model/wallet_data.dart';
import '../../../presentation/Service/ui/address_detail.dart';
import '../../../presentation/Service/ui/auth.dart';
import '../../../repository/app_constants.dart';

class DioClient {
  final Dio _dio = Dio();
  final _baseUrl = 'https://admin.glamcode.in/api';
  final CookieJar cookieJar = CookieJar();
  final Auth auth = Auth.instance;
  static final instance = DioClient();

  DioClient() {
    _dio.interceptors
      ..add(TokenInterceptor())
      ..add(DioCacheInterceptor(options: options))
      ..add(CookieManager(cookieJar));
    cookieJar.loadForRequest(Uri.parse("https://admin.glamcode.in/"));
  }

  Future<HomePageModel?> getHomePage() async {
    HomePageModel? homePage;
    try {
      Response homePageData = await _dio.get('$_baseUrl/home');
      homePage = HomePageModel.fromJson(homePageData.data);
    } on DioError catch (e) {
      if (e.response != null) {
      } else {}
    }
    return homePage;
  }

  Future<AddonModel?> getAddons() async {
    AddonModel? addonModel;
    try {
      Response addonsModelData = await _dio.get(AppConstants.addonDetails);
      addonModel = AddonModel.fromMap(addonsModelData.data);
    } on DioError catch (e) {
      print("==========================================> ${e.response}");
    } catch (e) {
      print("-=-=-=-=-=-=-=-=-=-=-=-=-=-=--=-==-=--==-=-=> ${e.toString()}");
    }
    return addonModel;
  }

  Future<PackagesModel?> getAllPackages(int id) async {
    PackagesModel? packagesModel;
    try {
      Response packagesModelData =
          await _dio.get('https://admin.glamcode.in/api/categorys/$id');
      // print("====================================================> ${PreferredPackModel.fromMap(preferredPackModelData.data)}");
      packagesModel = PackagesModel.fromMap(packagesModelData.data);
    } on DioError catch (e) {
      print(
          "========================================+++++++++++++++++++++++++> $e");
      return null;
    } catch (e) {
      print(
          "========================================+++++++++++++++++++++++++> ${e.toString()}");
      return null;
    }
    return packagesModel;
  }

  Future<Coupons?> getCoupons() async {
    Coupons? couponsModel;
    try {
      Response couponsModelData = await _dio.get(AppConstants.getCouponsList);
      print('coupen model response from server: $couponsModelData');
      couponsModel = Coupons.fromMap(couponsModelData.data);
    } on DioError catch (e) {
      if (e.response != null) {
        const Text("No any Coupans!");
      } else {}
    }
    return couponsModel;
  }

  Future<WalletData?> getWalletData() async {
    WalletData? walletData;
    try {
      int? userId = (await auth.currentUser).id;
      if (userId != null) {
        Response walletDataResponse =
            await _dio.get('$_baseUrl/user_wallet_data/$userId');
        walletData = WalletData.fromJson(walletDataResponse.data);
      }
    } on DioError catch (e) {
      if (e.response != null) {
      } else {}
    }
    return walletData;
  }

  Future<AdditionalFeeModel?> getAnyDataCall() async {
    AdditionalFeeModel additionalFeeModel;
    Map<String, dynamic> data = {
      "appid": r"Qswde@#$@ESCDdreghreiue#%$#^fkjhdhR$$#hvjkdhkdf%^$$#hdgjdf",
      "coldata": [
        {
          "qrycol": "3",
          "loccol": Auth.instance.prefs.getInt("selectedLocationId"),
          "diskmcol": "10"
        }
      ]
    };

    try {
      Response response = await _dio.post(
        AppConstants.getanydatacall,
        data: data,
      );
      additionalFeeModel = AdditionalFeeModel.fromJson(response.data);
      print(response);
    } on DioError catch (e) {
      if (e.response != null) {
      } else {}
      return null;
    }
    return additionalFeeModel;
  }

  // Future<UserAddress?> getUser() async {
  //   UserAddress? userAddress;
  //   try {
  //     Response userAddressData =
  //         await _dio.get("https://admin.glamcode.in/api/address/103");
  //     userAddress = UserAddress.fromJson(userAddressData.data);
  //   } on DioError catch (e) {
  //     if (e.response != null) {
  //     } else {}
  //   }
  //   return userAddress;
  // }

  Future<MainCategoriesModel?> getMainCategories() async {
    MainCategoriesModel? mainCategoriesModel;
    try {
      Response mainCategoriesModelData =
          await _dio.get('https://admin.glamcode.in/api/main-categories/');
      mainCategoriesModel =
          MainCategoriesModel.fromJson(mainCategoriesModelData.data);
    } on DioError catch (e) {
      if (e.response != null) {
      } else {}
    }
    return mainCategoriesModel;
  }

  // Future<BookingSlotsModel?> getBookingSlots(DateTime dateTime) async {
  //   User currentUser = await auth.currentUser;
  //   BookingSlotsModel bookingSlotsModel;
  //   final df = DateFormat('yyyy-MM-dd');
  //   Map<String, dynamic> data = {"bookingDate": df.format(dateTime)};
  // try {
  //   Response response = await _dio.post(
  //     '${AppConstants.slotDetails}${currentUser.id}',
  //     //https://admin.glamcode.in/api/booking-slots/
  //     data: data,
  //   );
  //   print(response.toString());
  //   bookingSlotsModel = BookingSlotsModel.fromJson(response.data);
  //   print(response);
  // } on DioError catch (e) {
  //   if (e.response != null) {
  //   } else {}
  //   return null;
  // }
  // return bookingSlotsModel;
  // }

  Dio get dio => _dio;
}

class TokenInterceptor extends Interceptor {
  //String? authToken = GetStorage().read('authToken');
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    //options.headers["authorization"] = "Bearer $authToken";
    print(options.headers);
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    print(
        'RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}'
        'DATA => ${response.data}');
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioError err, ErrorInterceptorHandler handler) {
    print(
        'ERROR[${err.response?.statusCode}] => PATH: ${err.requestOptions.path}');
    print(err.response?.data);
    return super.onError(err, handler);
  }
}

// Global options
final options = CacheOptions(
  store: MemCacheStore(),
  policy: CachePolicy.request,
  hitCacheOnErrorCodes: [401, 403],
  maxStale: const Duration(hours: 1),
  priority: CachePriority.high,
);
