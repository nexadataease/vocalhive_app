import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vocalhive/core/theme/app_colors.dart';

class InputFields extends StatelessWidget{
    const InputFields(
      {super.key,
      required this.headerText,
      required this.hintText,
      required this.hasHeader,
      this.textController,
      this.isEditable,
      this.suffixIcon,
      this.inputType,
      required this.onChange});

        final String headerText;
  final String hintText;
  final bool hasHeader;
  final TextEditingController? textController;
  final bool? isEditable;
  final Widget? suffixIcon;
  final Function? onChange;
  final TextInputType? inputType;

  @override
  Widget build(BuildContext context){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:[
        Container(
          margin: const EdgeInsets.only(),
          child: Text(
            headerText,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              fontFamily: 'sfpro',
            ),
            
          )
        
        ),
        TextField(
            cursorColor: AppColors.primaryLight,
            cursorHeight: 20,
          controller: textController,
          enabled: isEditable,
          keyboardType: inputType ?? TextInputType.text,
          inputFormatters:[
            inputType == null
                ? LengthLimitingTextInputFormatter(
                    headerText.contains('Name') ? 18 : 50)
                : FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,10}'))
          ],
          style: TextStyle(
            fontSize: 14,
            fontFamily: 'sfpro',
            color:AppColors.primaryLight,
            
          ),
          decoration: InputDecoration(
            hintStyle: TextStyle(
              fontSize:14,
              fontFamily: 'sfpro',
              color: AppColors.textPrimary,
              
            ),
            filled: true,
            fillColor: AppColors.surface,
            hintText: hintText,
            border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.surface, width: 0.1),
              ),
                disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.surface, width: 0.1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.surface, width: 0.1),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.surface, width: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              suffixIcon: suffixIcon ?? const SizedBox()),
          onChanged: (value) {
            onChange!.call(value);
          },
  
          
          )
      ]
    );
  }
}

class InputFiledPassword extends StatefulWidget {
    const InputFiledPassword({
      super.key,
      required this.headerText,
      required this.hintText,
      required this.textController,
      required this.onChange,
      this.isEditable,
      this.svg
    });

  final String headerText;
  final String hintText;
  final TextEditingController? textController;
  final bool? isEditable;
  final Function onChange;
  final String? svg;
  @override
  State<InputFiledPassword> createState() => _InputFieldPasswordState();

}

class _InputFieldPasswordState extends State<InputFiledPassword> {
   @override
  Widget build(BuildContext context){
    return Column();
  }
}
