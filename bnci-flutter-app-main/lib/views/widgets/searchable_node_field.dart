import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bnci/model/hierarchy_node_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';

/// Compact searchable dropdown attached to the field (scrollable list).
class SearchableNodeField extends StatefulWidget {
  const SearchableNodeField({
    super.key,
    required this.hintText,
    required this.items,
    required this.onSelected,
    this.selectedName,
    this.enabled = true,
    this.emptyMessage,
  });

  final String hintText;
  final String? selectedName;
  final List<HierarchyNodeData> items;
  final ValueChanged<HierarchyNodeData> onSelected;
  final bool enabled;
  final String? emptyMessage;

  @override
  State<SearchableNodeField> createState() => _SearchableNodeFieldState();
}

class _SearchableNodeFieldState extends State<SearchableNodeField> {
  final LayerLink _layerLink = LayerLink();
  final GlobalKey _fieldKey = GlobalKey();
  final TextEditingController _searchController = TextEditingController();
  OverlayEntry? _overlayEntry;
  List<HierarchyNodeData> _filtered = [];
  bool _isOpen = false;

  static _SearchableNodeFieldState? _openInstance;

  @override
  void dispose() {
    if (_openInstance == this) _openInstance = null;
    _removeOverlay();
    _searchController.dispose();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _isOpen = false;
    _searchController.clear();
    if (_openInstance == this) _openInstance = null;
  }

  void _closeOthers() {
    if (_openInstance != null && _openInstance != this) {
      _openInstance!._removeOverlay();
      _openInstance!.setState(() {});
    }
  }

  void _toggleDropdown() {
    if (!widget.enabled) return;

    if (widget.items.isEmpty) {
      final msg =
          widget.emptyMessage ?? 'No ${widget.hintText.toLowerCase()} available';
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    if (_isOpen) {
      setState(() => _removeOverlay());
      return;
    }

    _closeOthers();
    _filtered = List.from(widget.items);
    _overlayEntry = _buildOverlay();
    Overlay.of(context).insert(_overlayEntry!);
    _openInstance = this;
    setState(() => _isOpen = true);
  }

  void _onSearch(String query) {
    final q = query.trim().toLowerCase();
    _filtered = q.isEmpty
        ? List.from(widget.items)
        : widget.items
            .where((n) => (n.name ?? '').toLowerCase().contains(q))
            .toList();
    _overlayEntry?.markNeedsBuild();
  }

  void _select(HierarchyNodeData item) {
    _removeOverlay();
    setState(() {});
    widget.onSelected(item);
  }

  OverlayEntry _buildOverlay() {
    final fieldBox = _fieldKey.currentContext!.findRenderObject() as RenderBox;
    final fieldSize = fieldBox.size;
    final fieldOffset = fieldBox.localToGlobal(Offset.zero);
    final screenHeight = MediaQuery.of(context).size.height;
    const dropdownMaxHeight = 240.0;
    final spaceBelow =
        screenHeight - fieldOffset.dy - fieldSize.height - 16;
    final showAbove =
        spaceBelow < dropdownMaxHeight && fieldOffset.dy > spaceBelow;

    return OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            // Dim barrier so State/District labels don't show through
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  _removeOverlay();
                  setState(() {});
                },
                child: Container(color: Colors.black.withValues(alpha: 0.12)),
              ),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: showAbove ? Alignment.topLeft : Alignment.bottomLeft,
              followerAnchor:
                  showAbove ? Alignment.bottomLeft : Alignment.topLeft,
              offset: showAbove ? const Offset(0, -4) : const Offset(0, 4),
              child: Material(
                elevation: 8,
                shadowColor: Colors.black26,
                borderRadius: BorderRadius.circular(10),
                color: Colors.white,
                child: SizedBox(
                  width: fieldSize.width,
                  height: dropdownMaxHeight,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          onChanged: _onSearch,
                          style: GoogleFonts.inter(fontSize: 13),
                          cursorColor: AppColors.primary,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'Search…',
                            hintStyle: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.secondaryColor,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            prefixIconConstraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            filled: true,
                            fillColor: GenericColors.lightBgColor,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _filtered.isEmpty
                            ? Center(
                                child: Text(
                                  'No results',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: AppColors.darkGrey,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: _filtered.length,
                                itemBuilder: (context, index) {
                                  final item = _filtered[index];
                                  final isSelected =
                                      item.name == widget.selectedName;
                                  return InkWell(
                                    onTap: () => _select(item),
                                    child: Container(
                                      color: isSelected
                                          ? AppColors.primaryLightBg
                                          : Colors.transparent,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.name ?? '',
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.inter(
                                                fontSize: 14,
                                                fontWeight: isSelected
                                                    ? FontWeight.w600
                                                    : FontWeight.w400,
                                                color: AppColors.darkText,
                                              ),
                                            ),
                                          ),
                                          if (isSelected)
                                            const Icon(
                                              Icons.check_rounded,
                                              size: 16,
                                              color: AppColors.primary,
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasValue =
        widget.selectedName != null && widget.selectedName!.trim().isNotEmpty;
    final isEmptyList = widget.enabled && widget.items.isEmpty;
    final displayText = hasValue
        ? widget.selectedName!
        : (isEmptyList && widget.emptyMessage != null
            ? widget.emptyMessage!
            : widget.hintText);
    final displayColor = !widget.enabled
        ? AppColors.secondaryColor
        : hasValue
            ? AppColors.darkText
            : (isEmptyList
                ? GenericColors.darkRed.withValues(alpha: 0.75)
                : AppColors.secondaryColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: widget.hintText,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkText,
                ),
              ),
              TextSpan(
                text: ' *',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        CompositedTransformTarget(
          link: _layerLink,
          child: Material(
            key: _fieldKey,
            color: widget.enabled
                ? GenericColors.lightBgColor.withValues(alpha: 0.45)
                : GenericColors.lightBgColor,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: _toggleDropdown,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _isOpen
                        ? AppColors.primary
                        : (isEmptyList && !hasValue
                            ? GenericColors.borderRed
                            : AppColors.textFieldBorderColor),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayText,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: displayColor,
                        ),
                      ),
                    ),
                    Icon(
                      isEmptyList && !hasValue
                          ? Icons.info_outline
                          : (_isOpen
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded),
                      size: 22,
                      color: widget.enabled
                          ? AppColors.darkGrey
                          : AppColors.secondaryColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
