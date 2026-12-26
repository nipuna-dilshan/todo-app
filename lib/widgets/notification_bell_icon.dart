import 'package:material_ui/material_ui.dart';
import 'package:task_app/theme/app_theme.dart';

class NotificationBellIcon extends StatelessWidget {
  const NotificationBellIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Notifications',
      child: Container(
        key: const ValueKey('notification-bell-icon'),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.ink, width: 2),
          boxShadow: const [
            BoxShadow(color: AppColors.ink, offset: Offset(0, 2)),
          ],
        ),
        child: const Icon(
          Icons.notifications,
          color: AppColors.ink,
          size: 25,
        ),
      ),
    );
  }
}
