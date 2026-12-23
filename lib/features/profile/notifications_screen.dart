import 'package:flutter/material.dart' hide Text;

import '../../core/widgets/tr_text.dart';

import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/widgets.dart';
import '../../services/auth_store.dart';
import '../../services/order_store.dart';
import '../../core/utils/l10n.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthStore>().current!;
    final store = context.watch<OrderStore>();
    final list = store.notificationsFor(user.id);
    final accent = AppColors.foreground(
      AppColors.primary,
      Theme.of(context).brightness,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (list.any((n) => !n.read))
            TextButton(
              onPressed: () => store.markAllRead(user.id),
              child: const Text('Mark all read'),
            ),
          if (list.isNotEmpty)
            IconButton(
              tooltip: trs('Clear all'),
              onPressed: () => store.clearNotifications(user.id),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: ResponsiveBody(
        maxWidth: 840,
        child: list.isEmpty
            ? const EmptyState(
                icon: Icons.notifications_off_outlined,
                title: 'All caught up',
                message: 'Order updates and offers will show up here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final n = list[i];
                  return AppCard(
                    onTap: () => store.markRead(n.id),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.orangeSoft.withValues(
                              alpha: isDarkCtx(context) ? 0.15 : 1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(n.icon, color: accent, size: 21),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      n.title,
                                      style: TextStyle(
                                        fontWeight: n.read
                                            ? FontWeight.w600
                                            : FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  if (!n.read)
                                    Container(
                                      width: 9,
                                      height: 9,
                                      decoration: BoxDecoration(
                                        color: accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                n.body,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                timeAgo(n.time),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
