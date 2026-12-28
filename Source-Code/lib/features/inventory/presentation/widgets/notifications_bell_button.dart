import 'package:material_ui/material_ui.dart';

import '../controllers/inventory_controller.dart';
import '../pages/notifications_page.dart';

/// AppBar bell button opening the Notification Center with an unread badge.
class NotificationsBellButton extends StatelessWidget {
  const NotificationsBellButton({
    super.key,
    required this.controller,
    this.onPressed,
  });

  final InventoryController controller;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final unread = controller.unreadNotificationCount;
        return IconButton(
          tooltip: 'Open notifications',
          onPressed: onPressed ??
              () => NotificationsPage.open(context, controller),
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text('$unread'),
            child: const Icon(Icons.notifications_active_outlined),
          ),
        );
      },
    );
  }
}
