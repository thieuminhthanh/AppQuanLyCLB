import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/models.dart';
import '../providers/club_provider.dart';
import '../widgets/status_badge.dart';

class EventParticipantsScreen extends StatelessWidget {
  const EventParticipantsScreen({super.key, required this.event});

  final ClubEvent event;

  @override
  Widget build(BuildContext context) {
    final club = context.watch<ClubProvider>();
    final presentRegs = club
        .registrationsForEvent(event.id)
        .where((r) => r.attended)
        .toList();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Thành viên đã có mặt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppColors.primary.withValues(alpha: 0.06),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${event.date} • ${event.location}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  StatusBadge(
                    label: 'Tổng đã có mặt: ${presentRegs.length} thành viên',
                    color: AppColors.success,
                    icon: Icons.verified_outlined,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (presentRegs.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.group_off_outlined,
                        size: 52, color: Colors.grey),
                    SizedBox(height: 10),
                    Text(
                      'Chưa có thành viên nào được điểm danh có mặt cho hoạt động này.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          else
            ...presentRegs.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 18,
                              backgroundColor: Color(0xFFE8F5E9),
                              child: Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.memberName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    r.memberClass,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const StatusBadge(
                              label: 'Có mặt',
                              color: AppColors.success,
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        _detailRow(Icons.badge_outlined, 'MSSV', r.studentCode),
                        const SizedBox(height: 6),
                        _detailRow(Icons.email_outlined, 'Email', r.email),
                        const SizedBox(height: 6),
                        _detailRow(Icons.phone_outlined, 'SĐT', r.phone),
                        const SizedBox(height: 6),
                        _detailRow(
                          Icons.calendar_today_outlined,
                          'Ngày đăng ký',
                          r.createdAt,
                        ),
                        if (r.note.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          _detailRow(Icons.note_outlined, 'Ghi chú', r.note),
                        ],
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

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '—' : value,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }
}
