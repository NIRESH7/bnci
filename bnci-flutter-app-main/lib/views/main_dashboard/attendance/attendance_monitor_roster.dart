import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/attendance_monitor_controller.dart';
import 'package:bnci/model/attendance_monitor_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_textfield.dart';

class _StatusStyle {
  final String label;
  final Color color;

  const _StatusStyle(this.label, this.color);

  static _StatusStyle? forKey(String? key) {
    switch (key) {
      case 'present':
        return const _StatusStyle('Present', Color(0xFF16A34A));
      case 'absent':
        return const _StatusStyle('Absent', Color(0xFFDC2626));
      case 'medical':
        return const _StatusStyle('Medical', Color(0xFF2563EB));
      case 'substitute':
        return const _StatusStyle('Substitute', Color(0xFF9333EA));
      default:
        return null;
    }
  }
}

class AttendanceMonitorRosterScreen extends StatefulWidget {
  final AttendanceMonitorChapter chapter;

  const AttendanceMonitorRosterScreen({super.key, required this.chapter});

  @override
  State<AttendanceMonitorRosterScreen> createState() =>
      _AttendanceMonitorRosterScreenState();
}

class _AttendanceMonitorRosterScreenState
    extends State<AttendanceMonitorRosterScreen> {
  DateTime _selectedDate = DateTime.now();
  final Map<int, String> _localStatus = {};
  final Map<int, Map<String, String>> _localSubstitutes = {};
  bool _isSubmittingAll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRoster());
  }

  String get _dateStr => DateFormat('dd-MM-yyyy').format(_selectedDate);

  Future<void> _loadRoster() async {
    _localStatus.clear();
    _localSubstitutes.clear();
    final controller = context.read<AttendanceMonitorController>();
    await controller.fetchRoster(
      chapterId: widget.chapter.chapterId,
      date: _dateStr,
    );
    if (!mounted) return;
    final roster = controller.roster.data?.roster ?? [];
    for (final member in roster) {
      if (member.memberId != null) {
        // Default to 'present' if not yet marked
        _localStatus[member.memberId!] =
            member.attendingStatus != null && member.attendingStatus!.isNotEmpty
                ? member.attendingStatus!
                : 'present';
        if (member.substituteDetails != null) {
          _localSubstitutes[member.memberId!] = {
            'name': member.substituteDetails!.name,
            if (member.substituteDetails!.phoneNumber != null)
              'phoneNumber': member.substituteDetails!.phoneNumber!,
          };
        }
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              surface: Colors.white,
              onSurface: AppColors.darkText,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      await _loadRoster();
    }
  }

  void _onStatusChanged(
    int memberId,
    String status, {
    Map<String, String>? substitute,
  }) {
    setState(() {
      _localStatus[memberId] = status;
      if (status == 'substitute' && substitute != null) {
        _localSubstitutes[memberId] = substitute;
      } else if (status != 'substitute') {
        _localSubstitutes.remove(memberId);
      }
    });
  }

  Future<void> _submitAllAttendance(List<AttendanceMonitorRosterMember> roster) async {
    if (_isSubmittingAll) return;

    final records = <Map<String, dynamic>>[];
    for (final member in roster) {
      final id = member.memberId;
      if (id != null && member.canMarkAttendance) {
        final status = _localStatus[id] ?? 'present';
        final record = <String, dynamic>{
          'memberId': id,
          'attendingStatus': status,
        };
        if (status == 'substitute' && _localSubstitutes.containsKey(id)) {
          record['substitute'] = _localSubstitutes[id];
        }
        records.add(record);
      }
    }

    if (records.isEmpty) {
      CustomToast.show(context, title: 'No members to mark attendance for.');
      return;
    }

    setState(() => _isSubmittingAll = true);

    final response = await context
        .read<AttendanceMonitorController>()
        .markAttendanceRecords(
          chapterId: widget.chapter.chapterId,
          date: _dateStr,
          records: records,
        );

    if (!mounted) return;
    setState(() => _isSubmittingAll = false);

    if (response.status == Status.COMPLETED) {
      CustomToast.show(
        context,
        title: 'Attendance submitted successfully for all members!',
      );
      await _loadRoster();
    } else {
      CustomToast.show(
        context,
        title: response.message ?? 'Failed to submit attendance.',
      );
    }
  }

  Future<void> _showSubstituteDialog(int memberId) async {
    final existingSub = _localSubstitutes[memberId];
    final nameController = TextEditingController(text: existingSub?['name'] ?? '');
    final phoneController =
        TextEditingController(text: existingSub?['phoneNumber'] ?? '');
    final formKey = GlobalKey<FormState>();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Add substitute',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Enter substitute person details',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: nameController,
                    hintText: 'Name',
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  CustomTextField(
                    controller: phoneController,
                    hintText: 'Phone number (optional)',
                    inputType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) {
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () {
                          if (formKey.currentState?.validate() ?? false) {
                            Navigator.pop(dialogContext, true);
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (submitted == true) {
      _onStatusChanged(
        memberId,
        'substitute',
        substitute: {
          'name': nameController.text.trim(),
          if (phoneController.text.trim().isNotEmpty)
            'phoneNumber': phoneController.text.trim(),
        },
      );
    }

    nameController.dispose();
    phoneController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
        ),
        colorScheme: Theme.of(context).colorScheme.copyWith(
          surface: Colors.white,
          surfaceContainer: Colors.white,
          surfaceContainerHigh: Colors.white,
          surfaceContainerHighest: Colors.white,
          surfaceContainerLow: Colors.white,
          surfaceContainerLowest: Colors.white,
        ),
      ),
      child: Consumer<AttendanceMonitorController>(
        builder: (context, controller, _) {
          final response = controller.roster;
          final roster = response.data?.roster ?? [];

          // Live counts reflecting user selections
          final int presentCount = roster
              .where((m) => (_localStatus[m.memberId] ?? 'present') == 'present')
              .length;
          final int absentCount = roster
              .where((m) => _localStatus[m.memberId] == 'absent')
              .length;
          final int medicalCount = roster
              .where((m) => _localStatus[m.memberId] == 'medical')
              .length;
          final int subCount = roster
              .where((m) => _localStatus[m.memberId] == 'substitute')
              .length;

          final computedSummary = AttendanceRosterSummary(
            total: roster.length,
            present: presentCount,
            absent: absentCount,
            medical: medicalCount,
            substitute: subCount,
            notMarked: 0,
          );

          return Scaffold(
            backgroundColor: Colors.white,
            appBar: ActionBar(title: widget.chapter.chapterName),
            bottomNavigationBar: roster.isNotEmpty &&
                    response.status == Status.COMPLETED
                ? SafeArea(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, -4),
                          ),
                        ],
                        border: const Border(
                          top: BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '$presentCount Present · $absentCount Absent',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkText,
                                  ),
                                ),
                                if (medicalCount > 0 || subCount > 0)
                                  Text(
                                    '${medicalCount > 0 ? "$medicalCount Medical  " : ""}${subCount > 0 ? "$subCount Sub" : ""}',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.darkGrey,
                                    ),
                                  )
                                else
                                  Text(
                                    '${roster.length} Total Members',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: AppColors.darkGrey,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton.icon(
                            onPressed: _isSubmittingAll
                                ? null
                                : () => _submitAllAttendance(roster),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: _isSubmittingAll
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.check_circle_outline_rounded,
                                    size: 18),
                            label: Text(
                              _isSubmittingAll
                                  ? 'Submitting...'
                                  : 'Submit Attendance',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : null,
            body: Builder(
              builder: (context) {
                if (response.status == Status.LOADING ||
                    response.status == Status.INITIAL) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (response.status == Status.ERROR) {
                  return Center(
                    child: Text(
                      response.message ?? 'Failed to load roster',
                      style: GoogleFonts.inter(color: AppColors.darkGrey),
                    ),
                  );
                }

                return Column(
                  children: [
                    _DateHeader(date: _dateStr, onTap: _pickDate),
                    _StatsRow(summary: computedSummary),
                    Expanded(
                      child: roster.isEmpty
                          ? Center(
                              child: Text(
                                'No members in this chapter',
                                style: GoogleFonts.inter(
                                    color: AppColors.darkGrey),
                              ),
                            )
                          : ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 8, 16, 16),
                              itemCount: roster.length,
                              itemBuilder: (context, index) {
                                final member = roster[index];
                                final memberId = member.memberId;
                                final status = memberId != null
                                    ? _localStatus[memberId] ?? 'present'
                                    : 'present';
                                final currentSub = memberId != null
                                    ? _localSubstitutes[memberId]
                                    : null;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _MemberCard(
                                    member: member,
                                    status: status,
                                    substituteOverride: currentSub,
                                    isSaving: false,
                                    onSelect: memberId != null &&
                                            member.canMarkAttendance
                                        ? (s) {
                                            if (s == 'substitute') {
                                              _showSubstituteDialog(memberId);
                                            } else {
                                              _onStatusChanged(memberId, s);
                                            }
                                          }
                                        : null,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  final String date;
  final VoidCallback onTap;

  const _DateHeader({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFECECEC)),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.event_outlined,
                  size: 20, color: AppColors.primary.withValues(alpha: 0.9)),
              const SizedBox(width: 10),
              Text(
                date,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                ),
              ),
              const Spacer(),
              Text(
                'Change',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final AttendanceRosterSummary summary;

  const _StatsRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFECECEC)),
      ),
      child: Column(
        children: [
          Text(
            '${summary.total} members · ${summary.notMarked} pending',
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.darkGrey,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _StatCell('Present', summary.present, const Color(0xFF16A34A)),
              _divider(),
              _StatCell('Absent', summary.absent, const Color(0xFFDC2626)),
              _divider(),
              _StatCell('Medical', summary.medical, const Color(0xFF2563EB)),
              _divider(),
              _StatCell('Sub', summary.substitute, const Color(0xFF9333EA)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 28,
        color: const Color(0xFFE2E8F0),
      );
}

class _StatCell extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatCell(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              color: AppColors.darkGrey,
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final AttendanceMonitorRosterMember member;
  final String? status;
  final Map<String, String>? substituteOverride;
  final bool isSaving;
  final void Function(String status)? onSelect;

  const _MemberCard({
    required this.member,
    required this.status,
    this.substituteOverride,
    required this.isSaving,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = member.personType == 'chapterAdmin';
    final statusStyle = _StatusStyle.forKey(status);
    final subtitle = [
      if (isAdmin) 'Chapter Admin' else if (member.designation.isNotEmpty) member.designation,
      if (member.phoneNumber.isNotEmpty) member.phoneNumber,
    ].join(' · ');

    final String? subName = substituteOverride != null
        ? substituteOverride!['name']
        : member.substituteDetails?.name;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: statusStyle != null
              ? statusStyle.color.withValues(alpha: 0.35)
              : const Color(0xFFE2E8F0),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary.withValues(alpha: 0.08),
                child: Text(
                  member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                  style: GoogleFonts.inter(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.darkGrey,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if (status == 'substitute' && subName != null && subName.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Sub: $subName',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF9333EA),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (isSaving)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (statusStyle != null)
                _StatusBadge(style: statusStyle)
              else
                _StatusBadge(
                  style: const _StatusStyle('Pending', Color(0xFF94A3B8)),
                ),
            ],
          ),
          if (onSelect != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                _OptionChip(
                  label: 'Present',
                  color: const Color(0xFF16A34A),
                  selected: status == 'present',
                  onTap: isSaving ? null : () => onSelect!('present'),
                ),
                const SizedBox(width: 6),
                _OptionChip(
                  label: 'Absent',
                  color: const Color(0xFFDC2626),
                  selected: status == 'absent',
                  onTap: isSaving ? null : () => onSelect!('absent'),
                ),
                const SizedBox(width: 6),
                _OptionChip(
                  label: 'Medical',
                  color: const Color(0xFF2563EB),
                  selected: status == 'medical',
                  onTap: isSaving ? null : () => onSelect!('medical'),
                ),
                const SizedBox(width: 6),
                _OptionChip(
                  label: 'Sub',
                  color: const Color(0xFF9333EA),
                  selected: status == 'substitute',
                  onTap: isSaving ? null : () => onSelect!('substitute'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final _StatusStyle style;

  const _StatusBadge({required this.style});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: style.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        style.label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: style.color,
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  const _OptionChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: selected ? color : color.withValues(alpha: 0.45),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
