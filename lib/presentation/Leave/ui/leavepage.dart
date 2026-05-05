import 'package:beautician/data/repositories/API_Calling/api_calling.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/color.dart';

class LeaveView extends StatefulWidget {
  const LeaveView({super.key});

  @override
  State<LeaveView> createState() => _LeaveViewState();
}

class _LeaveViewState extends State<LeaveView> {
  TextEditingController dateOneController = TextEditingController();
  TextEditingController dateTwoController = TextEditingController();
  TextEditingController reasonTextController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime? fromDate;
  DateTime? tillDate;

  Future<void> selectDate(bool isFromDate) async {
    DateTime now = DateTime.now();
    DateTime firstDayOfMonth =
        DateTime(now.year, now.month, 1); // First day of current month
    DateTime lastDayOfMonth =
        DateTime(now.year, now.month + 1, 0); // Last day of current month

    DateTime? datePicked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: firstDayOfMonth, // Set to first day of current month
      lastDate: lastDayOfMonth, // Set to last day of current month
    );

    if (datePicked != null) {
      var formattedDate =
          "${datePicked.day}-${datePicked.month}-${datePicked.year}";

      setState(() {
        if (isFromDate) {
          fromDate = datePicked;
          dateOneController.text = formattedDate;
        } else {
          tillDate = datePicked;
          dateTwoController.text = formattedDate;
        }
      });
    }
  }

  void createLeaveRequest() {
    if (_formKey.currentState!.validate()) {
      if (fromDate != null && tillDate != null) {
        if (fromDate!.isAfter(tillDate!)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content:
                    Text('The "From Date" must be before the "Till Date"')),
          );
          return;
        }

        CallApi.LeaveRequest(dateOneController.text, dateTwoController.text,
            reasonTextController.text.trim(), context);

        setState(() {
          reasonTextController.clear();
          dateOneController.clear();
          dateTwoController.clear();
          fromDate = null;
          tillDate = null;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please specify the reason!!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: Text(
          "Leave".tr,
          style: const TextStyle(
              fontSize: 24,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.bold,
              color: Colors.white),
        ),
        backgroundColor: AppColors.themecolors,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                SizedBox(height: 10),
                Row(
                  children: [
                    CupertinoButton(
                      child: Row(
                        children: [
                          Text("Select From Date"),
                          Icon(Icons.calendar_month),
                        ],
                      ),
                      onPressed: () => selectDate(true),
                    ),
                    Text(dateOneController.text),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    CupertinoButton(
                      child: Row(
                        children: [
                          Text("Select Till Date"),
                          Icon(Icons.calendar_month),
                        ],
                      ),
                      onPressed: () => selectDate(false),
                    ),
                    Text(dateTwoController.text),
                  ],
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: reasonTextController,
                  decoration: InputDecoration(
                    labelText: "Reason For Leave",
                    hintText: "Reason For Leave",
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please specify the reason!!';
                    }
                    return null;
                  },
                ),
                SizedBox(height: 10),
                CupertinoButton(
                  child: Text("Create Leave Request"),
                  onPressed: createLeaveRequest,
                  color: AppColors.themecolors,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
