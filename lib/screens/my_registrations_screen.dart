import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/club_provider.dart';
import '../widgets/status_badge.dart';

class MyRegistrationsScreen extends StatelessWidget {
  const MyRegistrationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final club = context.watch<ClubProvider>();
    final items =
        user == null ? [] : club.registrationsForUser(user.username);

    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sự kiện của tôi')),
      body: items.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Bạn chưa đăng ký tham gia hoạt động nào.\nHãy chọn một sự kiện từ Trang chủ để đăng ký nhé!',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final reg = items[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                reg.eventTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            StatusBadge.fromRegistration(reg.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Ngày gửi đơn: ${reg.createdAt}'),
                        Text('MSSV: ${reg.studentCode} • SĐT: ${reg.phone}'),
                        if (reg.note.isNotEmpty) Text('Ghi chú: ${reg.note}'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            if (reg.attended)
                              const StatusBadge(
                                label: 'Đã điểm danh',
                                color: AppColors.success,
                                icon: Icons.verified,
                              ),
                            const Spacer(),
                            if (reg.status == RegistrationStatus.approved)
                              const Text(
                                'Đã duyệt – không thể hủy',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontStyle: FontStyle.italic,
                                ),
                              )
                            else
                              TextButton.icon(
                                onPressed: () async {
                                  await club.cancelRegistration(reg.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Đã hủy đơn đăng ký.'),
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: AppColors.danger,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Hủy đăng ký',
                                  style: TextStyle(color: AppColors.danger),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
