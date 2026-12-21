import 'package:opsifi_flutter/utils/colors.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';

class CustomElevatedButton extends StatelessWidget {
  const CustomElevatedButton(
      {required this.text,
      required this.onPressed,
      this.showBorder = false,
      this.color = const Color(0XFFFFFFF),
      this.loading = false,
      super.key,
      this.isShowPercentage = false,
      this.percentageInDouble = 0.0,
      this.isIcon = false,
      this.icon,
      this.useGradient = true});

  final String text;
  final double? percentageInDouble;
  final Function()? onPressed;
  final bool? showBorder;
  final bool? isIcon;
  final bool? isShowPercentage;
  final Color? color;
  final IconData? icon;
  final bool loading;
  final bool useGradient;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: loading ? null : onPressed,
        borderRadius: BorderRadius.circular(16),
        splashColor: (showBorder == false)
            ? Colors.white.withOpacity(0.2)
            : AppColor.appPrimary.withOpacity(0.1),
        highlightColor: (showBorder == false)
            ? Colors.white.withOpacity(0.1)
            : AppColor.appPrimary.withOpacity(0.05),
        child: Ink(
          decoration: BoxDecoration(
            gradient: useGradient
                ? const LinearGradient(
                    begin: Alignment(0.707, -0.707), // 135deg
                    end: Alignment(-0.707, 0.707),
                    colors: [
                      Color(0xFFD946EF), // hsl(280, 87%, 65%)
                      Color(0xFFEC4899), // hsl(340, 75%, 55%)
                    ],
                  )
                : null,
            color: useGradient
                ? null
                : (showBorder == false)
                    ? AppColor.appPrimary
                    : AppColor.white,
            borderRadius: BorderRadius.circular(16),
            border: (showBorder == false)
                ? null
                : Border.all(color: AppColor.appPrimary, width: 1.5),
            boxShadow: (showBorder == false && !loading)
                ? [
                    BoxShadow(
                      color: useGradient
                          ? const Color(0xFFEC4899).withOpacity(0.3)
                          : AppColor.appPrimary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            child: isShowPercentage == true
                ? CircularPercentIndicator(
                    radius: 20.0,
                    lineWidth: 5.0,
                    percent: percentageInDouble == null
                        ? 0.0
                        : percentageInDouble! / 100.toDouble(),
                    center: Text(
                      percentageInDouble == null
                          ? '0'
                          : '${percentageInDouble?.toStringAsFixed(0)} %',
                      style: MyStyles.semiBold14.copyWith(
                          color: AppColor.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                    progressColor: Theme.of(context).cardColor,
                  )
                : loading
                    ? SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          color: AppColor.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isIcon == true)
                            Icon(icon,
                                color: (showBorder == false)
                                    ? AppColor.white
                                    : AppColor.appPrimary,
                                size: 20),
                          if (isIcon == true) const SizedBox(width: 8),
                          Flexible(
                            child: Text(text,
                                textAlign: TextAlign.center,
                                style: MyStyles.semiBold16.copyWith(
                                    color: (showBorder == false)
                                        ? AppColor.white
                                        : AppColor.appPrimary,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
          ),
        ),
      ),
    );
  }
}
