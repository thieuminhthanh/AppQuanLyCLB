import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/models.dart';
import '../providers/club_provider.dart';

class RegistrationApprovalScreen extends StatelessWidget {
  const RegistrationApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final club = context.watch<ClubProvider>();
    // Chỉ hiển thị các đơn đang chờ xử lý — khi đã chấp nhận/từ chối sẽ tự động mất khỏi danh sách
    final pendingRegs = club.registrations
        .where((r) => r.status == RegistrationStatus.pending)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Duyệt & Điểm danh')),
      body: pendingRegs.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.task_alt_outlined,
                      size: 64,
                      color: AppColors.success,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Không còn đơn chờ duyệt / điểm danh!',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Các thành viên đã được xử lý sẽ được lưu và hiển thị trong mục "Thống kê tổng quan".',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Đang chờ xử lý: ${pendingRegs.length} thành viên',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chọn "Có mặt" để duyệt & điểm danh tham gia, hoặc "Từ chối / Vắng" để loại khỏi danh sách chờ.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Card(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        AppColors.primary.withValues(alpha: 0.08),
                      ),
                      columns: const [
                        DataColumn(label: Text('Thành viên')),
                        DataColumn(label: Text('Lớp')),
                        DataColumn(label: Text('Hoạt động')),
                        DataColumn(label: Text('MSSV / SĐT')),
                        DataColumn(label: Text('Xác nhận')),
                      ],
                      rows: pendingRegs.map((r) {
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                r.memberName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(Text(r.memberClass)),
                            DataCell(
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 180),
                                child: Text(
                                  r.eventTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            DataCell(Text('${r.studentCode}\n${r.phone}')),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.success,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.check_circle_outline,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Có mặt',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    onPressed: () {
                                      club.approveAndAttend(r.id, true);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Đã duyệt & điểm danh có mặt: ${r.memberName}',
                                          ),
                                          backgroundColor: AppColors.success,
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.danger,
                                      side: const BorderSide(
                                        color: AppColors.danger,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                    ),
                                    icon: const Icon(Icons.close, size: 16),
                                    label: const Text(
                                      'Vắng',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    onPressed: () {
                                      club.approveAndAttend(r.id, false);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Đã đánh dấu vắng / từ chối: ${r.memberName}',
                                          ),
                                          backgroundColor: AppColors.danger,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
