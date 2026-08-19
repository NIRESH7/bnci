import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/team_call_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/visitors/add_visitors.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_date_picker.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class AddPresentation extends StatefulWidget {
  const AddPresentation({super.key});

  @override
  State<AddPresentation> createState() => _AddPresentationState();
}

class _AddPresentationState extends State<AddPresentation> {
  late HomeController homeController;
  late TextEditingController titleController,
      locationController,
      dateController,
      timeController;

  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    // TODO: implement initState
    homeController = context.read<HomeController>();
    titleController = TextEditingController();
    locationController = TextEditingController();
    dateController = TextEditingController();
    timeController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    titleController.dispose();
    locationController.dispose();
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }

  Future<void> addPresentation() async {
    final response = await homeController.addPresentation(
      trainingData: TrainingPresentationData(
        title: titleController.text.trim(),
        location: locationController.text.trim(),
        date: dateController.text.trim(),
        time: timeController.text.trim(),
      ),
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: '${homeController.apiResponse.message}');
      context.pop();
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
      color: AppColors.scaffoldBackground,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'Add Presentation'),
        body: Form(
          key: formKey,
          child: ListView(
            padding: EdgeInsets.all(10),
            children: [
              HeaderTextWithReq(title: 'Title'),
              SizedBox(height: 8),
              CustomTextField(
                controller: titleController,
                hintText: 'Enter Your title',
                inputType: TextInputType.text,
                inputAction: TextInputAction.next,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter title';
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Location'),
              SizedBox(height: 8),
              CustomTextField(
                controller: locationController,
                hintText: 'Enter Your location',
                inputType: TextInputType.text,
                inputAction: TextInputAction.done,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter discussion';
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Date'),
              SizedBox(height: 8),
              CustomTextField(
                controller: dateController,
                hintText: 'select date',
                inputType: TextInputType.text,
                isReadOnly: true,
                onTap: () async {
                  final selectDate = await CustomDatePicker().selectCustomDate(
                    context,
                    firstDateTime: DateTime.now(),
                  );
                  if (selectDate != null) {
                    dateController.text =
                        DateFormat('dd-MM-yyyy').format(selectDate);
                  }
                },
                inputAction: TextInputAction.done,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please select date';
                  }
                  return null;
                },
              ),
              SizedBox(height: 15),
              HeaderTextWithReq(title: 'Time'),
              SizedBox(height: 8),
              CustomTextField(
                controller: timeController,
                hintText: 'Select time',
                inputType: TextInputType.text,
                isReadOnly: true,
                onTap: () async {
                  final pickedTime = await AppTimePicker.pickTime(
                    context: context,
                    primaryColor: AppColors.primary,
                    textTheme: Theme.of(context).textTheme,
                  );

                  if (pickedTime != null) {
                    timeController.text = pickedTime;
                  }
                },
                inputAction: TextInputAction.done,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please select time';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (homeController.apiResponse.status == Status.LOADING)
              ButtonProgressBar()
            else
              CustomFullButton(
                title: 'Submit',
                onTap: () async {
                  await addPresentation();
                },
              ),
          ],
        ),
      ),
    );
  }
}
