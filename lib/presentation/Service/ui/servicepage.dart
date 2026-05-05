import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:beautician/presentation/Service/model/UsedProductModel.dart';
import 'package:beautician/presentation/Service/ui/services_screen.dart';
import 'package:beautician/presentation/Service/ui/timer_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:rating_dialog/rating_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/color.dart';
import '../../../data/repositories/API_Calling/api_calling.dart';
import '../../Dashboard/ui/geolocator.dart';
import '../model/servicepagemodel.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../provider/time_provider.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  int _timerMinutes = 0;
  int _timerSeconds = 0;
  int _timerHours = 0;
  Timer? _timer;
  DateTime? _startTime;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _loadTimerState();
  }

// Function to start the timer
  void _startTimer() {
    if (_timer != null && _timer!.isActive) {
      _timer!.cancel();
    }

    if (_isPaused) {
      _isPaused = false; // Continue from where it was paused
    } else {
      _startTime = DateTime.now().subtract(Duration(
        seconds: _timerSeconds,
        minutes: _timerMinutes,
        hours: _timerHours,
      ));
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        Duration elapsed = DateTime.now().difference(_startTime!);
        _timerSeconds = elapsed.inSeconds % 60;
        _timerMinutes = (elapsed.inMinutes % 60);
        _timerHours = elapsed.inHours;

        // Save the current state of the timer
        _saveTimerState();
      });
    });
  }

// Function to pause the timer
  void _pauseTimer() {
    if (_timer != null) {
      _timer!.cancel();
      _isPaused = true;
    }
    _saveTimerState(); // Save the timer state on pause
  }

// Function to stop the timer
  void _stopTimer() {
    if (_timer != null) {
      _timer!.cancel();
    }
    setState(() {
      _timerSeconds = 0;
      _timerMinutes = 0;
      _timerHours = 0;
      _isPaused = false;
    });
    _saveTimerState(); // Save the timer state on stop
  }

// Function to save the timer state
  Future<void> _saveTimerState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('timer_seconds', _timerSeconds);
    await prefs.setInt('timer_minutes', _timerMinutes);
    await prefs.setInt('timer_hours', _timerHours);
    await prefs.setString(
        'start_time', _startTime?.toIso8601String() ?? ''); // Save start time
  }

// Function to load the timer state
  Future<void> _loadTimerState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _timerSeconds = prefs.getInt('timer_seconds') ?? 0;
      _timerMinutes = prefs.getInt('timer_minutes') ?? 0;
      _timerHours = prefs.getInt('timer_hours') ?? 0;

      String? startTimeStr = prefs.getString('start_time');
      if (startTimeStr != null && startTimeStr.isNotEmpty) {
        _startTime = DateTime.parse(startTimeStr);
      }
    });
  }

  @override
  void dispose() {
    _stopTimer(); // Ensure the timer is stopped when the widget is disposed
    super.dispose();
  }

  Booking? booking1;
  int timetimer = 0;
  bool showSpinner = false;
  File? image;
  PlatformFile? pickedFile;
  List<File?> images =
      List.filled(2, null); // Initialize list with 2 null slots

  Future<void> selectFile(int index) async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 50,
      );
      if (image == null) {
        print("Unable to Capture the Image...");
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.red,
          content: Text("Could not capture image. Please try again."),
        ));
        return;
      }

      setState(() {
        images[index] = File(image.path); // Store image at the specified index
      });
    } on PlatformException catch (e) {
      print("Failed to pick image: $e");
    }
  }

  void removeImage(int index) {
    setState(() {
      images[index] = null; // Set the image to null when canceled
    });
  }

  double myLongitude = 0; //pass user latitude and longitude
  double myLatitude = 0;

  StartJourneyModel startJourneyModel = StartJourneyModel();
  ReachedDestinationModel reachedDestinationModel = ReachedDestinationModel();
  StartServiceModel startServiceModel = StartServiceModel();
  StopServiceModel stopServiceModel = StopServiceModel();

  final _dialog = RatingDialog(
      title: const Text("Rate The Customer"),
      message: const Text("Tap a start to rate a customer"),
      submitButtonText: 'Submit',
      enableComment: true,
      onSubmitted: (response) {
        CallApi.RateUser(response.rating, response.rating, response.rating,
            response.comment.toString());
        print('rating: ${response.rating}, comment: ${response.comment}');
      });
  late Booking? bookingDetails;

  void imagePickerOption() {
    Get.bottomSheet(SingleChildScrollView(
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(10.0),
          topRight: Radius.circular(10.0),
        ),
        child: Container(
          color: Colors.white,
          height: 250,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "Pick Image From",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                CupertinoButton(
                  color: AppColors.themecolors,
                  onPressed: () {
                    selectFile(0); // Capture first image
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera),
                      SizedBox(width: 5),
                      Text(
                        "CAPTURE FIRST IMAGE",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                CupertinoButton(
                  color: AppColors.themecolors,
                  onPressed: () {
                    selectFile(1); // Capture second image
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.camera),
                      SizedBox(width: 5),
                      Text(
                        "CAPTURE SECOND IMAGE",
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                CupertinoButton(
                  color: AppColors.themecolors,
                  onPressed: () {
                    Get.back();
                  },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.close),
                      SizedBox(width: 5),
                      Text("CANCEL"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
  }

  bool rememberMe = false;

  List<Service> list = [];

  Future<void> sendProductData() async {
    final String apiUrl = 'https://admin.glamcode.in/api/useProductOnsite';
    Map<String, dynamic> Data = {
      "productUse": {"beauticianId": 10386, "Bookingid": 4832, "services": list}
    };
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(Data),
    );

    if (response.statusCode == 200) {
      print('POST request successful');
      print(response.body);
    } else {
      print('Failed to make POST request');
      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
    }
  }

  _onRememberMeChanged(newValue, int serviceId, List<Product>? product) =>
      setState(() {
        log(newValue.toString());
        rememberMe = newValue;

        // TODO: Here goes your functionality that remembers the user.
        Service service = Service(serviceId: serviceId, products: product);

        if (rememberMe == true) {
          addProduct(service);
        } else if (rememberMe == false) {
          log("removed called");
          removeProduct(service);
        }
      });

  void addProduct(Service service) {
    setState(() {
      list.add(service);
    });
    log("list added");
    log(list.toString());
  }

  void removeProduct(Service service) {
    setState(() {
      list.clear();
      rememberMe = false;
    });
    log("list removed");
    log(list.toString());
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: showSpinner,
      child: Scaffold(
          appBar: AppBar(
              centerTitle: true,
              iconTheme: IconThemeData(color: Colors.white),
              title: const Text(
                "Service Page",
                style: TextStyle(
                    fontSize: 24,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              backgroundColor: AppColors.themecolors),
          body: SafeArea(
            child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                shrinkWrap: true,
                children: [
                  SizedBox(
                    child: FutureBuilder(
                      future: CallApi.getUserDetails(),
                      builder: (context, AsyncSnapshot<Booking?> snapshot) {
                        if (snapshot.hasError) {
                          return Text("Error: ${snapshot.error}");
                        } else if (snapshot.hasData) {
                          Booking booking = snapshot.data!;

                          return Column(
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Card(
                                    elevation: 0,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            booking.date.toString() +
                                                ", " +
                                                booking.time.toString(),
                                            // "Today, 7:30 AM",
                                            style: const TextStyle(
                                                fontSize: 30,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(
                                            height: 20,
                                          ),
                                          Text(
                                            snapshot.data!.name.toString(),
                                            // "Shreyas",
                                            style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.normal),
                                          ),
                                          const SizedBox(
                                            height: 10,
                                          ),
                                          Text(
                                            snapshot.data!.name.toString() +
                                                ", " +
                                                snapshot.data!.address!.address
                                                    .toString(),
                                            // "Shreyas, 3.45 , Vineet Khand, Gomti Nagar",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.normal,
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 5,
                                          ),
                                          Text(
                                            snapshot.data!.address!.street
                                                    .toString() +
                                                ", " +
                                                snapshot.data!.address!.pincode
                                                    .toString(),
                                            // "Lucknow, Uttar Pradesh, 22610, india",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.normal,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: booking.bookingsItems?.length,
                                itemBuilder: (context, index) {
                                  BookingsItems bookingItem =
                                      booking.bookingsItems![index];
                                  List<Product> products = [];

                                  if (bookingItem.productUse != null) {
                                    for (ProductUse productUse
                                        in bookingItem.productUse!) {
                                      products.add(Product(
                                        productId: productUse.productID,
                                        productName: productUse.productName,
                                        quantity: bookingItem.qunitity,
                                        unit: productUse.unit,
                                        qualityPresent: "updated",
                                      ));
                                    }
                                  }

                                  return Card(
                                    elevation: 0,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "${bookingItem.service.toString()}  ${bookingItem.qunitity.toString()} ",
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.normal,
                                            ),
                                          ),
                                          if (bookingItem.productUse != null)
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: products.map((product) {
                                                return Row(
                                                  children: [
                                                    Checkbox(
                                                      value: rememberMe,
                                                      onChanged: (bool? value) {
                                                        // Handle checkbox change here
                                                        _onRememberMeChanged(
                                                            value,
                                                            int.parse(bookingItem
                                                                .serviceID
                                                                .toString()),
                                                            products);
                                                      },
                                                    ),
                                                    Text(
                                                      "${product.productName}  ${product.quantity}",
                                                      style: const TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.normal,
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              }).toList(),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Card(
                                    child: SizedBox(
                                      height: 40,
                                      width: 400,
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                            "Total Amount = ${booking.totalAmount.toString()}"),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Card(
                                    child: SizedBox(
                                      height: 40,
                                      width: 400,
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                            "Time Slot starts at = ${booking.time.toString()}"),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Padding(
                            padding: EdgeInsets.all(8),
                            child: Shimmer.fromColors(
                                baseColor: Colors.grey,
                                highlightColor: Colors.black12,
                                child: dummyListviewCell()),
                          );
                        }
                      },
                    ),
                  ),
                  SingleChildScrollView(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    height: 50,
                                    width: 180,
                                    child: TextButton(
                                        style: ButtonStyle(
                                            backgroundColor:
                                                MaterialStateProperty.all(
                                                    Colors.black)),
                                        child: (startJourneyModel.status !=
                                                'success')
                                            ? const Text(
                                                'Start Journey',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white),
                                              )
                                            : (const Text(
                                                "Journey Started",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              )),
                                        onPressed: () {
                                          if (startJourneyModel.status !=
                                              'success') {
                                            Provider.of<TimeProvider>(context,
                                                    listen: false)
                                                .StartJourney_Provider();
                                          } else {
                                            if (reachedDestinationModel
                                                    .status ==
                                                'success') {
                                              SnackBar snackBar = const SnackBar(
                                                  content: Text(
                                                      "You have reached your destination!"));
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(snackBar);
                                            } else {
                                              SnackBar snackBar = SnackBar(
                                                content: const Text(
                                                    "Hello your journey has already started"),
                                              );
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(snackBar);
                                            }
                                          }
                                        }),
                                  ),
                                  SizedBox(
                                    width: 20,
                                  ),
                                  Consumer<TimeProvider>(
                                      builder: (context, value, child) {
                                    String startTimeText = value
                                            .startJourneyModel.startTime
                                            ?.toString() ??
                                        "";

                                    return Text(startTimeText);
                                  })
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                                children: [
                                  SizedBox(
                                    height: 50,
                                    width: 180,
                                    child: CupertinoButton(
                                        color: Colors.black,
                                        alignment: Alignment.center,
                                        child: const Text(
                                          'Reached  Destination',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        onPressed: () {
                                          if (startJourneyModel.status !=
                                              'success') {
                                            SnackBar snackBar = const SnackBar(
                                                content: Text(
                                                    "Please start the journey!!"));
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(snackBar);
                                          } else {
                                            if (reachedDestinationModel
                                                    .status !=
                                                'success') {
                                              // CallApi.reachedDestination();
                                              Provider.of<TimeProvider>(context,
                                                      listen: false)
                                                  .ReachedDestination_Provider();
                                            } else {
                                              SnackBar snackBar = const SnackBar(
                                                  content: Text(
                                                      "You have reached your destination!"));
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(snackBar);
                                            }
                                          }
                                        }),
                                  ),
                                  SizedBox(
                                    width: 50,
                                  ),
                                  Consumer<TimeProvider>(
                                    builder: (context, value, child) {
                                      String reachedTimeText = value
                                              .reachedDestinationModel
                                              .reachedTime
                                              ?.toString() ??
                                          "";

                                      return Text(reachedTimeText);
                                    },
                                  )
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),

                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: SizedBox(
                                  height: 50,
                                  width: 400,
                                  child: CupertinoButton(
                                    color: Colors.black,
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'Capture Hygiene',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    onPressed: () {
                                      imagePickerOption(); // Call image picker to capture a new image
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (images.isNotEmpty)
                                Wrap(
                                  spacing: 10.0, // Space between images
                                  runSpacing: 10.0, // Space between rows
                                  children: images.asMap().entries.map((entry) {
                                    int index = entry.key;
                                    File? image = entry.value;

                                    if (image != null) {
                                      return Stack(
                                        children: [
                                          Container(
                                            width: (MediaQuery.of(context)
                                                        .size
                                                        .width /
                                                    2) -
                                                20, // Two images per row
                                            child: Image.file(image,
                                                height: 100, fit: BoxFit.cover),
                                          ),
                                          Positioned(
                                            top: 5,
                                            right: 5,
                                            child: GestureDetector(
                                              onTap: () {
                                                removeImage(
                                                    index); // Remove the image at the specified index
                                              },
                                              child: Icon(
                                                Icons.cancel,
                                                color: Colors.red,
                                                size: 24,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    } else {
                                      return GestureDetector(
                                        onTap: () {
                                          selectFile(index);
                                        },
                                        child: Container(
                                          width: (MediaQuery.of(context)
                                                      .size
                                                      .width /
                                                  2) -
                                              20,
                                          height: 100,
                                          color: Colors.grey[300],
                                          child:
                                              Icon(Icons.camera_alt, size: 40),
                                        ),
                                      );
                                    }
                                  }).toList(),
                                )
                              else
                                Center(
                                  child: Text('No images captured yet.'),
                                ),

                              SizedBox(
                                height: 20,
                              ),

                              // if (pickedFile != null)
                              //   Expanded(child: Text(pickedFile!.name)),

                              /*
                          Expanded(
                            child: Container(
                              color: Colors.blue[100],
                              child: Image.file(
                                File(pickedFile!.path!),
                                width: double.infinity,
                                fit: Boxfit.cover,
                              ),
                            ),
                          ),



                           */
                              // Container(
                              //     child: image == null
                              //         ? Center(
                              //             child: Text("No image Captured"),
                              //           )
                              //         : Container(
                              //             child: Center(
                              //                 child: Image.file(
                              //               File(image!.path).absolute,
                              //               height: 100,
                              //               width: 100,
                              //             )),
                              //           )),
                              SizedBox(
                                height: 20,
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  SizedBox(
                                    height: 50,
                                    width: 180,
                                    child: CupertinoButton(
                                        color: Colors.black,
                                        alignment: Alignment.center,
                                        child: const Text(
                                          'Add Service',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        onPressed: () {
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      ServicesScreen()));
                                        }),
                                  ),
                                  SizedBox(
                                    width: 18,
                                  ),
                                  Text("No Services added"),
                                ],
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              SizedBox(
                                height: 50,
                                width: 180,
                                child: CupertinoButton(
                                    color: Colors.black,
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'Timer',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) => TimerScreen(
                                                    image: image,
                                                  )));
                                    }),
                              ),
                              // SizedBox(
                              //   height: 20,
                              // ),
                              // Row(
                              //   children: [
                              //     SizedBox(
                              //       height: 50,
                              //       width: 180,
                              //       child: CupertinoButton(
                              //         color: Colors.black,
                              //         child: const Text(
                              //           'Start service',
                              //           style: TextStyle(
                              //               fontWeight: FontWeight.bold),
                              //         ),
                              //         onPressed: () {
                              //           setState(() {
                              //             // Start the timer
                              //             _startTimer();
                              //           });
                              //
                              //           // Call the provider method after UI update
                              //           Provider.of<TimeProvider>(context,
                              //                   listen: false)
                              //               .startService_Provider(image);
                              //         },
                              //       ),
                              //     ),
                              //     const SizedBox(width: 20),
                              //     Consumer<TimeProvider>(
                              //       builder: (context, value, child) {
                              //         String startServiceTimeText = value
                              //                 .startServiceModel
                              //                 .startServiceTime
                              //                 ?.toString() ??
                              //             "";
                              //         return Text(startServiceTimeText);
                              //       },
                              //     )
                              //   ],
                              // ),
                              // SizedBox(height: 20),
                              // Row(
                              //   children: [
                              //     SizedBox(
                              //       height: 50,
                              //       width: 180,
                              //       child: CupertinoButton(
                              //         color: Colors.black,
                              //         alignment: Alignment.center,
                              //         child: const Text(
                              //           'Stop service',
                              //           style: TextStyle(
                              //               fontWeight: FontWeight.bold),
                              //         ),
                              //         onPressed: () {
                              //           setState(() {
                              //             // Stop the timer
                              //             _stopTimer();
                              //           });
                              //
                              //           // Call the provider method after UI update
                              //           Provider.of<TimeProvider>(context,
                              //                   listen: false)
                              //               .stopService_Provider();
                              //
                              //           // Send product data and show dialog after stopping service
                              //           sendProductData();
                              //           showDialog(
                              //             context: context,
                              //             builder: (context) => _dialog,
                              //           );
                              //         },
                              //       ),
                              //     ),
                              //     const SizedBox(width: 20),
                              //     Consumer<TimeProvider>(
                              //       builder: (context, value, child) {
                              //         String stopServiceTime = value
                              //                 .stopServiceModel.stopServiceTime
                              //                 ?.toString() ??
                              //             "";
                              //         return Text(stopServiceTime);
                              //       },
                              //     )
                              //   ],
                              // ),
                              SizedBox(
                                height: 20,
                              ),
                              // CupertinoButton(
                              //     color: Colors.black,
                              //     alignment: Alignment.center,
                              //     child: const Text(
                              //       'chech for data upload ',
                              //       style:
                              //           TextStyle(fontWeight: FontWeight.bold),
                              //     ),
                              //     onPressed: () {
                              //       sendProductData();
                              //     }),
                            ]),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Card(
                    child: Column(children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          CupertinoButton(
                              child: const Icon(
                                Icons.call,
                                color: Colors.black,
                              ),
                              onPressed: () {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(const SnackBar(
                                  content: Text("Please Wait Connecting..."),
                                  duration: Duration(seconds: 8),
                                  backgroundColor: Colors.green,
                                ));
                                CallApi.callCustomer(context);
                              }),
                          SizedBox(width: 40),
                          CupertinoButton(
                              child: const Icon(
                                Icons.directions,
                                color: Colors.black,
                              ),
                              onPressed: () {
                                LocationService.openMap(myLongitude.toString(),
                                    myLatitude.toString());
                              }),
                          // const SizedBox(
                          //   width: 200,
                          // ),
                          SizedBox(width: 20),
                          Expanded(
                              child: CupertinoButton(
                                  child: const Icon(
                                    Icons.add,
                                    color: Colors.black,
                                  ),
                                  onPressed: () {
                                    sendProductData();
                                  })),
                          // const SizedBox(
                          //   width: 20,
                          // ),
                          Expanded(
                              child: CupertinoButton(
                                  child: const Icon(
                                    Icons.question_answer,
                                    color: Colors.black,
                                  ),
                                  onPressed: () {
                                    Navigator.pushNamed(context, "/ChatPage");
                                  })),
                          // const SizedBox(
                          //   width: 30,
                          // ),
                        ],
                      ),
                      // SizedBox(
                      //   width: 400,
                      //   height: 50,
                      //   child: CupertinoButton(
                      //     child: Text("Marked Arrived"),
                      //     onPressed: () {},
                      //     color: Colors.black,
                      //   ),
                      // ),
                      SizedBox(
                        height: 30,
                      ),
                    ]),
                  )
                ]),
          )),
    );
  }
}

Widget dummyListviewCell() {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8.0),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Container(
        width: 48.0,
        height: 48.0,
        color: Colors.white,
      ),
      const Padding(padding: EdgeInsets.symmetric(horizontal: 10)),
      Expanded(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: double.infinity,
            height: 8,
            color: Colors.white,
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10)),
          Container(
            width: double.infinity,
            height: 8.0,
            color: Colors.white,
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10)),
          Container(
            width: double.infinity,
            height: 8.0,
            color: Colors.white,
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10)),
          Container(
            width: 40.0,
            height: 8.0,
            color: Colors.black,
          ),
        ],
      ))
    ]),
  );
}
