import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rating_dialog/rating_dialog.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../../../core/color.dart';
import '../../../data/repositories/API_Calling/api_calling.dart';
import '../provider/time_provider.dart';

class TimerScreen extends StatefulWidget {
  File? image;
  TimerScreen({Key? key, required this.image}) : super(key: key);

  @override
  _TimerScreenState createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> with WidgetsBindingObserver {
  int _timerMinutes = 0;
  int _timerSeconds = 0;
  int _timerHours = 0;
  Timer? _timer;
  DateTime? _startTime;
  bool _isPaused = false;
  bool _isTimerRunning = false;
  List<Service> list = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTimerState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _saveTimerState(); // Save timer state when app is backgrounded or closed
    } else if (state == AppLifecycleState.resumed) {
      _loadTimerState(); // Reload timer state when the app is resumed
      if (_isTimerRunning) {
        _startTimer(); // Restart the timer if it was running
      }
    }
  }

  void _startTimer() {
    if (_isTimerRunning) return;

    if (_isPaused) {
      _startTime = DateTime.now().subtract(Duration(
        seconds: _timerSeconds,
        minutes: _timerMinutes,
        hours: _timerHours,
      ));
      _isPaused = false;
    } else {
      _startTime = DateTime.now();
    }

    _isTimerRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        Duration elapsed = DateTime.now().difference(_startTime!);
        _timerSeconds = elapsed.inSeconds % 60;
        _timerMinutes = (elapsed.inMinutes % 60);
        _timerHours = elapsed.inHours;
        _saveTimerState();
      });
    });
  }

  void _pauseTimer() {
    if (_timer != null) {
      _timer!.cancel();
      _isPaused = true;
      _isTimerRunning = false;
    }
    _saveTimerState();
  }

  void _stopTimer() {
    if (_timer != null) {
      _timer!.cancel();
    }
    setState(() {
      _timerSeconds = 0;
      _timerMinutes = 0;
      _timerHours = 0;
      _isPaused = false;
      _isTimerRunning = false;
    });
    _saveTimerState();
  }

  Future<void> _saveTimerState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt('timer_seconds', _timerSeconds);
    await prefs.setInt('timer_minutes', _timerMinutes);
    await prefs.setInt('timer_hours', _timerHours);
    await prefs.setBool('is_paused', _isPaused);
    await prefs.setBool('is_timer_running', _isTimerRunning);
    if (_isTimerRunning) {
      await prefs.setString('start_time', _startTime!.toIso8601String());
    } else {
      await prefs.remove('start_time');
    }
  }

  Future<void> _loadTimerState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _timerSeconds = prefs.getInt('timer_seconds') ?? 0;
      _timerMinutes = prefs.getInt('timer_minutes') ?? 0;
      _timerHours = prefs.getInt('timer_hours') ?? 0;
      _isPaused = prefs.getBool('is_paused') ?? false;
      _isTimerRunning = prefs.getBool('is_timer_running') ?? false;
      if (_isTimerRunning) {
        String? startTimeString = prefs.getString('start_time');
        if (startTimeString != null) {
          _startTime = DateTime.parse(startTimeString);
          // Calculate elapsed time since the start
          Duration elapsed = DateTime.now().difference(_startTime!);
          _timerSeconds += elapsed.inSeconds % 60;
          _timerMinutes += elapsed.inMinutes % 60;
          _timerHours += elapsed.inHours;
        }
      } else {
        _startTime = null;
      }
    });
  }

  String _formatTime(int hours, int minutes, int seconds) {
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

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

  Future<void> sendProductData() async {
    const String apiUrl = 'https://admin.glamcode.in/api/useProductOnsite';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Timer Screen',
          style: TextStyle(
              fontSize: 24,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
        backgroundColor: AppColors.themecolors,
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black54, width: 6),
                color: Colors.transparent,
              ),
              child: Center(
                child: Text(
                  _formatTime(_timerHours, _timerMinutes, _timerSeconds),
                  style: const TextStyle(fontSize: 24, color: Colors.black),
                ),
              ),
            ),
          ),
          const SizedBox(height: 55),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GestureDetector(
                  onTap: () {
                    _isTimerRunning ? null : _startTimer();
                    Provider.of<TimeProvider>(context, listen: false)
                        .startService_Provider(widget.image);
                  },
                  child: Container(
                    height: 52,
                    width: 145,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        "Start",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                // const SizedBox(width: 8),
                // GestureDetector(
                //   onTap: _isTimerRunning ? _pauseTimer : null,
                //   child: Container(
                //     height: 45,
                //     width: 100,
                //     decoration: BoxDecoration(
                //       color: Colors.orange,
                //       borderRadius: BorderRadius.circular(12),
                //     ),
                //     child: const Center(
                //       child: Text(
                //         "Pause",
                //         style: TextStyle(
                //           color: Colors.white,
                //           fontWeight: FontWeight.bold,
                //         ),
                //       ),
                //     ),
                //   ),
                // ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    _stopTimer();
                    Provider.of<TimeProvider>(context, listen: false)
                        .stopService_Provider();
                    showDialog(
                      context: context,
                      builder: (context) => _dialog,
                    );
                  },
                  child: Container(
                    height: 52,
                    width: 145,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        "Stop",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
