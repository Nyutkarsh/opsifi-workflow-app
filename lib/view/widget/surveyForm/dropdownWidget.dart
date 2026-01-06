import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/surveyForm/surveyZoolImageWidget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// ignore: must_be_immutable
class SurveyDropDownWidget extends StatelessWidget {
  SurveyDropDownWidget({
    super.key,
    this.hintText,
    this.disabledHint,
    this.value,
    this.label = "",
    this.items,
    required this.onChanged,
    this.onSave,
    this.onClick,
    this.questionImage,
    this.formKey,
    this.isRequired = false,
  });
  final String? questionImage;
  final String? hintText;
  final String? disabledHint;
  var value;
  final String label;
  final List<dynamic>? items;
  final void Function(dynamic)? onChanged;
  final void Function(String?)? onSave;
  final VoidCallback? onClick;
  Key? formKey;
  final bool? isRequired;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          (label.isNotEmpty)
              ? Row(
                  children: [
                    Container(
                      width: Get.width * 0.75,
                      child: Text(
                        label,
                        style: MyStyles.semiBold16.copyWith(height: 1.5),
                      ),
                    ),
                    if (isRequired == true)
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
          questionImage == null
              ? Container()
              : surveyZoomImageWidget(questionImg: questionImage,height: 100,width: 100,),
          SizedBox(
            height: 10,
          ),
          DropdownButtonFormField(
            hint: Text(
              "Select Option",
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: AppColor.subText,
                  overflow: TextOverflow.ellipsis,
                  fontSize: 16,
                  fontWeight: FontWeight.w400),
            ),
            value: value,
            isExpanded: true,
            items: items!.map((location) {
              return DropdownMenuItem(
                value: location,
                child: Text(
                  location,
                  style: TextStyle(
                      color: AppColor.titleText,
                      overflow: TextOverflow.ellipsis,
                      fontSize: 18,
                      fontWeight: FontWeight.w400),
                ),
              );
            }).toList(),
            onChanged: onChanged,
            icon: const Padding(
              padding: EdgeInsets.only(right: 15),
              child: Icon(Icons.keyboard_arrow_down_rounded),
            ),
            style: MyStyles.semiBold16,
            disabledHint: disabledHint == null
                ? null
                : Text(disabledHint!, overflow: TextOverflow.ellipsis),
            decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                borderSide: BorderSide(color: AppColor.appPrimary, width: 2),
              ),
              isDense: true,
              contentPadding: const EdgeInsets.fromLTRB(20.0, 12.0, 0.0, 12.0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
