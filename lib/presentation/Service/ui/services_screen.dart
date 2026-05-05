import 'dart:convert';
import 'dart:developer';
import 'package:beautician/presentation/Service/ui/services_grid.dart';
import 'package:flutter/widgets.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/repositories/DioClient/dio_client.dart';
import '../../../data/repositories/HttpHelper/httphelper.dart';
import '../../Login/model/loginpagemodel.dart';
import '../model/home_page_model.dart';
import 'address_detail.dart';
import 'auth.dart';
import 'customer_error.dart';
import 'loading_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    Key? key,
  }) : super(key: key);
  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen>
    with AutomaticKeepAliveClientMixin {
  final searchController = TextEditingController();
  late Future<HomePageModel?> _future;
  final Auth auth = Auth.instance;
  late AddressDetails addressDetails;
  String addressFromPref = "";
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _future = DioClient.instance.getHomePage();
    getPrefs();
  }

  late SharedPreferences sharedPreferences;
  getPrefs() async {
    sharedPreferences = await SharedPreferences.getInstance();
    String? address = sharedPreferences.getString("AddressToShow");
    // print(address);
    setState(() {
      addressFromPref = address.toString();
      log(addressFromPref.toString());
    });
  }

  late SharedPreferences prefs;
  void savepref(String address) async {
    prefs = await SharedPreferences.getInstance();
    prefs.setString("AddressToShow", address);
    setState(() {});
  }

  String apiKey = "AIzaSyAwhkMkZRsfmIezAuQOePphi9Xd8DlZfQU";

  @override
  Widget build(BuildContext context) {
    Auth.instance.currentUser;
    super.build(context);
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: FutureBuilder<HomePageModel?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingScreen();
          } else if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasError) {
              // Handle errors explicitly
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Error loading data!"),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _future = DioClient.instance.getHomePage();
                        });
                      },
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              );
            }

            if (snapshot.hasData) {
              final homePageModel = snapshot.data!;
              return SafeArea(
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    RefreshIndicator(
                      onRefresh: () async {
                        setState(() {
                          _future = DioClient.instance.getHomePage();
                        });
                      },
                      child: CustomScrollView(
                        physics: const BouncingScrollPhysics(),
                        slivers: <Widget>[
                          SliverToBoxAdapter(
                            child: Wrap(
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 25, vertical: 10),
                                  child: Center(
                                    child: Row(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.pop(context);
                                          },
                                          child: Icon(Icons.arrow_back),
                                        ),
                                        SizedBox(width: width * 0.35),
                                        Text(
                                          "Home Salon Services",
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.black),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const ServicesGrid(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
          }
          return const CustomError(); // Fallback error
        },
      ),
    );
  }
}
