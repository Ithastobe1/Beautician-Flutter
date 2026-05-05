import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../core/color.dart';
import '../model/transportation_model.dart';

// Main widget
class TransportationScreen extends StatefulWidget {
  @override
  _TransportationScreenState createState() => _TransportationScreenState();
}

class _TransportationScreenState extends State<TransportationScreen> {
  String message = "Waiting for response...";
  bool isLoading = false; // Added loading state

  // Function to make POST request
  Future<void> sendPostRequest() async {
    setState(() {
      isLoading = true; // Start loading
    });

    // API URL
    final String url = 'https://admin.glamcode.in/api/save_transport';

    // Body data
    final Map<String, dynamic> body = {
      "booking_id": "500",
      "beautician_id": "13077",
      "end_point": "dummy",
      "start_point": "dummy",
      "end_point_cost": "10",
      "start_point_cost": "10",
      "start_point_image": "",
      "status": "1",
      "end_point_image": ""
    };

    try {
      // Make the POST request
      final response =
          await http.post(Uri.parse(url), body: json.encode(body), headers: {
        'Content-Type': 'application/json',
      });

      if (response.statusCode == 201) {
        // Parse response into TransportationModel
        final TransportationModel transportationModel =
            TransportationModel.fromJson(json.decode(response.body));

        // Update the message to display
        setState(() {
          message = transportationModel.message ?? "No message found";
          isLoading = false; // Stop loading
        });
      } else {
        setState(() {
          message = "Error: ${response.statusCode}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        message = "Failed to connect: $e";
        isLoading = false; // Stop loading
      });
    }
  }

  @override
  void initState() {
    super.initState();
    sendPostRequest();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Transportation',
          style: TextStyle(
              fontSize: 24,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
        backgroundColor: AppColors.themecolors,
      ),
      body: Center(
        child: isLoading
            ? CircularProgressIndicator()
            : Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.black),
              ),
      ),
    );
  }
}
