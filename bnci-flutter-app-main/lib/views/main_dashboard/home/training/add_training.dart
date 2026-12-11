import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/connections_model.dart';
import 'package:bnci/model/members_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/main_dashboard/home/connections/add_connection.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class AddTraining extends StatefulWidget {
  const AddTraining({super.key, this.eventId});

  final int? eventId;

  @override
  State<AddTraining> createState() => _AddTrainingState();
}

class _AddTrainingState extends State<AddTraining> {
  late HomeController homeController;
  final formKey = GlobalKey<FormState>();

  int? selectedMemberId;
  List<Member> members = [];

  @override
  void initState() {
    super.initState();
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getMembers();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> addConnectionRequest() async {
    if (selectedMemberId == null) {
      CustomToast.show(context, title: 'Please select a member');
      return;
    }
    final today = DateTime.now();
    final connectionDate = DateFormat('MMMM dd yyyy').format(today);
    
    final connections = Connections(
      referingMember: 'Connection Request',
      referedTo: selectedMemberId,
      referingPersonContact: 'N/A',
      address: 'N/A',
      location: 'N/A',
      referralType: 'Connection', // Distinguish it from Inside/Outside referrals
      referralRating: 'Good',
      requirements: 'Connection Request',
      note: 'Connection Request',
      connectionDate: connectionDate,
    );

    final response = await homeController.addConnection(connections: connections);
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      final data = response.data;
      final title = data is Map
          ? (data['message']?.toString() ?? 'Connection added')
          : (data?.toString() ?? 'Connection added');
      CustomToast.show(context, title: title);
      homeController.refreshHomeAndSlipStats();
      context.pop();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> getMembers() async {
    final response = await homeController.getAllMembers();
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      setState(() {
        members = response.data ?? [];
      });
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
        appBar: ActionBar(title: 'Add Connection'),
        body: Form(
          key: formKey,
          child: ListView(
            padding: EdgeInsets.all(15),
            children: [
              HeaderTextWithReq(title: 'Search Member'),
              SizedBox(height: 8),
              ReferringMemberAutoComplete(
                items: members,
                hintText: 'Search Member',
                onSelected: (member) {
                  setState(() {
                    selectedMemberId = member.id;
                  });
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
                title: 'Give Connection',
                onTap: () async {
                  if (formKey.currentState!.validate()) {
                    await addConnectionRequest();
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
