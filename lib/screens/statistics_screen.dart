import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/club_provider.dart';
import '../widgets/smart_image.dart';
import '../widgets/status_badge.dart';

enum _EventFilter { registered, present, pending, absent }

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final Map<String, _EventFilter> _activeFilters = {};

  _EventFilter _filterFor(String eventId) =>
      _activeFilters[eventId] ?? _EventFilter.registered;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final club = context.watch<ClubProvider>();
    final theme = Theme.of(context);
    final events = club.events;

    return Scaffold(
      appBar: AppBar(title: const Text('Thống kê tổng quan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _summaryChip(
                'Thành viên',
                '${auth.members.length}',
                AppColors.primary,
              ),
              const SizedBox(width: 8),
              _summaryChip(
                'Hoạt động',
                '${events.length}',
                AppColors.secondary,
              ),
              const SizedBox(width: 8),
              _summaryChip(
                'Chờ duyệt',
                '${club.pendingRegistrationsCount}',
                AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Thống kê chi tiết theo từng hoạt động',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Chạm vào các thẻ Đăng ký / Có mặt / Chờ / Vắng mặt trong mỗi hoạt động để lọc danh sách.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 10),
          ...events.map((event) {
            final regs = club.registrationsForEvent(event.id);
            final presentRegs = regs.where((r) => r.attended).toList();
            final pendingRegs = regs
                .where((r) => r.status == RegistrationStatus.pending)
                .toList();

            // Đối chiếu danh sách thành viên CLB với danh sách Có mặt
            final presentUsernames =
                presentRegs.map((r) => r.memberUsername).toSet();
            final absentMembers = auth.members
                .where((m) => !presentUsernames.contains(m.username))
                .toList();

            final currentFilter = _filterFor(event.id);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  initiallyExpanded: regs.isNotEmpty,
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SmartEventImage(
                      path: event.imageAsset,
                      width: 48,
                      height: 48,
                      compact: true,
                    ),
                  ),
                  title: Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${event.date} • ${event.location}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  children: [
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thành phần tham gia: ${event.participants}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Danh mục: ${event.category}',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _filterChip(
                                label: 'Đăng ký: ${regs.length}',
                                color: AppColors.primary,
                                selected:
                                    currentFilter == _EventFilter.registered,
                                onTap: () => setState(() {
                                  _activeFilters[event.id] =
                                      _EventFilter.registered;
                                }),
                              ),
                              _filterChip(
                                label: 'Có mặt: ${presentRegs.length}',
                                color: AppColors.success,
                                selected: currentFilter == _EventFilter.present,
                                onTap: () => setState(() {
                                  _activeFilters[event.id] =
                                      _EventFilter.present;
                                }),
                              ),
                              _filterChip(
                                label: 'Chờ: ${pendingRegs.length}',
                                color: AppColors.warning,
                                selected: currentFilter == _EventFilter.pending,
                                onTap: () => setState(() {
                                  _activeFilters[event.id] =
                                      _EventFilter.pending;
                                }),
                              ),
                              _filterChip(
                                label: 'Vắng mặt: ${absentMembers.length}',
                                color: AppColors.danger,
                                selected: currentFilter == _EventFilter.absent,
                                onTap: () => setState(() {
                                  _activeFilters[event.id] =
                                      _EventFilter.absent;
                                }),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (currentFilter == _EventFilter.absent)
                            _buildAbsentList(context, absentMembers)
                          else
                            _buildRegistrationList(
                              context,
                              auth.isAdmin,
                              club,
                              currentFilter == _EventFilter.present
                                  ? presentRegs
                                  : currentFilter == _EventFilter.pending
                                      ? pendingRegs
                                      : regs,
                              currentFilter,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : color.withValues(alpha: 0.4),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildRegistrationList(
    BuildContext context,
    bool isAdmin,
    ClubProvider club,
    List<EventRegistration> list,
    _EventFilter filter,
  ) {
    final theme = Theme.of(context);
    if (list.isEmpty) {
      final msg = switch (filter) {
        _EventFilter.present => 'Chưa có thành viên nào được điểm danh có mặt.',
        _EventFilter.pending => 'Không có thành viên nào đang chờ duyệt.',
        _ => 'Chưa có thành viên nào đăng ký hoạt động này.',
      };
      return Text(
        msg,
        style: const TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
      );
    }

    return Column(
      children: list.map((r) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                r.attended
                    ? Icons.check_circle
                    : r.status == RegistrationStatus.rejected
                        ? Icons.cancel
                        : Icons.schedule,
                size: 20,
                color: r.attended
                    ? AppColors.success
                    : r.status == RegistrationStatus.rejected
                        ? AppColors.danger
                        : AppColors.warning,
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
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${r.memberClass} • MSSV: ${r.studentCode}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: r.attended
                    ? 'Đã điểm danh'
                    : r.status == RegistrationStatus.rejected
                        ? 'Vắng mặt'
                        : 'Chưa điểm danh',
                color: r.attended
                    ? AppColors.success
                    : r.status == RegistrationStatus.rejected
                        ? AppColors.danger
                        : AppColors.warning,
              ),
              if (isAdmin && r.attended)
                IconButton(
                  tooltip:
                      'Xóa khỏi danh sách điểm danh (giữ nguyên trong Đăng ký)',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: AppColors.danger,
                  ),
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Xóa khỏi điểm danh?'),
                        content: Text(
                          'Chuyển "${r.memberName}" sang Vắng mặt (vẫn giữ nguyên trong danh sách Đăng ký ban đầu)?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Hủy'),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.danger,
                            ),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Xác nhận'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true && context.mounted) {
                      await club.approveAndAttend(r.id, false);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Đã xóa ${r.memberName} khỏi Có mặt (vẫn giữ trong Đăng ký).',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAbsentList(
    BuildContext context,
    List<ClubMember> absentMembers,
  ) {
    final theme = Theme.of(context);
    if (absentMembers.isEmpty) {
      return const Text(
        'Tất cả thành viên CLB đều có mặt!',
        style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w600),
      );
    }

    return Column(
      children: absentMembers.map((m) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.person_off_outlined,
                size: 20,
                color: AppColors.danger,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${m.className} • ${m.position}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const StatusBadge(
                label: 'Vắng mặt',
                color: AppColors.danger,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _summaryChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
