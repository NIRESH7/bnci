import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:bnci/controller/auth_controller.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/controller/profile_controller.dart';
import 'package:bnci/model/home_model.dart';
import 'package:bnci/model/chapter_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  List<UpcomingEvent> _events = [];
  UpcomingEvent? _selectedEvent;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // Selected Chapter
  ChapterData? _selectedChapter;

  // Track which member IDs are checked (selected for attendance marking)
  final Set<int> _checkedMemberIds = {};

  // Track the actual attendance status (present/absent) for marked members
  final Map<int, String> _attendanceMap = {}; // memberId -> 'present' / 'absent'

  // Track the member objects that are marked
  final Map<int, ChapterMemberData> _markedMembers = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    final homeController = context.read<HomeController>();
    
    // Fetch chapters list
    homeController.getChapters();

    // Fetch events list
    homeController.getAllEvents().then((response) {
      if (response.status == Status.COMPLETED && response.data != null) {
        setState(() {
          _events = response.data!;
        });
      }
    });
  }

  void _updateDateFromEvent(UpcomingEvent event) {
    if (event.eventDate != null) {
      final dateClean = event.eventDate!.trim();
      try {
        _selectedDate = DateFormat('dd-MM-yyyy').parse(dateClean);
      } catch (_) {
        try {
          _selectedDate = DateFormat('yyyy-MM-dd').parse(dateClean);
        } catch (_) {
          // Keep current date as fallback
        }
      }
    }
  }

  void _markMember(ChapterMemberData member, String status) {
    if (member.id == null) return;
    setState(() {
      _attendanceMap[member.id!] = status;
      _markedMembers[member.id!] = member;
    });

    // Submit this single attendance record immediately
    _submitSingleAttendance(member.id!, status);
  }

  Future<void> _submitSingleAttendance(int memberId, String status) async {
    if (_selectedEvent == null) {
      CustomToast.show(context, title: 'Please select an event first.');
      return;
    }

    final authController = context.read<AuthController>();
    final dateStr = DateFormat('dd-MM-yyyy').format(_selectedDate);

    final records = [
      {'memberId': memberId, 'attendingStatus': status},
    ];

    try {
      final response = await authController.markAttendance(
        date: dateStr,
        records: records,
      );

      if (mounted) {
        if (response.status == Status.COMPLETED) {
          CustomToast.show(
            context,
            title: '${_markedMembers[memberId]?.name ?? "Member"} marked as $status!',
          );
        } else {
          CustomToast.show(
            context,
            title: response.message ?? 'Failed to mark attendance.',
          );
          // Revert on failure
          setState(() {
            _attendanceMap.remove(memberId);
            _markedMembers.remove(memberId);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        CustomToast.show(context, title: 'Error: $e');
        setState(() {
          _attendanceMap.remove(memberId);
          _markedMembers.remove(memberId);
        });
      }
    }
  }



  @override
  Widget build(BuildContext context) {
    final homeController = context.watch<HomeController>();
    final membersResponse = homeController.chapterMemberData;

    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: const ActionBar(
          title: 'Mark Attendance',
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  // ---- Step 1: Event Selector ----
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.event_rounded,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'STEP 1: SELECT EVENT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF94A3B8),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonHideUnderline(
                          child: DropdownButtonFormField<UpcomingEvent>(
                            value: _selectedEvent,
                            hint: const Text(
                              'Choose an event...',
                              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                            ),
                            isExpanded: true,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              border: OutlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFFCBD5E1)),
                                borderRadius: BorderRadius.all(Radius.circular(8)),
                              ),
                            ),
                            items: _events.map((e) {
                              return DropdownMenuItem<UpcomingEvent>(
                                value: e,
                                child: Text(
                                  '${e.eventName ?? "Unnamed"} — ${e.eventDate ?? ""}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF0F172A),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedEvent = val;
                                  _updateDateFromEvent(val);
                                });
                              }
                            },
                          ),
                        ),
                        if (_selectedEvent != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFBBF7D0)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFF16A34A)),
                                const SizedBox(width: 6),
                                Text(
                                  DateFormat('EEEE, d MMMM yyyy').format(_selectedDate),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF15803D),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // ---- Step 2: Chapter Selector ----
                  if (_selectedEvent != null)
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.business_rounded,
                                  color: AppColors.primary,
                                  size: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'STEP 2: SELECT CHAPTER',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF94A3B8),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          DropdownButtonHideUnderline(
                            child: DropdownButtonFormField<ChapterData>(
                              value: _selectedChapter,
                              hint: const Text(
                                'Choose a chapter...',
                                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                              ),
                              isExpanded: true,
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFFCBD5E1)),
                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                ),
                              ),
                              items: (homeController.chaptersData.data ?? []).map((c) {
                                return DropdownMenuItem<ChapterData>(
                                  value: c,
                                  child: Text(
                                    c.chapterName ?? "Unnamed Chapter",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF0F172A),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedChapter = val;
                                    _checkedMemberIds.clear();
                                    _attendanceMap.clear();
                                    _markedMembers.clear();
                                  });
                                  if (val.id != null) {
                                    homeController.getChapterMembers(chapterId: val.id!);
                                  }
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                  // ---- Placeholders if event/chapter not selected ----
                  if (_selectedEvent == null)
                    _buildPlaceholder(
                      icon: Icons.event_note_rounded,
                      title: 'Select an event first',
                      subtitle: 'Choose an event from the dropdown above\nto start marking attendance.',
                    )
                  else if (_selectedChapter == null)
                    _buildPlaceholder(
                      icon: Icons.business_rounded,
                      title: 'Select a chapter next',
                      subtitle: 'Choose a chapter to view members\nand record attendance.',
                    )
                  else ...[
                    // ---- Step 3: Select Members ----
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.people_rounded,
                              color: AppColors.primary,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'STEP 3: SELECT MEMBERS TO MARK',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Search Input
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          hintText: 'Search member by name...',
                          hintStyle: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                          prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    // Load Members List with checkboxes
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Builder(builder: (context) {
                          switch (membersResponse.status) {
                            case Status.INITIAL:
                            case Status.LOADING:
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24.0),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            case Status.ERROR:
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Text(
                                    membersResponse.message ?? 'An error occurred',
                                    style: const TextStyle(color: Color(0xFF64748B)),
                                  ),
                                ),
                              );
                            case Status.COMPLETED:
                              var members = membersResponse.data ?? [];
                              if (_searchQuery.isNotEmpty) {
                                members = members
                                    .where((m) =>
                                        m.name?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false)
                                    .toList();
                              }

                              if (members.isEmpty) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(24.0),
                                    child: Text(
                                      'No members found.',
                                      style: TextStyle(color: Color(0xFF64748B)),
                                    ),
                                  ),
                                );
                              }

                              return Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            for (var m in members) {
                                              if (m.id != null) {
                                                _checkedMemberIds.add(m.id!);
                                              }
                                            }
                                          });
                                        },
                                        child: const Text('Select All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            _checkedMemberIds.clear();
                                            _attendanceMap.clear();
                                            _markedMembers.clear();
                                          });
                                        },
                                        child: const Text('Clear All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  ...members.map((member) => _buildSelectionTile(member)),
                                ],
                              );
                          }
                        }),
                      ),
                    ),

                    // ---- Step 4: Mark Attendance for Selected Members ----
                    if (_checkedMemberIds.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      Container(
                        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.rule_rounded,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'STEP 4: MARK PRESENT / ABSENT',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF94A3B8),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Builder(builder: (context) {
                          final allMembers = membersResponse.data ?? [];
                          final selectedMembers = allMembers
                              .where((m) => _checkedMemberIds.contains(m.id))
                              .toList();

                          return Column(
                            children: selectedMembers
                                .map((member) => _buildMarkingCard(member))
                                .toList(),
                          );
                        }),
                      ),
                    ],
                  ],
                ],
              ),
            ),

            // ---- Summary Footer ----
            if (_markedMembers.isNotEmpty)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: const Border(
                    top: BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_attendanceMap.values.where((v) => v == "present").length} Present  •  ${_attendanceMap.values.where((v) => v == "absent").length} Absent',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_markedMembers.length} member(s) marked',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : () {
                        context.read<AuthController>().getAttendanceLog();
                        CustomToast.show(context, title: 'Attendance saved!');
                        Navigator.pop(context);
                      },
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Done', style: TextStyle(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionTile(ChapterMemberData member) {
    final isChecked = _checkedMemberIds.contains(member.id);
    return CheckboxListTile(
      value: isChecked,
      title: Text(
        member.name ?? '',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      subtitle: Text(member.designation ?? 'Member', style: const TextStyle(fontSize: 12)),
      secondary: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFF8FAFC),
        ),
        child: ClipOval(
          child: (member.image != null && member.image!.isNotEmpty)
              ? Image.network(
                  member.image!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildInitials(member.name),
                )
              : _buildInitials(member.name),
        ),
      ),
      onChanged: (val) {
        setState(() {
          if (val == true) {
            _checkedMemberIds.add(member.id!);
          } else {
            _checkedMemberIds.remove(member.id!);
            _attendanceMap.remove(member.id!);
            _markedMembers.remove(member.id!);
          }
        });
      },
      activeColor: AppColors.primary,
      controlAffinity: ListTileControlAffinity.trailing,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildMarkingCard(ChapterMemberData member) {
    final isMarked = _attendanceMap.containsKey(member.id);
    final isPresent = _attendanceMap[member.id] == 'present';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMarked
              ? (isPresent ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2))
              : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF8FAFC),
            ),
            child: ClipOval(
              child: (member.image != null && member.image!.isNotEmpty)
                  ? Image.network(
                      member.image!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildInitials(member.name),
                    )
                  : _buildInitials(member.name),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              member.name ?? '',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          Row(
            children: [
              _buildStatusChip(
                label: 'Present',
                isActive: isMarked && isPresent,
                activeColor: const Color(0xFF10B981),
                onTap: () => _markMember(member, 'present'),
              ),
              const SizedBox(width: 6),
              _buildStatusChip(
                label: 'Absent',
                isActive: isMarked && !isPresent,
                activeColor: const Color(0xFFEF4444),
                onTap: () => _markMember(member, 'absent'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: const Color(0xFF94A3B8),
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF94A3B8),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitials(String? name) {
    final initials = (name ?? 'M')
        .trim()
        .split(' ')
        .map((l) => l.isNotEmpty ? l[0] : '')
        .take(2)
        .join()
        .toUpperCase();
    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }

  Widget _buildStatusChip({
    required String label,
    required bool isActive,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withValues(alpha: 0.1) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isActive ? activeColor.withValues(alpha: 0.3) : Colors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isActive ? activeColor : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
