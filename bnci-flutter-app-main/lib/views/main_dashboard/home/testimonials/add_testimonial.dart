import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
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
import 'package:bnci/views/widgets/custom_textfield.dart';

class AddTestimonial extends StatefulWidget {
  const AddTestimonial({super.key});

  @override
  State<AddTestimonial> createState() => _AddTestimonialState();
}

class _AddTestimonialState extends State<AddTestimonial> {
  late HomeController homeController;
  late TextEditingController reviewController;
  final formKey = GlobalKey<FormState>();

  List<Member> members = [];
  Member? selectedMember;
  int _rating = 0;

  @override
  void initState() {
    homeController = context.read<HomeController>();
    reviewController = TextEditingController();
    homeController.setTestimonialMember(null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getMembers();
    });
    super.initState();
  }

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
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

  Future<void> addTestimonial() async {
    final memberId = selectedMember?.id ?? homeController.testimonialMember?.id;
    if (memberId == null || memberId <= 0) {
      CustomToast.show(context, title: 'Please select a member from the list');
      return;
    }
    if (_rating == 0) {
      CustomToast.show(context, title: 'Please select a rating');
      return;
    }

    final response = await homeController.addTestimonial(
      review: reviewController.text.trim(),
      rating: _rating,
      testimonialWith: memberId,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      final data = response.data;
      final title = data is Map
          ? (data['message']?.toString() ?? 'Testimonial added')
          : (data?.toString() ?? 'Testimonial added');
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

  Widget _buildRatingBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () {
            setState(() {
              _rating = index + 1;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Icon(
              index < _rating ? Icons.star : Icons.star_border,
              color: const Color.fromARGB(255, 255, 200, 0),
              size: 32,
            ),
          ),
        );
      }),
    );
  }

  Widget _selectedMemberCard() {
    final member = selectedMember;
    if (member == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GenericColors.lightBgColor.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.textFieldBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selected Member',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.darkGrey,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            member.name ?? '',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
          if ((member.companyName ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              member.companyName!,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.darkGrey,
              ),
            ),
          ],
          if ((member.chapterName ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              member.chapterName!,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'Add Testimonial'),
        body: Builder(builder: (context) {
          if (homeController.membersData.status == Status.LOADING) {
            return const Center(child: CircularProgressIndicator());
          }

          return Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.all(15),
              children: [
                HeaderTextWithReq(
                  title: 'Select Member',
                  isReq: true,
                ),
                const SizedBox(height: 8),
                ReferringMemberAutoComplete(
                  items: members,
                  hintText: 'Search member',
                  selectedMemberId: selectedMember?.id,
                  onSelected: (member) {
                    homeController.setTestimonialMember(member);
                    setState(() {
                      selectedMember = member;
                    });
                  },
                  onCleared: () {
                    homeController.setTestimonialMember(null);
                    setState(() {
                      selectedMember = null;
                    });
                  },
                ),
                _selectedMemberCard(),
                const SizedBox(height: 15),
                HeaderTextWithReq(
                  title: 'Rating',
                  isReq: true,
                ),
                const SizedBox(height: 8),
                _buildRatingBar(),
                const SizedBox(height: 15),
                HeaderTextWithReq(
                  title: 'Review Content',
                  isReq: true,
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: reviewController,
                  inputType: TextInputType.multiline,
                  inputAction: TextInputAction.done,
                  maxLines: 6,
                  maxLength: 5000,
                  hintText: 'Write your review here (max 1000 words)...',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter review content';
                    }
                    if (value.trim().split(RegExp(r'\s+')).length > 1000) {
                      return 'Review cannot exceed 1000 words';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
              ],
            ),
          );
        }),
        bottomNavigationBar: homeController.membersData.status == Status.LOADING
            ? const SizedBox(height: 5)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (homeController.apiResponse.status == Status.LOADING)
                    ButtonProgressBar()
                  else
                    CustomFullButton(
                      title: 'Save',
                      onTap: () async {
                        if (formKey.currentState!.validate()) {
                          await addTestimonial();
                        }
                      },
                    ),
                ],
              ),
      ),
    );
  }
}
