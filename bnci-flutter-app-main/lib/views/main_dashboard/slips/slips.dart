import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/connections_model.dart';
import 'package:bnci/model/home_model.dart';
import 'package:bnci/model/meetups_model.dart';
import 'package:bnci/model/testimonial_model.dart';
import 'package:bnci/routes/app_routes.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class Slips extends StatefulWidget {
  const Slips({super.key});

  @override
  State<Slips> createState() => _SlipsState();
}

class _SlipsState extends State<Slips> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late HomeController homeController;
  final ScrollController _filterScrollController = ScrollController();
  bool _isLoading = false;
  bool _isMenuOpen = false;
  String _selectedFilter = 'All';
  bool _canScrollFilterLeft = false;
  bool _canScrollFilterRight = false;

  static const List<String> _filterNames = [
    'All',
    'Connection',
    'One-to-One',
    'TYFCB',
    'Testimonial',
  ];

  final Map<String, GlobalKey> _filterChipKeys = {};
  final GlobalKey _filterScrollAreaKey = GlobalKey();

  GlobalKey _chipKeyFor(String name) {
    return _filterChipKeys.putIfAbsent(name, () => GlobalObjectKey(name));
  }

  // Cache for loaded slips to prevent re-sorting on every frame
  List<_SlipItem>? _cachedGivenSlips;
  List<_SlipItem>? _cachedReceivedSlips;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    homeController = context.read<HomeController>();
    homeController.addListener(_onHomeControllerUpdate);
    _filterScrollController.addListener(_updateFilterScrollButtons);

    _tabController.addListener(() {
      if (mounted) {
        setState(() {
          _selectedFilter = 'All';
          _isMenuOpen = false;
        });
        try {
          if (_filterScrollController.hasClients) {
            _filterScrollController.jumpTo(0);
          }
        } catch (_) {}
        _scheduleFilterScrollButtonUpdate();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadData();
      _scheduleFilterScrollButtonUpdate();
    });
  }

  @override
  void dispose() {
    homeController.removeListener(_onHomeControllerUpdate);
    _filterScrollController.removeListener(_updateFilterScrollButtons);
    _filterScrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _scheduleFilterScrollButtonUpdate() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _updateFilterScrollButtons();
    });
  }

  void _updateFilterScrollButtons() {
    if (!mounted) return;

    try {
      var canScrollLeft = false;
      var canScrollRight = false;

      if (_filterScrollController.hasClients) {
        final position = _filterScrollController.position;
        canScrollLeft = position.pixels > 1;
        canScrollRight = position.maxScrollExtent > 0 &&
            position.pixels < position.maxScrollExtent - 1;
      }

      final scrollBox =
          _filterScrollAreaKey.currentContext?.findRenderObject() as RenderBox?;
      if (scrollBox != null && scrollBox.hasSize) {
        final viewportLeft = scrollBox.localToGlobal(Offset.zero).dx;
        final viewportRight = viewportLeft + scrollBox.size.width;
        const edgeTolerance = 4.0;

        for (final name in _filterNames) {
          final chipBox =
              _chipKeyFor(name).currentContext?.findRenderObject() as RenderBox?;
          if (chipBox == null || !chipBox.hasSize) continue;

          final chipLeft = chipBox.localToGlobal(Offset.zero).dx;
          final chipRight = chipLeft + chipBox.size.width;
          if (chipLeft < viewportLeft - edgeTolerance) {
            canScrollLeft = true;
          }
          if (chipRight > viewportRight + edgeTolerance) {
            canScrollRight = true;
          }
        }
      }

      if (canScrollLeft != _canScrollFilterLeft ||
          canScrollRight != _canScrollFilterRight) {
        setState(() {
          _canScrollFilterLeft = canScrollLeft;
          _canScrollFilterRight = canScrollRight;
        });
      }
    } catch (_) {
      // ScrollController may be detached during hot reload or dispose.
    }
  }

  void _scrollFilters(int direction) {
    if (!mounted || direction == 0) return;

    try {
      final scrollBox =
          _filterScrollAreaKey.currentContext?.findRenderObject() as RenderBox?;
      if (scrollBox == null || !scrollBox.hasSize) return;

      final viewportLeft = scrollBox.localToGlobal(Offset.zero).dx;
      final viewportRight = viewportLeft + scrollBox.size.width;
      const edgeTolerance = 4.0;

      if (direction > 0) {
        for (final name in _filterNames) {
          final chipContext = _chipKeyFor(name).currentContext;
          final chipBox =
              chipContext?.findRenderObject() as RenderBox?;
          if (chipContext == null || chipBox == null || !chipBox.hasSize) {
            continue;
          }

          final chipLeft = chipBox.localToGlobal(Offset.zero).dx;
          final chipRight = chipLeft + chipBox.size.width;
          if (chipRight > viewportRight + edgeTolerance) {
            Scrollable.ensureVisible(
              chipContext,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              alignment: 0.05,
            ).whenComplete(() {
              if (mounted) _updateFilterScrollButtons();
            });
            return;
          }
        }
      } else {
        for (final name in _filterNames.reversed) {
          final chipContext = _chipKeyFor(name).currentContext;
          final chipBox =
              chipContext?.findRenderObject() as RenderBox?;
          if (chipContext == null || chipBox == null || !chipBox.hasSize) {
            continue;
          }

          final chipLeft = chipBox.localToGlobal(Offset.zero).dx;
          if (chipLeft < viewportLeft - edgeTolerance) {
            Scrollable.ensureVisible(
              chipContext,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              alignment: 0.95,
            ).whenComplete(() {
              if (mounted) _updateFilterScrollButtons();
            });
            return;
          }
        }
      }

      _updateFilterScrollButtons();
    } catch (_) {
      // Ignore if widgets are not laid out yet.
    }
  }

  Widget _buildFilterScrollButton({
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(
          icon,
          size: 22,
          color: active
              ? AppColors.primary
              : AppColors.darkGrey.withOpacity(0.35),
        ),
      ),
    );
  }

  void _onHomeControllerUpdate() {
    if (mounted) {
      setState(() {
        _clearCache();
      });
    }
  }

  void _clearCache() {
    _cachedGivenSlips = null;
    _cachedReceivedSlips = null;
  }

  Future<void> _navigateAndRefresh(String route, {Object? extra}) async {
    setState(() => _isMenuOpen = false);
    if (extra != null) {
      await context.pushNamed(route, extra: extra);
    } else {
      await context.pushNamed(route);
    }
    if (mounted) {
      await loadData();
    }
  }

  Future<void> loadData() async {
    setState(() {
      _isLoading = true;
      _clearCache();
    });
    try {
      await Future.wait([
        homeController.getConnections(),
        homeController.getAllMeetups(),
        homeController.getReceivedBusiness(),
        homeController.getAcceptedBusiness(),
        homeController.getTestimonials(),
        homeController.getTrainingPresentation(type: 'training'),
        homeController.getAppreciations(),
      ]);
    } catch (e) {
      debugPrint("Error loading slips data: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _clearCache();
        });
        _scheduleFilterScrollButtonUpdate();
      }
    }
  }

  List<_SlipItem> _getGivenSlips() {
    final List<_SlipItem> items = [];

    // Connections (referrals + member connections)
    final connections = homeController.connectionsData.data ?? [];
    for (var conn in connections) {
      if (conn.connection == "given") {
        final isMemberConnection = conn.referralType == 'Connection';
        items.add(_SlipItem(
          type: 'Connection',
          date: _parseDate(conn.createdAt ?? conn.connectionDate),
          title: isMemberConnection
              ? (conn.referedToMemberDetails?.name ?? 'Connection Request')
              : (conn.referedToMemberDetails?.name ??
                  conn.referingMemberDetails?.referingMember ??
                  'Connection'),
          subtitle: isMemberConnection
              ? '${conn.location ?? ''} | ${conn.requirements ?? ''} ${conn.note ?? ''}'
              : (conn.requirements ?? conn.note ?? ''),
          icon: isMemberConnection ? AppIcons.presentation : AppIcons.connections,
          originalData: conn,
          isReceived: false,
        ));
      }
    }

    // Meetups (One-to-Ones)
    final meetups = homeController.meetupsData.data ?? [];
    for (var meetup in meetups) {
      if (meetup.connection != 'received') {
        items.add(_SlipItem(
          type: 'One-to-One',
          date: _parseDate(meetup.createdAt ?? meetup.meetupDate),
          title: meetup.meetupMember?.name ?? 'PERSONAL MEET',
          subtitle: meetup.discussion ?? meetup.meetupLocation ?? '',
          icon: AppIcons.meetup,
          originalData: meetup,
          isReceived: false,
        ));
      }
    }

    // Testimonials Given
    final testimonials = homeController.testimonialData.data ?? [];
    for (var test in testimonials) {
      if (test.type == "given") {
        items.add(_SlipItem(
          type: 'Testimonial',
          date: _parseDate(test.createdAt),
          title: test.receiverName ?? 'Testimonial',
          subtitle: test.receiverCompanyName ?? '',
          icon: AppIcons.message,
          originalData: test,
          isReceived: false,
        ));
      }
    }

    // TYFCBs Given (via appreciation table)
    final appreciations = homeController.appreciationData.data ?? [];
    for (var appr in appreciations) {
      if (appr.type == 'given') {
        items.add(_SlipItem(
          type: 'TYFCB',
          date: _parseDate(appr.createdAt),
          title: appr.receiverName ?? 'TCBV Given',
          subtitle: appr.remarks ?? '',
          amount: appr.businessAmount ?? '',
          icon: AppIcons.businessReceived,
          originalData: appr,
          isReceived: false,
        ));
      }
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  List<_SlipItem> _getReceivedSlips() {
    final List<_SlipItem> items = [];

    // Connections received (referrals + member connections)
    final connections = homeController.connectionsData.data ?? [];
    for (var conn in connections) {
      if (conn.connection == "received") {
        final isMemberConnection = conn.referralType == 'Connection';
        items.add(_SlipItem(
          type: 'Connection',
          date: _parseDate(conn.createdAt ?? conn.connectionDate),
          title: isMemberConnection
              ? (conn.referingMemberDetails?.referingMember ?? 'Connection Request')
              : (conn.referingMemberDetails?.referingMember ?? 'Connection'),
          subtitle: isMemberConnection
              ? '${conn.location ?? ''} | ${conn.requirements ?? ''} ${conn.note ?? ''}'
              : (conn.requirements ?? conn.note ?? ''),
          icon: isMemberConnection ? AppIcons.presentation : AppIcons.connections,
          originalData: conn,
          isReceived: true,
        ));
      }
    }

    // TYFCBs Received (via appreciation table)
    final appreciations = homeController.appreciationData.data ?? [];
    for (var appr in appreciations) {
      if (appr.type == 'received') {
        items.add(_SlipItem(
          type: 'TYFCB',
          date: _parseDate(appr.createdAt),
          title: appr.giverName ?? 'TCBV Received',
          subtitle: appr.remarks ?? '',
          amount: appr.businessAmount ?? '',
          icon: AppIcons.businessReceived,
          originalData: appr,
          isReceived: true,
        ));
      }
    }

    // Testimonials Received
    final testimonials = homeController.testimonialData.data ?? [];
    for (var test in testimonials) {
      if (test.type == "received") {
        items.add(_SlipItem(
          type: 'Testimonial',
          date: _parseDate(test.createdAt),
          title: test.giverName ?? 'Testimonial',
          subtitle: test.giverCompanyName ?? '',
          icon: AppIcons.message,
          originalData: test,
          isReceived: true,
        ));
      }
    }

    // Meetups (One-to-Ones) Received
    final meetups = homeController.meetupsData.data ?? [];
    for (var meetup in meetups) {
      if (meetup.connection == 'received') {
        items.add(_SlipItem(
          type: 'One-to-One',
          date: _parseDate(meetup.createdAt ?? meetup.meetupDate),
          title: meetup.meetupMember?.name ?? 'PERSONAL MEET',
          subtitle: meetup.discussion ?? meetup.meetupLocation ?? '',
          icon: AppIcons.meetup,
          originalData: meetup,
          isReceived: true,
        ));
      }
    }

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  DateTime _parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return DateTime.now();
    try {
      return DateTime.parse(dateStr);
    } catch (_) {
      return DateTime.now();
    }
  }

  String _formatDisplayDate(DateTime dateTime) {
    return DateFormat('MMMM dd yyyy').format(dateTime);
  }

  String? _normalizeInsideOutside(String? value) {
    final normalized = value?.trim().toLowerCase();
    if (normalized == 'inside') return 'Inside';
    if (normalized == 'outside') return 'Outside';
    return null;
  }

  String? _insideOutsideFromRemarks(String? remarks) {
    if (remarks == null || remarks.isEmpty) return null;
    final match = RegExp(r'Referral Type:\s*(Inside|Outside)', caseSensitive: false)
        .firstMatch(remarks);
    if (match == null) return null;
    return _normalizeInsideOutside(match.group(1));
  }

  String? _slipInsideOutside(dynamic data) {
    if (data is Connections) {
      return _normalizeInsideOutside(data.insideOutside) ??
          _normalizeInsideOutside(data.referralType);
    }
    if (data is Meetups) {
      return _normalizeInsideOutside(data.insideOutside);
    }
    if (data is AppreciationData) {
      return _normalizeInsideOutside(data.insideOutside) ??
          _insideOutsideFromRemarks(data.remarks);
    }
    if (data is TestimonialsData) {
      return _normalizeInsideOutside(data.insideOutside);
    }
    return null;
  }

  Widget _buildInsideOutsideBadge(String? insideOutside) {
    final label = _normalizeInsideOutside(insideOutside);
    if (label == null) return const SizedBox.shrink();

    final isInside = label == 'Inside';
    final color = isInside ? const Color(0xFF1B7F4E) : const Color(0xFFB45309);
    final background = isInside
        ? const Color(0xFFE8F7EF)
        : const Color(0xFFFFF4E5);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlipTypeChip(String type) {
    final color = AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        _filterDisplayName(type),
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  String _displaySubtitle(String subtitle) {
    final cleaned = subtitle
        .replaceAll(RegExp(r'^(N/A\s*\|\s*)+'), '')
        .replaceAll(RegExp(r'\s*\|\s*N/A'), '')
        .trim();
    if (cleaned.isEmpty || cleaned == 'N/A') return '';
    return cleaned;
  }

  Widget _buildSlipListCard(BuildContext context, _SlipItem item) {
    final insideOutside = _slipInsideOutside(item.originalData);
    final amountText = item.amount.isNotEmpty ? ' · ₹${item.amount}' : '';
    final subtitle = _displaySubtitle(item.subtitle);
    final typeColor = AppColors.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showSlipDetails(context, item),
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFECECEC)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 3, color: typeColor),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 9),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                _formatDisplayDate(item.date),
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.darkGrey,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildSlipTypeChip(item.type),
                              const Spacer(),
                              if (insideOutside != null)
                                _buildInsideOutsideBadge(insideOutside),
                            ],
                          ),
                          const SizedBox(height: 7),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: typeColor.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.all(6),
                                child: SvgPicture.asset(
                                  item.icon,
                                  colorFilter: ColorFilter.mode(
                                      typeColor, BlendMode.srcIn),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item.title}$amountText',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.darkText,
                                        height: 1.15,
                                      ),
                                    ),
                                    if (subtitle.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.darkGrey
                                              .withOpacity(0.85),
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: AppColors.darkGrey.withOpacity(0.4),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _filterDisplayName(String name) {
    switch (name) {
      case 'One-to-One':
        return 'PERSONAL MEET';
      case 'TYFCB':
        return 'TCBV';
      case 'Connection':
        return 'Connections';
      case 'Testimonial':
        return 'Testimonials';
      default:
        return name;
    }
  }

  Widget _buildFilterChip({
    required Key key,
    required String name,
    required bool isSelected,
  }) {
    final color = AppColors.primary;

    return KeyedSubtree(
      key: key,
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = name;
          });
        },
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : const Color(0xFFF5F5F7),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isSelected ? color : const Color(0xFFE5E7EB),
              width: 1.2,
            ),
          ),
          child: Center(
            child: Text(
              _filterDisplayName(name),
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? color : AppColors.darkText.withOpacity(0.8),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFF1F1F1), width: 1),
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: _buildFilterScrollButton(
              icon: Icons.chevron_left,
              active: _canScrollFilterLeft,
              onTap: () => _scrollFilters(-1),
            ),
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollUpdateNotification ||
                    notification is ScrollMetricsNotification) {
                  _updateFilterScrollButtons();
                }
                return false;
              },
              child: SingleChildScrollView(
                key: _filterScrollAreaKey,
                controller: _filterScrollController,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Row(
                  children: [
                    for (final name in _filterNames)
                      _buildFilterChip(
                        key: _chipKeyFor(name),
                        name: name,
                        isSelected: _selectedFilter == name,
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: _buildFilterScrollButton(
              icon: Icons.chevron_right,
              active: _canScrollFilterRight,
              onTap: () => _scrollFilters(1),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    
    // Lazy-load slip items once per build and cache them
    if (!_isLoading) {
      _cachedGivenSlips ??= _getGivenSlips();
      _cachedReceivedSlips ??= _getReceivedSlips();
    }

    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: AppBar(
          title: Text(
            'ACTIVITY FEED',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
              letterSpacing: 0.5,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.darkGrey,
                labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
                unselectedLabelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
                tabs: const [
                  Tab(text: 'GIVEN'),
                  Tab(text: 'RECEIVED'),
                ],
              ),
            ),
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  _buildFilterChips(),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildSlipsList(_cachedGivenSlips ?? []),
                        _buildSlipsList(_cachedReceivedSlips ?? []),
                      ],
                    ),
                  ),
                ],
              ),
        floatingActionButton: _isLoading
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (_isMenuOpen) ...[
                    _buildSpeedDialItem(
                      label: 'Guest',
                      iconPath: AppIcons.visitors,
                      color: AppColors.primary,
                      onTap: () => _navigateAndRefresh(AppRoutes.guests),
                    ),
                    const SizedBox(height: 12),
                    _buildSpeedDialItem(
                      label: 'Testimonial',
                      iconPath: AppIcons.message,
                      color: AppColors.primary,
                      onTap: () => _navigateAndRefresh(AppRoutes.addTestimonial),
                    ),
                    const SizedBox(height: 12),
                    _buildSpeedDialItem(
                      label: 'Connections',
                      iconPath: AppIcons.connections,
                      color: AppColors.primary,
                      onTap: () => _navigateAndRefresh(AppRoutes.addConnection),
                    ),
                    const SizedBox(height: 12),
                    _buildSpeedDialItem(
                      label: 'TCBV',
                      iconPath: AppIcons.businessReceived,
                      color: AppColors.primary,
                      onTap: () => _navigateAndRefresh(AppRoutes.addAppreciation),
                    ),
                    const SizedBox(height: 12),
                    _buildSpeedDialItem(
                      label: 'PERSONAL MEET',
                      iconPath: AppIcons.meetup,
                      color: AppColors.primary,
                      onTap: () => _navigateAndRefresh(AppRoutes.addMeetup),
                    ),
                    const SizedBox(height: 16),
                  ],
                  FloatingActionButton(
                    heroTag: 'speedDial',
                    onPressed: () {
                      setState(() {
                        _isMenuOpen = !_isMenuOpen;
                      });
                    },
                    backgroundColor: AppColors.primary,
                    child: Icon(
                      _isMenuOpen ? Icons.close : Icons.add,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSpeedDialItem({
    required String label,
    required String iconPath,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(11),
            child: SvgPicture.asset(
              iconPath,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSlipsList(List<_SlipItem> items) {
    final filteredItems = _selectedFilter == 'All'
        ? items
        : items.where((item) => item.type == _selectedFilter).toList();

    if (filteredItems.isEmpty) {
      return Center(
        child: Text(
          'No activity found',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.darkGrey,
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: filteredItems.length,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      separatorBuilder: (context, index) => const SizedBox(height: 9),
      itemBuilder: (context, index) {
        return _buildSlipListCard(context, filteredItems[index]);
      },
    );
  }

  void _showSlipDetails(BuildContext context, _SlipItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final data = item.originalData;
        return Container(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(10),
                      child: SvgPicture.asset(
                        item.icon,
                        colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _filterDisplayName(item.type).toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          Text(
                            item.title,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 30),
                ..._buildDetailFields(item),
                const SizedBox(height: 20),
                if (item.type == 'Connection' &&
                    item.isReceived &&
                    data is Connections &&
                    data.referralType == 'Connection' &&
                    data.connectionStatus == 'pending') ...[
                  Row(
                    children: [
                      Expanded(
                        child: CustomFullButton(
                          title: 'Accept',
                          onTap: () async {
                            final homeController = context.read<HomeController>();
                            final response = await homeController.businessStatusUpdate(
                              id: data.id ?? 0,
                              status: 'accept',
                              isReject: false,
                            );
                            if (!context.mounted) return;
                            if (response.status == Status.COMPLETED) {
                              CustomToast.show(context, title: 'Connection Accepted');
                              Navigator.pop(context);
                              loadData();
                            } else {
                              ExceptionHandler.handleUiException(
                                context: context,
                                status: response.status,
                                message: response.message,
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomOutLineButton(
                          title: 'Reject',
                          onTap: () async {
                            final homeController = context.read<HomeController>();
                            final response = await homeController.businessStatusUpdate(
                              id: data.id ?? 0,
                              status: 'reject',
                              isReject: true,
                            );
                            if (!context.mounted) return;
                            if (response.status == Status.COMPLETED) {
                              CustomToast.show(context, title: 'Connection Rejected');
                              Navigator.pop(context);
                              loadData();
                            } else {
                              ExceptionHandler.handleUiException(
                                context: context,
                                status: response.status,
                                message: response.message,
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildDetailFields(_SlipItem item) {
    final List<Widget> list = [];
    final data = item.originalData;

    Widget _detailRow(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.darkText,
              ),
            ),
          ],
        ),
      );
    }

    if (item.type == 'Connection' && data is Connections) {
      final isInsideOutsideReferral = data.referralType != 'Connection';
      if (isInsideOutsideReferral) {
        list.add(_detailRow('Date', _formatDisplayDate(item.date)));
        list.add(_detailRow('Referral Type', data.referralType ?? 'N/A'));
        list.add(_detailRow(
          'Chapter Scope',
          _normalizeInsideOutside(data.insideOutside ?? data.referralType) ??
              'N/A',
        ));
        list.add(_detailRow('Referral Rating', data.referralRating ?? 'N/A'));
        list.add(
            _detailRow('Referred Person Name', data.referingMember ?? 'N/A'));
        list.add(
            _detailRow('Contact Number', data.referingPersonContact ?? 'N/A'));
        list.add(_detailRow('Location', data.location ?? 'N/A'));
        list.add(_detailRow('Address', data.address ?? 'N/A'));
        list.add(_detailRow('Context', data.requirements ?? 'N/A'));
        list.add(_detailRow('Notes',
            (data.note != null && data.note!.isNotEmpty) ? data.note! : 'None'));
      } else {
        list.add(_detailRow('Date Created', _formatDisplayDate(item.date)));
        list.add(_detailRow(
          'Chapter Scope',
          _normalizeInsideOutside(data.insideOutside) ?? 'N/A',
        ));
      }
      list.add(
          _detailRow('Status', data.connectionStatus?.toUpperCase() ?? 'PENDING'));
    } else if (item.type == 'TYFCB') {
      list.add(_detailRow('Date', _formatDisplayDate(item.date)));
      list.add(_detailRow('Amount', '₹${item.amount}'));
      list.add(_detailRow(
        'Chapter Scope',
        _slipInsideOutside(data) ?? 'N/A',
      ));
      list.add(_detailRow('Remarks', item.subtitle.isNotEmpty ? item.subtitle : 'None'));
    } else if (item.type == 'One-to-One') {
      list.add(_detailRow('Date', _formatDisplayDate(item.date)));
      list.add(_detailRow(
        'Chapter Scope',
        _slipInsideOutside(data) ?? 'N/A',
      ));
      final meetup = data is Meetups ? data : null;
      final myselfName = item.isReceived
          ? meetup?.meetupMember?.name
          : meetup?.member?.name;
      list.add(_detailRow(
        'Myself',
        (myselfName != null && myselfName.trim().isNotEmpty)
            ? myselfName.trim()
            : 'N/A',
      ));
      final invitedByRaw = meetup?.invitedBy?.trim() ?? '';
      String invitedByLabel;
      if (invitedByRaw.toLowerCase() == 'myself' || invitedByRaw.isEmpty) {
        invitedByLabel = 'Myself';
      } else {
        final otherName = item.isReceived
            ? meetup?.member?.name
            : meetup?.meetupMember?.name;
        invitedByLabel =
            (otherName != null && otherName.trim().isNotEmpty)
                ? otherName.trim()
                : 'Invited By';
      }
      list.add(_detailRow('Invited By', invitedByLabel));
      list.add(_detailRow('Discussion', item.subtitle.isNotEmpty ? item.subtitle : 'N/A'));
    } else if (item.type == 'Testimonial' && data is TestimonialsData) {
      list.add(_detailRow('Date', _formatDisplayDate(item.date)));
      list.add(_detailRow(
        'Chapter Scope',
        _normalizeInsideOutside(data.insideOutside) ?? 'N/A',
      ));
      list.add(_detailRow('Company', item.subtitle.isNotEmpty ? item.subtitle : 'N/A'));
      list.add(_detailRow('Rating', '${data.rating ?? 0} / 5'));
      list.add(_detailRow('Review', data.review ?? 'None'));
    }

    return list;
  }
}

class _SlipItem {
  final String type;
  final DateTime date;
  final String title;
  final String subtitle;
  final String amount;
  final String icon;
  final dynamic originalData;
  final bool isReceived;

  _SlipItem({
    required this.type,
    required this.date,
    required this.title,
    required this.subtitle,
    this.amount = '',
    required this.icon,
    required this.originalData,
    this.isReceived = false,
  });
}
