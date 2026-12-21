import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';

class CustomRadioButton extends StatefulWidget {
  final String? label;
  String? selectedValue;
  final void Function(String value) onChanged;

  CustomRadioButton({
    super.key,
    this.label,
    this.selectedValue,
    required this.onChanged,
  });

  @override
  State<CustomRadioButton> createState() => _CustomRadioButtonState();
}

class _CustomRadioButtonState extends State<CustomRadioButton> {
  dynamic _selectedValue = -1;

  @override
  void initState() {
    if (widget.selectedValue != null) {
      setState(() {
        _selectedValue =
            widget.selectedValue == IssueRadioOption.head_office.name ? 2 : 1;
      });
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            InkWell(
              onTap: () {
                setState(() {
                  _selectedValue = 1;
                  widget.onChanged(IssueRadioOption.to_store.name.toString());
                });
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Radio<int>(
                    value: 1,
                    groupValue: _selectedValue,
                    onChanged: (int? value) {
                      setState(() {
                        _selectedValue = value!;
                        widget.onChanged(
                            IssueRadioOption.to_store.name.toString());
                      });
                    },
                  ),
                  const Text(
                    'To Facility',
                    style: MyStyles.semiBold14,
                  ),
                ],
              ),
            ),
            SizedBox(width: 20), // Adds space between the two radio buttons
            InkWell(
              onTap: () {
                setState(() {
                  _selectedValue = 2;

                  widget
                      .onChanged(IssueRadioOption.head_office.name.toString());
                });
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Radio<int>(
                    value: 2,
                    groupValue: _selectedValue,
                    onChanged: (int? value) {
                      setState(() {
                        _selectedValue = value!;
                        widget.onChanged(
                            IssueRadioOption.head_office.name.toString());
                      });
                    },
                  ),
                  Text(
                    'To Head Office',
                    style: MyStyles.semiBold14,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
