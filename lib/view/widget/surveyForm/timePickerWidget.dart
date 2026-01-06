import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SurveyTimePikerWidget extends StatefulWidget {
  final String? label;
  final String hintText;
  final Function(dynamic)? onChanged;

  const SurveyTimePikerWidget({
    super.key,
    required this.label,
    required this.hintText,
    this.onChanged,
  });

  @override
  _SurveyTimePikerWidgetState createState() => _SurveyTimePikerWidgetState();
}

class _SurveyTimePikerWidgetState extends State<SurveyTimePikerWidget> {
  TimeOfDay? selectedTime;

  _pickTime(BuildContext context) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            primaryColor: AppColor.appPrimary, // Header color
            hintColor: AppColor.appPrimary,
            colorScheme: ColorScheme.light(
              primary: AppColor.appPrimary,
            ),
            buttonTheme: ButtonThemeData(textTheme: ButtonTextTheme.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedTime) {
      setState(() {
        selectedTime = picked;
      });
    }

    widget.onChanged!(selectedTime!.format(context));
    date = TextEditingController(text: selectedTime!.format(context));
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
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Container(
            margin: EdgeInsets.symmetric(horizontal: 0),
            child: Row(
              children: [
                Text(
                  widget.label!,
                  style: MyStyles.semiBold15.copyWith(height: 2.5),
                ),
              ],
            ),
          ),
          SizedBox(height: 5),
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
                suffixIcon: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    _pickTime(context);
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
