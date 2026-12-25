import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/seed_data.dart';
import '../providers/auth_provider.dart';
import '../providers/club_provider.dart';
import '../widgets/event_card.dart';
import '../widgets/status_badge.dart';
import 'event_detail_screen.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final club = context.watch<ClubProvider>();
    final user = auth.currentUser;

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào, ${user?.fullName ?? 'Thành viên'}!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  SeedData.clubFullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _miniStat(
                      label: 'Thành viên',
                      value: '${auth.members.length}',
                      icon: Icons.groups_outlined,
                    ),
                    const SizedBox(width: 10),
                    _miniStat(
                      label: 'Hoạt động',
                      value: '${club.events.length}',
                      icon: Icons.event_outlined,
                    ),
                    const SizedBox(width: 10),
                    _miniStat(
                      label: 'Chờ duyệt',
                      value: '${club.pendingRegistrationsCount}',
                      icon: Icons.pending_actions_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Material(
            color: Theme.of(context).cardColor,
            child: const TabBar(
              labelColor: AppColors.primary,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(
                  icon: Icon(Icons.event_note_outlined, size: 20),
                  text: 'Hoạt động CLB',
                ),
                Tab(
                  icon: Icon(Icons.campaign_outlined, size: 20),
                  text: 'Thông báo',
                ),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                _EventsFeed(),
                _AnnouncementsFeed(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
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
}

class _EventsFeed extends StatelessWidget {
  const _EventsFeed();

  @override
  Widget build(BuildContext context) {
    final club = context.watch<ClubProvider>();
    final events = club.events;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
      itemCount: events.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final event = events[index];
        return EventCard(
          event: event,
          isFavorite: club.isFavorite(event.id),
          onToggleFavorite: () => club.toggleFavorite(event.id),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EventDetailScreen(event: event),
              ),
            );
          },
          trailingAction: const Text(
            'Xem chi tiết →',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        );
      },
    );
  }
}

class _AnnouncementsFeed extends StatelessWidget {
  const _AnnouncementsFeed();

  @override
  Widget build(BuildContext context) {
    final club = context.watch<ClubProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final theme = Theme.of(context);

    if (club.isLoadingAnnouncements) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Đang tải thông báo từ REST API...'),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => club.fetchAnnouncements(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
        children: [
          if (isAdmin)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _showCreateAnnouncementDialog(context, club),
                icon: const Icon(Icons.notification_add_outlined),
                label: const Text('Đăng thông báo mới đến toàn CLB'),
              ),
            ),
          if (club.apiError != null)
            Card(
              color: AppColors.danger.withValues(alpha: 0.08),
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(Icons.wifi_off, color: AppColors.danger),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        club.apiError!,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    TextButton(
                      onPressed: () => club.fetchAnnouncements(),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
            ),
          ...club.announcements.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusBadge(
                            label: item.isFromApi
                                ? 'REST API • Tham khảo'
                                : 'CLB IT',
                            color: item.isFromApi
                                ? AppColors.secondary
                                : AppColors.primary,
                            icon: item.isFromApi
                                ? Icons.cloud_done_outlined
                                : Icons.notifications_active_outlined,
                          ),
                          const Spacer(),
                          Text(
                            item.date,
                            style: theme.textTheme.bodySmall,
                          ),
                          if (isAdmin) ...[
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'Xóa thông báo',
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 20,
                                color: AppColors.danger,
                              ),
                              onPressed: () async {
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Xác nhận xóa thông báo'),
                                    content: Text(
                                      'Bạn có chắc muốn xóa thông báo "${item.title}"?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Hủy'),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.danger,
                                        ),
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Xóa'),
                                      ),
                                    ],
                                  ),
                                );
                                if (ok == true && context.mounted) {
                                  await club.deleteAnnouncement(item);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Đã xóa thông báo.'),
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.body,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateAnnouncementDialog(
    BuildContext context,
    ClubProvider club,
  ) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng thông báo CLB'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tiêu đề *',
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Nhập tiêu đề thông báo' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: bodyCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Nội dung *',
                  alignLabelWithHint: true,
                ),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Nhập nội dung thông báo' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(ctx, true);
              }
            },
            child: const Text('Gửi ngay'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await club.addLocalAnnouncement(
        title: titleCtrl.text,
        body: bodyCtrl.text,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã đăng thông báo và đẩy lên điện thoại!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    }
  }
}
