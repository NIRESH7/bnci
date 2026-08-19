import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/chapter_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_search_field.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class ChapterHub extends StatefulWidget {
  const ChapterHub({
    super.key,
    required this.chapterId,
    required this.title,
    this.initialTab = 0,
  });

  final int chapterId;
  final String title;
  final int initialTab;

  @override
  State<ChapterHub> createState() => _ChapterHubState();
}

class _ChapterHubState extends State<ChapterHub>
    with SingleTickerProviderStateMixin {
  late HomeController homeController;
  late TabController tabController;
  late TextEditingController searchController;

  List<ChapterMemberData> allMembers = [];
  List<ChapterMemberData> filteredMembers = [];

  @override
  void initState() {
    super.initState();
    homeController = context.read<HomeController>();
    tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab.clamp(0, 1),
    );
    searchController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Future.wait([
      homeController.getChapterDetails(chapterId: widget.chapterId),
      homeController.getChapterMembers(chapterId: widget.chapterId),
    ]);
    if (!mounted) return;
    setState(() {
      allMembers = homeController.chapterMemberData.data ?? [];
      filteredMembers = List.from(allMembers);
    });
  }

  void _filterMembers(String value) {
    if (!mounted) return;
    setState(() {
      if (value.isEmpty) {
        filteredMembers = List.from(allMembers);
        return;
      }
      final query = value.toLowerCase();
      filteredMembers = allMembers.where((member) {
        final name = member.name?.toLowerCase() ?? '';
        final designation = member.designation?.toLowerCase() ?? '';
        final phone = member.phoneNumber?.toLowerCase() ?? '';
        final tags = member.businessTags ?? [];
        final tagMatch =
            tags.any((tag) => tag.toLowerCase().contains(query));
        return name.contains(query) ||
            designation.contains(query) ||
            phone.contains(query) ||
            tagMatch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();

    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: GenericColors.lightBgColor,
        appBar: ActionBar(
          title: (homeController.chapterDetailData.data?.chapterName ??
                  widget.title)
              .capitalize(),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              child: Container(
                height: 36,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: GenericColors.borderGrey),
                ),
                child: TabBar(
                  controller: tabController,
                  indicator: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.darkGrey,
                  labelStyle: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                  ),
                  unselectedLabelStyle: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    height: 1.1,
                  ),
                  labelPadding: EdgeInsets.zero,
                  tabs: const [
                    Tab(text: 'Details'),
                    Tab(text: 'Members'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children: [
                  _ChapterDetailsTab(
                    status: homeController.chapterDetailData.status,
                    detail: homeController.chapterDetailData.data,
                    message: homeController.chapterDetailData.message,
                    onRefresh: _loadData,
                  ),
                  _ChapterMembersTab(
                    status: homeController.chapterMemberData.status,
                    members: filteredMembers,
                    searchController: searchController,
                    onSearch: _filterMembers,
                    onRefresh: _loadData,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterDetailsTab extends StatelessWidget {
  const _ChapterDetailsTab({
    required this.status,
    required this.detail,
    required this.message,
    required this.onRefresh,
  });

  final Status status;
  final ChapterDetailData? detail;
  final String? message;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case Status.INITIAL:
      case Status.LOADING:
        return const Center(child: CustomLoadingIndicator());
      case Status.ERROR:
        return Center(
          child: CustomErrorTextWidget(title: message ?? 'Failed to load chapter'),
        );
      case Status.COMPLETED:
        final chapter = detail ?? ChapterDetailData();
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: onRefresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              _ChapterSummaryHeader(chapter: chapter),
              const SizedBox(height: 12),
              _DetailsCard(
                title: 'Location',
                items: [
                  _DetailItem(label: 'Area', value: chapter.area),
                  _DetailItem(label: 'District', value: chapter.district),
                  _DetailItem(label: 'State', value: chapter.state),
                  _DetailItem(label: 'Country', value: chapter.country),
                ],
              ),
              const SizedBox(height: 10),
              _DetailsCard(
                title: 'Chapter Info',
                items: [
                  _DetailItem(
                    label: 'Meeting Day',
                    value: chapter.chapterDayLabel ?? chapter.chapterDay,
                  ),
                  _DetailItem(label: 'Created By', value: chapter.createdBy),
                  _DetailItem(label: 'Contact', value: chapter.phoneNumber),
                ],
              ),
            ],
          ),
        );
    }
  }
}

class _ChapterSummaryHeader extends StatelessWidget {
  const _ChapterSummaryHeader({required this.chapter});

  final ChapterDetailData chapter;

  @override
  Widget build(BuildContext context) {
    final status = chapter.chapterStatus ?? chapter.status ?? 'inactive';
    final approval = chapter.approvalStatus ?? 'approved';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GenericColors.borderGrey),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: (chapter.chapterImage ?? '').isNotEmpty
                  ? CustomNetworkImage(imageUrl: chapter.chapterImage!)
                  : ColoredBox(
                      color: AppColors.primaryLightBg,
                      child: Icon(
                        Icons.groups_rounded,
                        color: AppColors.primary.withValues(alpha: 0.65),
                        size: 26,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chapter.chapterName?.capitalize() ?? 'Chapter',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                    height: 1.2,
                  ),
                ),
                if (chapter.locationLine.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    chapter.locationLine,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.darkGrey,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _MiniChip(
                      label: status.capitalize(),
                      color: _chipColor(status),
                    ),
                    _MiniChip(
                      label: approval.capitalize(),
                      color: _chipColor(approval),
                    ),
                    if ((chapter.chapterDayLabel ?? '').isNotEmpty)
                      _MiniChip(
                        label: chapter.chapterDayLabel!,
                        color: AppColors.primary,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _chipColor(String value) {
    final normalized = value.toLowerCase();
    if (normalized == 'active' || normalized == 'approved') {
      return GenericColors.darkGreen;
    }
    if (normalized == 'pending') return GenericColors.darkYellow;
    return GenericColors.darkRed;
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _DetailItem {
  const _DetailItem({required this.label, required this.value});

  final String label;
  final String? value;

  bool get hasValue => (value ?? '').trim().isNotEmpty;
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({
    required this.title,
    required this.items,
  });

  final String title;
  final List<_DetailItem> items;

  @override
  Widget build(BuildContext context) {
    final visible = items.where((item) => item.hasValue).toList();
    if (visible.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GenericColors.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          ...List.generate(visible.length, (index) {
            final item = visible[index];
            return Column(
              children: [
                if (index > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: GenericColors.borderGrey,
                    indent: 12,
                    endIndent: 12,
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text(
                          item.label,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.darkGrey,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: Text(
                          item.value!.capitalize(),
                          textAlign: TextAlign.right,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkText,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 2),
        ],
      ),
    );
  }
}

class _ChapterMembersTab extends StatelessWidget {
  const _ChapterMembersTab({
    required this.status,
    required this.members,
    required this.searchController,
    required this.onSearch,
    required this.onRefresh,
  });

  final Status status;
  final List<ChapterMemberData> members;
  final TextEditingController searchController;
  final ValueChanged<String> onSearch;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        children: [
          CustomSearchField(
            controller: searchController,
            hintText: 'Search members...',
            onChanged: onSearch,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Builder(
              builder: (context) {
                switch (status) {
                  case Status.INITIAL:
                  case Status.LOADING:
                    return const Center(child: CustomLoadingIndicator());
                  case Status.ERROR:
                    return const Center(
                      child: CustomErrorTextWidget(
                        title: 'Failed to load members',
                      ),
                    );
                  case Status.COMPLETED:
                    if (members.isEmpty) {
                      return const Center(
                        child: NoDataText(title: 'No members found'),
                      );
                    }
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: onRefresh,
                      child: ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: members.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          return ChapterMemberTile(member: members[index]);
                        },
                      ),
                    );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ChapterMemberTile extends StatelessWidget {
  const ChapterMemberTile({super.key, required this.member});

  final ChapterMemberData member;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.pushNamed(
          AppRoutes.chapterProfileInfo,
          extra: member.id,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: GenericColors.borderGrey),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 44,
                height: 44,
                child: CustomNetworkImage(imageUrl: member.image ?? ''),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name?.capitalize() ?? '',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    member.roleName != null && member.roleName!.isNotEmpty
                        ? '${member.designation?.capitalize() ?? ''} (${member.roleName})'
                        : member.designation?.capitalize() ?? '',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.darkGrey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if ((member.phoneNumber ?? '').isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      member.phoneNumber!,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SvgPicture.asset(
              AppIcons.arrowForward,
              height: 12,
              width: 12,
            ),
          ],
        ),
      ),
    );
  }
}
