import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:bkd_flutter/view/widget/surveyForm/surveyZoolImageWidget.dart';
import 'package:flutter/material.dart';

class SurveyCheckBoxWidget extends StatefulWidget {
  final String label;
  final bool? isRequired;
  final String? questionImage;
  final List<dynamic> checkData;
  final List<dynamic>? questionValueImage;

  // final void Function(dynamic images) onChanged;
  final void Function(List images) onChanged;

  const SurveyCheckBoxWidget({
    super.key,
    required this.label,
    required this.checkData,
    this.questionImage,
    required this.onChanged,
    this.isRequired = false,
    this.questionValueImage,
  });

  @override
  _SurveyCheckBoxWidgetState createState() => _SurveyCheckBoxWidgetState();
}

class _SurveyCheckBoxWidgetState extends State<SurveyCheckBoxWidget> {
  List<bool> _isChecked = [];
  List selectedCheckList = [];

  @override
  void initState() {
    super.initState();
    _isChecked = List<bool>.filled(widget.checkData.length, false);
  }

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
              ? Container(
                  margin: EdgeInsets.symmetric(horizontal: 0),
                  child: Text(
                    widget.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MyStyles.semiBold18.copyWith(),
                  ),
                )
              : const SizedBox(),
          widget.questionImage == null
              ? Container()
              : surveyZoomImageWidget(
                  questionImg: widget.questionImage,
                  height: 100,
                  width: 100,
                ),
          ListView.builder(
            shrinkWrap: true,
            itemCount: widget.checkData.length,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 0),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  minTileHeight: 0,
                  title: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          widget.checkData[index],
                          style: MyStyles.semiBold14.copyWith(height: 1),
                        ),
                      ),
                      (widget.questionValueImage!.length - 1 >= index &&
                              widget.questionValueImage![index] != null)
                          ? surveyZoomImageWidget(
                              questionImg: widget.questionValueImage?[index],
                              height: 25,
                              width: 25,
                              isCircle: true,
                            )
                          : Container(),
                    ],
                  ),
                  trailing: Checkbox(
                    activeColor: AppColor.appPrimary,
                    value: _isChecked[index],
                    onChanged: (bool? newValue) {
                      setState(() {
                        _isChecked[index] = newValue ?? false;
                        if (_isChecked[index] == true) {
                          selectedCheckList.add(widget.checkData[index]);
                        } else {
                          selectedCheckList.remove(widget.checkData[index]);
                        }

                        widget.onChanged(selectedCheckList);
                        // widget.onChanged(newValue);
                      });
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
