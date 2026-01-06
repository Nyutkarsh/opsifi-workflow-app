import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class SurveyDatePickerScreen extends StatefulWidget {
  final String? label;
  final String hintText;
  final Function(String)? onChanged;

  const SurveyDatePickerScreen({
    super.key,
    required this.label,
    required this.hintText,
    this.onChanged,
  });

  @override
  _SurveyDatePickerScreenState createState() => _SurveyDatePickerScreenState();
}

class _SurveyDatePickerScreenState extends State<SurveyDatePickerScreen> {
  DateTime? _selectedDate;

  void _pickDate(BuildContext context) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColor.appPrimary, // Change header background color
            hintColor: AppColor.appPrimary, // Change button color
            colorScheme: ColorScheme.light(
              primary: AppColor.appPrimary,
            ),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
    widget.onChanged!(DateFormat('yyyy-MM-dd').format(_selectedDate!));
    date = TextEditingController(text:DateFormat('yyyy-MM-dd').format(_selectedDate!) );
  }

  TextEditingController date = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
          color: AppColor.white,
          borderRadius: BorderRadius.circular(15),
          border: Border(
            left: BorderSide(
              //                   <--- right side
              color: AppColor.appPrimary,
              width: 3.0,
            ),
          ),
          boxShadow: [
            BoxShadow(color: AppColor.grey.withOpacity(0.3), blurRadius: 10)
          ]),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(

            margin: EdgeInsets.symmetric(horizontal: 0),
            child: Row(
              children: [
                Container(
                  width: Get.width*0.75,
                  child: Text(
                    widget.label!,
                    style: MyStyles.semiBold15.copyWith(height: 1.5),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 0),
            child: TextFormField(
              controller: date,
              onChanged: widget.onChanged,
              readOnly: true,
              textInputAction: TextInputAction.next,
              style: MyStyles.medium16,
              maxLines: 1,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: MyStyles.medium16.copyWith(color: AppColor.subText),
                isDense: true,
                filled: false,
                focusColor: AppColor.appPrimary,
                suffixIcon: IconButton(padding: EdgeInsets.zero,
                  onPressed: () {
                    _pickDate(context);
                  },
                  icon: Icon(Icons.calendar_today),
                ),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        BorderSide(width: 0.95, color: AppColor.titleText)),
                enabled: true,
                focusedBorder: OutlineInputBorder(
                  borderSide:
                      BorderSide(width: 0.95, color: AppColor.appPrimary),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide:
                      BorderSide(width: 0.95, color: AppColor.appPrimary),
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              keyboardType: TextInputType.text,
              onEditingComplete: () {
                FocusScope.of(context).unfocus();
              },
            ),
          ),
        ],
      ),
    );
  }
}
