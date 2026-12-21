import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';

/// ignore: must_be_immutable
class CustomDropDown extends StatelessWidget {
  CustomDropDown({
    super.key,
    this.hintText,
    this.disabledHint,
    this.value,
    this.label = "",
    this.items,
    required this.onChanged,
    required this.validator,
    this.onSave,
    this.onClick,
    this.formKey,
  });

  final String? hintText;
  final String? disabledHint;
  var value;
  final String label;
  final List<DropdownMenuItem>? items;
  final void Function(dynamic)? onChanged;
  final String? Function(dynamic)? validator;
  final void Function(String?)? onSave;
  final VoidCallback? onClick;
  Key? formKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 8,
          ),
          // (label.isNotEmpty)
          //       ? Padding(
          //         padding: const EdgeInsets.symmetric(vertical: 16.0),
          //         child: Text(
          //             label,
          //             style: MyStyles.semiBold15,
          //           ),
          //       )
          //       : const SizedBox(),
          DropdownButtonFormField(
            hint: Text(
              hintText!,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: AppColor.subText,
                  overflow: TextOverflow.ellipsis,
                  fontSize: 16,
                  fontWeight: FontWeight.w400),
            ),
            value: value,
            isExpanded: true,
            items: items,
            onChanged: onChanged,
            icon: const Padding(
              padding: EdgeInsets.only(right: 15),
              child: Icon(Icons.keyboard_arrow_down_rounded),
            ),
            style: MyStyles.semiBold16,
            validator: validator,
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
          const SizedBox(
            height: 10,
          ),
        ],
      ),
    );
  }
}
