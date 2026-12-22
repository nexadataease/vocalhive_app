import 'package:flutter/material.dart';
import 'package:vocalhive/core/theme/app_colors.dart';

class BottomRectangularBtn extends StatelessWidget {
      const BottomRectangularBtn(
      {super.key,
      required this.onTapFunc,
      required this.btnTitle,
      this.isDisabled = false,
      this.isFilled = false,
      this.isLoading = false,
      this.loadingText = '',
      this.onlyBorder = false,
      this.color,
      this.buttonTextColor,
      this.hasIcon,
      this.svgName,
      this.svgColor,
      this.hasDoubleBorder});

      final Function onTapFunc;
  final String btnTitle;
  final bool isDisabled;
  final bool isFilled;
  final bool isLoading;
  final String loadingText;
  final Color? color;
  final Color? buttonTextColor;
  final bool? onlyBorder;
  final bool? hasIcon;
  final bool? hasDoubleBorder;
  final String? svgName;
  final Color? svgColor;

  @override
  Widget build(BuildContext context){
    return InkWell(
      onTap: (){},
      child: Container(
        width: MediaQuery.of(context).size.width,
        height:50,
        decoration: BoxDecoration(
                border: Border.all(color: AppColors.primaryLight),
                borderRadius: BorderRadius.circular(10)),
              child: Center(
                child: Row(
                   mainAxisAlignment: MainAxisAlignment.center,
                   crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                   Text(
                    btnTitle,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    )),
                  ]
                ),)
      ),
    );
  }
}