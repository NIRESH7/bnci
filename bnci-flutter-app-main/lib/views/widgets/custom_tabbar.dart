import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/images.dart';
import 'package:bnci/utils/constants/text_styles.dart';

class CustomTabBar extends StatefulWidget {
  const CustomTabBar({
    super.key,
    required this.tabController,
    this.onTap,
    required this.titles,
    this.isScrollable = false,
    this.showScrollArrows = false,
    this.tabAlignment = TabAlignment.fill,
    this.labelColor = AppColors.primary,
    this.tabBarIndicatorSize = TabBarIndicatorSize.label,
  });

  final TabController tabController;
  final ValueChanged<int>? onTap;
  final List<String> titles;
  final bool isScrollable;
  final bool showScrollArrows;
  final TabAlignment tabAlignment;
  final Color labelColor;
  final TabBarIndicatorSize tabBarIndicatorSize;

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar> {
  final ScrollController _scrollController = ScrollController();
  final List<GlobalKey> _tabKeys = [];
  bool _canScrollLeft = false;
  bool _canScrollRight = false;

  @override
  void initState() {
    super.initState();
    _tabKeys.addAll(List.generate(widget.titles.length, (_) => GlobalKey()));
    _scrollController.addListener(_updateScrollButtons);
    widget.tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollButtons());
  }

  @override
  void didUpdateWidget(CustomTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.titles.length != widget.titles.length) {
      _tabKeys
        ..clear()
        ..addAll(List.generate(widget.titles.length, (_) => GlobalKey()));
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _updateScrollButtons());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateScrollButtons);
    widget.tabController.removeListener(_onTabChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (widget.tabController.indexIsChanging) return;
    _scrollToSelectedTab();
  }

  void _updateScrollButtons() {
    if (!_scrollController.hasClients) return;

    final offset = _scrollController.offset;
    final maxExtent = _scrollController.position.maxScrollExtent;

    setState(() {
      _canScrollLeft = offset > 0;
      _canScrollRight = offset < maxExtent - 1;
    });
  }

  void _scrollBy(double delta) {
    if (!_scrollController.hasClients) return;

    final target = (_scrollController.offset + delta).clamp(
      0.0,
      _scrollController.position.maxScrollExtent,
    );

    _scrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _scrollToSelectedTab() {
    final index = widget.tabController.index;
    if (index < 0 || index >= _tabKeys.length) return;

    final tabContext = _tabKeys[index].currentContext;
    if (tabContext == null) return;

    Scrollable.ensureVisible(
      tabContext,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: 0.5,
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.titles.isNotEmpty, 'The titles list cannot be empty.');

    if (widget.showScrollArrows && widget.isScrollable) {
      return _buildScrollableTabBarWithArrows();
    }

    return TabBar(
      controller: widget.tabController,
      isScrollable: widget.isScrollable,
      tabAlignment: widget.tabAlignment,
      indicatorWeight: 2,
      labelColor: widget.labelColor,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(
          color: AppColors.primary,
          width: 2,
        ),
      ),
      unselectedLabelColor: AppColors.darkText,
      indicatorSize: widget.tabBarIndicatorSize,
      dividerColor: Colors.transparent,
      padding: const EdgeInsets.only(top: 10),
      labelStyle: AppTextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.primary,
      ).textStyle,
      onTap: widget.onTap,
      tabs: widget.titles
          .map(
            (title) => Tab(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildScrollableTabBarWithArrows() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          _ScrollArrowButton(
            isForward: false,
            enabled: _canScrollLeft,
            onTap: () => _scrollBy(-140),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(widget.titles.length, (index) {
                  return _ScrollableTabItem(
                    key: _tabKeys[index],
                    title: widget.titles[index],
                    tabController: widget.tabController,
                    index: index,
                    labelColor: widget.labelColor,
                    onTap: widget.onTap,
                  );
                }),
              ),
            ),
          ),
          _ScrollArrowButton(
            isForward: true,
            enabled: _canScrollRight,
            onTap: () => _scrollBy(140),
          ),
        ],
      ),
    );
  }
}

class _ScrollArrowButton extends StatelessWidget {
  const _ScrollArrowButton({
    required this.isForward,
    required this.enabled,
    required this.onTap,
  });

  final bool isForward;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset(
      AppIcons.arrowBack,
      width: 10,
      height: 16,
      colorFilter: ColorFilter.mode(
        enabled ? AppColors.primary : AppColors.darkText.withValues(alpha: 0.35),
        BlendMode.srcIn,
      ),
    );

    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: isForward ? Transform.flip(flipX: true, child: icon) : icon,
          ),
        ),
      ),
    );
  }
}

class _ScrollableTabItem extends StatelessWidget {
  const _ScrollableTabItem({
    super.key,
    required this.title,
    required this.tabController,
    required this.index,
    required this.labelColor,
    this.onTap,
  });

  final String title;
  final TabController tabController;
  final int index;
  final Color labelColor;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: tabController,
      builder: (context, child) {
        final isSelected = tabController.index == index;

        return GestureDetector(
          onTap: () {
            tabController.animateTo(index);
            onTap?.call(index);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: isSelected ? labelColor : AppColors.darkText,
              ).textStyle,
            ),
          ),
        );
      },
    );
  }
}

class CustomDivider extends StatelessWidget {
  const CustomDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: GenericColors.backButtonBgColor,
    );
  }
}
