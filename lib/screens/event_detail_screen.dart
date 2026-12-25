import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/club_provider.dart';
import '../widgets/smart_image.dart';
import '../widgets/status_badge.dart';
import 'event_form_screen.dart';
import 'event_participants_screen.dart';
import 'registration_form_screen.dart';

class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({super.key, required this.event});

  final ClubEvent event;

  @override
  Widget build(BuildContext context) {
    final club = context.watch<ClubProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    // Get latest version from provider in case admin edited it
    final current = club.events.firstWhere(
      (e) => e.id == event.id,
      orElse: () => event,
    );
    final isFav = club.isFavorite(current.id);
    final username = auth.currentUser?.username ?? '';
    final alreadyRegistered = club.hasRegistered(current.id, username);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết hoạt động'),
        actions: [
          IconButton(
            tooltip: isFav ? 'Bỏ yêu thích' : 'Yêu thích',
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.redAccent : Colors.white,
            ),
            onPressed: () {
              club.toggleFavorite(current.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isFav
                        ? 'Đã xóa khỏi danh sách yêu thích'
                        : 'Đã thêm vào danh sách yêu thích',
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
          if (auth.isAdmin) ...[
            IconButton(
              tooltip: 'Chỉnh sửa sự kiện',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventFormScreen(existingEvent: current),
                  ),
                );
              },
            ),
            IconButton(
              tooltip: 'Xóa sự kiện',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, current),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: SmartEventImage(
              path: current.imageAsset,
              iconSize: 46,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    StatusBadge(
                      label: current.category,
                      color: AppColors.primary,
                    ),
                    StatusBadge(
                      label: current.isUpcoming
                          ? 'Sắp / Đang mở đăng ký'
                          : 'Đã diễn ra',
                      color: current.isUpcoming
                          ? AppColors.success
                          : const Color(0xFF64748B),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  current.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        _infoRow(
                          Icons.calendar_today_outlined,
                          'Thời gian',
                          current.date,
                        ),
                        const Divider(height: 20),
                        _infoRow(
                          Icons.location_on_outlined,
                          'Địa điểm',
                          current.location,
                        ),
                        const Divider(height: 20),
                        _infoRow(
                          Icons.people_outline,
                          'Thành phần tham gia',
                          current.participants,
                        ),
                      ],
                    ),
                  ),
                ),
                if (auth.isAdmin) ...[
                  const SizedBox(height: 12),
                  Card(
                    color: AppColors.success.withValues(alpha: 0.08),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.success,
                        child: Icon(Icons.groups, color: Colors.white),
                      ),
                      title: const Text(
                        'Danh sách thành viên tham gia',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Đã có mặt: ${club.registrationsForEvent(current.id).where((r) => r.attended).length} thành viên (xem thông tin đầy đủ)',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EventParticipantsScreen(event: current),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Mô tả chi tiết',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  current.description,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                if (current.galleryAssets.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Hình ảnh vinh danh (${current.galleryAssets.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 150,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: current.galleryAssets.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, idx) => ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 3 / 4,
                          child: Image.asset(
                            current.galleryAssets[idx],
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                if (current.facebookUrl != null &&
                    current.facebookUrl!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.facebook, color: AppColors.info),
                      title: const Text(
                        'Bài viết trên Fanpage CLB IT HUMG',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        current.facebookUrl!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: IconButton(
                        tooltip: 'Sao chép liên kết',
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: current.facebookUrl!),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Đã sao chép đường dẫn Facebook!'),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: ElevatedButton.icon(
            onPressed: (!current.isUpcoming || alreadyRegistered)
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RegistrationFormScreen(event: current),
                      ),
                    );
                  },
            icon: Icon(
              !current.isUpcoming
                  ? Icons.event_busy_outlined
                  : alreadyRegistered
                      ? Icons.check_circle_outline
                      : Icons.app_registration,
            ),
            label: Text(
              !current.isUpcoming
                  ? 'Sự kiện đã diễn ra – Đã đóng đăng ký'
                  : alreadyRegistered
                      ? 'Bạn đã đăng ký hoạt động này'
                      : 'Đăng ký tham gia ngay',
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Text(
          '$label:',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, ClubEvent target) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa sự kiện'),
        content: Text('Bạn có chắc muốn xóa "${target.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<ClubProvider>().deleteEvent(target.id);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã xóa sự kiện thành công.')),
        );
      }
    }
  }
}
