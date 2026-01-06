import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/surveyForm/surveyZoolImageWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SurveyRadioButtonWidget extends StatefulWidget {
  final String label;
  final String? questionImage;
  final List<dynamic> radioData;
  final List<dynamic>? questionValueImage;
  final void Function(String images) onChanged;
  final bool? isRequired;

  const SurveyRadioButtonWidget({
    super.key,
    required this.label,
    this.questionImage,
    required this.radioData,
    required this.questionValueImage,
    required this.onChanged,
    this.isRequired = false,
  });

  @override
  _SurveyRadioButtonWidgetState createState() =>
      _SurveyRadioButtonWidgetState();
}

class _SurveyRadioButtonWidgetState extends State<SurveyRadioButtonWidget> {
  dynamic _selectedValue = 1;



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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          (widget.label.isNotEmpty)
              ? Row(
                  children: [
                    SizedBox(
                      width: Get.width * 0.75,
                      child: Text(
                        widget.label,
                        style: MyStyles.semiBold16.copyWith(height: 1.5),
                      ),
                    ),
                    if (widget.isRequired == true)
                      const Text(
                        '* ',
                        style: TextStyle(
                            color: Colors.red,
                            fontSize: 15,
                            fontWeight: FontWeight.w600),
                      ),
                  ],
                )
              : const SizedBox(),
          widget.questionImage == null
              ? Container()
              : surveyZoomImageWidget(
                  questionImg: widget.questionImage,
                  height: 100,
                  width: 100,
                ),

          ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: widget.radioData.asMap().entries.map((entry) {
              int index = entry.key;
              String option = entry.value;
              return ListTile(
                title: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Text(
                        option,
                        style: MyStyles.semiBold15
                            .copyWith(color: AppColor.titleText, height: 1.5),
                      ),
                    ),
                    (widget.questionValueImage!.length-1>=index && widget.questionValueImage![index]!=null)?
                    surveyZoomImageWidget(questionImg: widget.questionValueImage?[index],height: 25,width: 25,isCircle: true,):Container(),
                  ],
                ),
                contentPadding: EdgeInsets.zero,
                minTileHeight: 0,
                leading: Radio<int>(
                  value: index,
                  activeColor: AppColor.appPrimary,
                  groupValue: _selectedValue,
                  onChanged: (int? newValue) {
                    setState(() {
                      _selectedValue = newValue ?? index;
                      widget.onChanged(entry.value);
                    });
                  },
                ),
              );
            }).toList(),
          )

        ],
      ),
    );
  }
}
