import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/attendnance_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_date_picker.dart';
import 'package:bnci/views/widgets/custom_drop_downs.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class AddSubstitute extends StatefulWidget {
  const AddSubstitute({super.key});

  @override
  State<AddSubstitute> createState() => _AddSubstituteState();
}

class _AddSubstituteState extends State<AddSubstitute> {
  late HomeController homeController;
  final formKey = GlobalKey<FormState>();
  late TextEditingController attendanceNameController,
      mobileNumberController,
      dateController;

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    attendanceNameController = TextEditingController();
    dateController = TextEditingController();
    mobileNumberController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    attendanceNameController.dispose();
    mobileNumberController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> addSubstitute() async {
    final SubstituteData substituteData = SubstituteData(
      attendeeName: attendanceNameController.text.trim(),
      mobileNumber: '+91-${mobileNumberController.text.trim()}',
      attendingDate: dateController.text.trim(),
    );
    final response = await homeController.addSubstitute(
      substitute: substituteData,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: '${response.data}');
      context.pop();
      await homeController.getSubstitute();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'Add Substitute'),
        body: Form(
          key: formKey,
          child: ListView(
            padding: EdgeInsets.all(15),
            children: [
              HeaderTextWithReq(
                title: 'Attendee Name',
                isReq: false,
              ),
              SizedBox(height: 8),
              CustomTextField(
                controller: attendanceNameController,
                hintText: 'Type Attendee Name here',
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter attendance name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(
                title: 'Mobile Number',
                isReq: false,
              ),
              SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 80,
                    child: CustomCountryPicker(
                      onChanged: (value) {},
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: CustomTextField(
                      controller: mobileNumberController,
                      hintText: '10 digit mobile number',
                      inputType: TextInputType.number,
                      inputAction: TextInputAction.next,
                      maxLength: 10,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter mobile number';
                        } else if (value.length != 10) {
                          return 'Please enter 10 digit mobile number';
                        } else {
                          return null;
                        }
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(
                title: 'Attending Date',
                isReq: false,
              ),
              SizedBox(height: 8),
              CustomTextField(
                controller: dateController,
                hintText: 'Select attending date',
                inputType: TextInputType.number,
                inputAction: TextInputAction.next,
                isReadOnly: true,
                onTap: () async {
                  final DateTime? pickedDate =
                      await CustomDatePicker().selectCustomDate(context);
                  if (pickedDate != null) {
                    dateController.text =
                        DateFormat('dd-MMM-yyyy').format(pickedDate);
                  }
                },
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please select attending date';
                  }
                  return null;
                },
              )
            ],
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (homeController.apiResponse.status == Status.LOADING) ...[
              ButtonProgressBar(),
            ] else ...[
              CustomFullButton(
                title: 'Save',
                onTap: () async {
                  if (formKey.currentState!.validate()) {
                    await addSubstitute();
                  }
                },
              ),
            ]
          ],
        ),
      ),
    );
  }
}
