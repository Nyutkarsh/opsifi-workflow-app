import 'package:bkd_flutter/utils/colors.dart';
import 'package:bkd_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CustomTextFormFieldWithLabel extends StatefulWidget {
  const CustomTextFormFieldWithLabel(
      {required this.hintText,
      required this.focusNode,
      this.label = "",
      this.prefixSvg,
      this.controller,
      this.validator,
      this.keyboardType,
      this.isPassword = false,
      this.isReadOnly = false,
      this.numberType = false,
      this.maxLines = 1,
      this.onChanged,
      this.onSubmitted,
      super.key,
      this.isSubmit});
  final String label;
  final String hintText;
  final String? prefixSvg;
  final bool? numberType;
  final bool? isSubmit;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final bool isPassword;
  final bool isReadOnly;
  final int maxLines;
  final Function(String)? onChanged;
  final Function(String)? onSubmitted;
  @override
  State<CustomTextFormFieldWithLabel> createState() =>
      _CustomTextFormFieldWithLabelState();
}

class _CustomTextFormFieldWithLabelState
    extends State<CustomTextFormFieldWithLabel> {
  bool passwordShow = true;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          (widget.label.isNotEmpty)
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
                  child: Text(
                    widget.label,
                    style: MyStyles.semiBold14.copyWith(
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              : const SizedBox(),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: widget.focusNode!.hasFocus
                  ? [
                      BoxShadow(
                        color: const Color(0xFFD946EF).withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: TextFormField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              onChanged: widget.onChanged,
              onFieldSubmitted: widget.onSubmitted,
              autocorrect: false,
              textInputAction: widget.onSubmitted == true
                  ? TextInputAction.done
                  : TextInputAction.newline,
              obscureText: (widget.isPassword) ? passwordShow : false,
              obscuringCharacter: "●",
              style: MyStyles.medium16.copyWith(
                fontWeight: FontWeight.w500,
              ),
              readOnly: widget.isReadOnly,
              maxLines: widget.maxLines,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: MyStyles.medium14.copyWith(
                  color: const Color(0xFF94A3B8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                prefixIconConstraints:
                    const BoxConstraints(maxHeight: 20, maxWidth: 50),
                prefixIcon: (widget.prefixSvg != null)
                    ? Padding(
                        padding: const EdgeInsets.only(left: 16, right: 8),
                        child: SvgPicture.asset(
                          widget.prefixSvg.toString(),
                          // ignore: deprecated_member_use
                          color: widget.focusNode!.hasFocus
                              ? const Color(0xFFD946EF)
                              : const Color(0xFF94A3B8),
                        ),
                      )
                    : null,
                suffixIconConstraints:
                    const BoxConstraints(maxHeight: double.infinity),
                suffixIcon: (widget.isPassword)
                    ? Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: InkWell(
                          onTap: () {
                            passwordShow = !passwordShow;
                            setState(() {});
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Icon(
                              passwordShow
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: widget.focusNode!.hasFocus
                                  ? const Color(0xFFD946EF)
                                  : const Color(0xFF94A3B8),
                              size: 20,
                            ),
                          ),
                        ),
                      )
                    : null,
                isDense: true,
                filled: true,
                fillColor: widget.focusNode!.hasFocus
                    ? const Color(0xFFD946EF).withOpacity(0.03)
                    : const Color(0xFFF8FAFC),
                focusColor: const Color(0xFFD946EF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: const Color(0xFFE2E8F0),
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    width: 2,
                    color: const Color(0xFFD946EF),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    width: 1,
                    color: const Color(0xFFEF4444),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    width: 2,
                    color: const Color(0xFFEF4444),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              validator: widget.validator,
              onEditingComplete: () {
                FocusScope.of(context).unfocus();
              },
              onTapOutside: (event) {
                FocusManager.instance.primaryFocus?.unfocus();
              },
            ),
          ),
        ],
      ),
    );
  }
}
