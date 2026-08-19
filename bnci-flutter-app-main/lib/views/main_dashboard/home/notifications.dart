import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/home_controller.dart';
import 'package:bnci/model/notification_model.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_image.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';
import 'package:bnci/views/widgets/custom_tabbar.dart';

class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  late HomeController homeController;

  @override
  void initState() {
    super.initState();
    homeController = context.read<HomeController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.getNotifications();
    });
  }

  Future<void> _confirmDelete(NotificationData notification) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete notification'),
        content: const Text('Remove this notification from your list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || notification.id == null) return;

    final deleted = await homeController.deleteNotification(notification.id!);
    if (!mounted) return;

    if (deleted) {
      CustomToast.show(context, title: 'Notification deleted');
    } else {
      CustomToast.show(context, title: 'Failed to delete notification', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(
          title: 'Notifications',
          action: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () async {
                final ok = await homeController.updateNotificationRead(
                  readStatus: 'unread',
                );
                if (!mounted) return;
                CustomToast.show(
                  context,
                  title: ok
                      ? 'All notifications marked unread'
                      : 'Failed to update notifications',
                  isError: !ok,
                );
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Mark all as unread',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ),
        body: Builder(builder: (context) {
          switch (homeController.notificationData.status) {
            case Status.INITIAL:
              return CustomLoadingIndicator();
            case Status.LOADING:
              return CustomLoadingIndicator();
            case Status.COMPLETED:
              final notificationData =
                  homeController.notificationData.data ?? [];
              if (notificationData.isEmpty) {
                return NoDataText(title: 'No notifications yet');
              }
              return RefreshIndicator(
                onRefresh: homeController.getNotifications,
                child: ListView.separated(
                  itemCount: notificationData.length,
                  padding: const EdgeInsets.all(14),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final notification = notificationData[index];
                    final isUnread =
                        notification.readStatus?.toLowerCase() != 'read';

                    return Dismissible(
                      key: ValueKey(notification.id ?? index),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async {
                        await _confirmDelete(notification);
                        return false;
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.delete_outline,
                          color: Colors.red.shade400,
                        ),
                      ),
                      child: InkWell(
                        onTap: () async {
                          if (notification.id == null || !isUnread) return;
                          await homeController.updateNotificationRead(
                            notificationId: notification.id,
                            readStatus: 'read',
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isUnread
                              ? AppColors.primary.withValues(alpha: 0.04)
                              : const Color(0xFFFAFAFA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isUnread
                                ? AppColors.primary.withValues(alpha: 0.15)
                                : const Color(0xFFECECEC),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 40,
                              width: 40,
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.12),
                                ),
                              ),
                              child: CustomNetworkImage(
                                imageUrl: notification.msgImage ?? '',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if ((notification.msgTitle ?? '').isNotEmpty)
                                    Row(
                                      children: [
                                        if (isUnread) ...[
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: const BoxDecoration(
                                              color: AppColors.primary,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Expanded(
                                          child: Text(
                                            notification.msgTitle!,
                                            style: GoogleFonts.inter(
                                              fontSize: 12,
                                              fontWeight: isUnread
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: AppColors.darkText,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  if ((notification.msgTitle ?? '').isNotEmpty)
                                    const SizedBox(height: 3),
                                  Text(
                                    notification.msgDesc?.capitalize() ?? '',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.darkGrey,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    notification.createdAt ?? '',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.darkGrey.withValues(alpha: 0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _confirmDelete(notification),
                              icon: Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AppColors.darkGrey.withValues(alpha: 0.6),
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 28,
                                minHeight: 28,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ),
                    );
                  },
                ),
              );
            case Status.ERROR:
              return CustomErrorTextWidget(
                title: '${homeController.notificationData.message}',
              );
          }
        }),
      ),
    );
  }
}
