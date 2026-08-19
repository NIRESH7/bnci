import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/model/members_model.dart';
import 'package:bnci/model/home_model.dart' as hm;
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_search_field.dart';

class ReportsHubScreen extends StatefulWidget {
  const ReportsHubScreen({super.key});

  @override
  State<ReportsHubScreen> createState() => _ReportsHubScreenState();
}

class _ReportsHubScreenState extends State<ReportsHubScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late HomeController _homeController;
  final TextEditingController _districtSearchController =
      TextEditingController();

  String _selectedDistrict = 'All';
  String _memberSearchQuery = '';

  final List<String> _tamilNaduDistricts = [
    'All',
    'Chennai',
    'Coimbatore',
    'Madurai',
    'Trichy',
    'Salem',
    'Tiruppur',
    'Erode',
    'Vellore',
    'Thanjavur',
    'Tirunelveli',
    'Kanchipuram',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _homeController.getAllMembers();
      context.read<ProfileController>().getProfile();
      _homeController.getHome();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _districtSearchController.dispose();
    super.dispose();
  }

  List<Member> getFilteredMembers(List<Member> allMembers) {
    return allMembers.where((member) {
      final districtMatch = _selectedDistrict == 'All' ||
          (member.chapterName
                  ?.toLowerCase()
                  .contains(_selectedDistrict.toLowerCase()) ??
              false) ||
          (member.companyName
                  ?.toLowerCase()
                  .contains(_selectedDistrict.toLowerCase()) ??
              false) ||
          (member.businessTags?.any((tag) =>
                  tag.toLowerCase().contains(_selectedDistrict.toLowerCase())) ??
              false);

      final searchMatch = _memberSearchQuery.isEmpty ||
          (member.name
                  ?.toLowerCase()
                  .contains(_memberSearchQuery.toLowerCase()) ??
              false) ||
          (member.companyName
                  ?.toLowerCase()
                  .contains(_memberSearchQuery.toLowerCase()) ??
              false) ||
          (member.designation
                  ?.toLowerCase()
                  .contains(_memberSearchQuery.toLowerCase()) ??
              false) ||
          (member.phoneNumber
                  ?.toLowerCase()
                  .contains(_memberSearchQuery.toLowerCase()) ??
              false);

      return districtMatch && searchMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    _homeController = context.watch<HomeController>();
    final homeData = _homeController.homeData.data;
    final score = homeData?.score?.totalScore ?? 0;
    final weeklyOverview = homeData?.score ?? hm.Score();

    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'Reports & Analytics'),
        body: Column(
          children: [
            // Tab Bar
            Container(
              color: AppColors.scaffoldBackground,
              child: TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.darkGrey,
                indicatorWeight: 2,
                labelStyle: AppTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ).textStyle,
                unselectedLabelStyle: AppTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.darkGrey,
                ).textStyle,
                tabs: const [
                  Tab(text: 'Activity Report'),
                  Tab(text: 'District Report'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // ── Tab 1: Activity Report ──────────────────────────
                  RefreshIndicator(
                    onRefresh: () async => _homeController.getHome(),
                    color: AppColors.primary,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                      children: [
                        // Score card — clean, borderless
                        _ScoreCard(score: score),
                        const SizedBox(height: 20),
                        const Text(
                          'Activity Summary (Last 24 Weeks)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Stat rows — list style, no coloured cards
                        _buildStatRow(
                          icon: AppIcons.connections,
                          label: 'Connections',
                          value:
                              '${weeklyOverview.connections ?? weeklyOverview.connection ?? weeklyOverview.connects ?? 0}',
                        ),
                        _buildDivider(),
                        _buildStatRow(
                          icon: AppIcons.meetup,
                          label: 'PERSONAL MEET',
                          value: '${weeklyOverview.meetUp ?? 0}',
                        ),
                        _buildDivider(),
                        _buildStatRow(
                          icon: AppIcons.businessReceived,
                          label: 'Business Sent',
                          value: '₹${weeklyOverview.businessReceived ?? 0}',
                        ),
                        _buildDivider(),
                        _buildStatRow(
                          icon: AppIcons.message,
                          label: 'Testimonials',
                          value: '${weeklyOverview.testimonial ?? 0}',
                        ),
                        _buildDivider(),
                        _buildStatRow(
                          icon: AppIcons.visitors,
                          label: 'Guests Invited',
                          value: '${weeklyOverview.guest ?? 0}',
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  // ── Tab 2: District Report ──────────────────────────
                  Column(
                    children: [
                      // District chips
                      Container(
                        height: 40,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding:
                              const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _tamilNaduDistricts.length,
                          itemBuilder: (context, index) {
                            final district = _tamilNaduDistricts[index];
                            final isSelected =
                                _selectedDistrict == district;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedDistrict = district),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.lightGery
                                            .withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    district,
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.darkText,
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      // Search bar
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 2),
                        child: CustomSearchField(
                          controller: _districtSearchController,
                          hintText: 'Search members...',
                          onChanged: (val) =>
                              setState(() => _memberSearchQuery = val),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Members list
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            if (_homeController.membersData.status ==
                                Status.LOADING) {
                              return const Center(
                                  child: CircularProgressIndicator(
                                      color: AppColors.primary));
                            }
                            if (_homeController.membersData.status ==
                                Status.ERROR) {
                              return Center(
                                  child: Text(
                                    'Failed to load members',
                                    style: TextStyle(color: AppColors.darkGrey, fontSize: 12),
                                  ));
                            }
                            final allMembers =
                                _homeController.membersData.data ?? [];
                            final filtered = getFilteredMembers(allMembers);

                            if (filtered.isEmpty) {
                              return const Center(
                                child: Text(
                                  'No members found',
                                  style: TextStyle(color: AppColors.darkGrey, fontSize: 12),
                                ),
                              );
                            }

                            return ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final member = filtered[index];
                                return _MemberRow(
                                  member: member,
                                  onTap: () => context.pushNamed(
                                    AppRoutes.chapterProfileInfo,
                                    extra: member.id,
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow({
    required String icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: AppColors.primaryLightBg,
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              icon,
              height: 14,
              width: 14,
              colorFilter: const ColorFilter.mode(
                AppColors.primary,
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.darkText,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() => Divider(
        height: 1,
        thickness: 1,
        color: AppColors.lightGery.withValues(alpha: 0.2),
      );
}

// ── Score Card ─────────────────────────────────────────────────────────────────

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.score});

  final num score;

  @override
  Widget build(BuildContext context) {
    final label = score >= 70 ? 'Excellent Performance' : 'Active Member';

    return Container(
      width: double.maxFinite,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            'PERFORMANCE SCORE',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.7),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$score%',
            style: const TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Member Row ─────────────────────────────────────────────────────────────────

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member, required this.onTap});

  final Member member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            // Avatar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 40,
                height: 40,
                child: CustomNetworkImage(imageUrl: member.image ?? ''),
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name ?? '',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.darkText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    member.companyName ?? member.designation ?? '',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.darkGrey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if ((member.chapterName ?? '').isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      member.chapterName!,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 11, color: AppColors.darkGrey),
          ],
        ),
      ),
    );
  }
}
