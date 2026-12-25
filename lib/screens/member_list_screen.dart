import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/status_badge.dart';
import 'member_edit_screen.dart';

class MemberListScreen extends StatefulWidget {
  const MemberListScreen({super.key});

  @override
  State<MemberListScreen> createState() => _MemberListScreenState();
}

class _MemberListScreenState extends State<MemberListScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final filtered = auth.members.where((m) {
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return m.fullName.toLowerCase().contains(q) ||
          m.className.toLowerCase().contains(q) ||
          m.position.toLowerCase().contains(q) ||
          m.username.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Quản lý thành viên (${auth.members.length})')),
      body: Column(
        children: [
          if (auth.isAdmin)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MemberEditScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Thêm thành viên mới'),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Tìm theo tên, lớp, chức vụ, tài khoản...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _search = v.trim()),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      AppColors.primary.withValues(alpha: 0.08),
                    ),
                    columns: [
                      const DataColumn(label: Text('STT')),
                      const DataColumn(label: Text('Họ và tên')),
                      const DataColumn(label: Text('Lớp')),
                      const DataColumn(label: Text('Chức vụ')),
                      const DataColumn(label: Text('Ngày sinh')),
                      const DataColumn(label: Text('Tài khoản')),
                      if (auth.isAdmin) const DataColumn(label: Text('Xóa')),
                    ],
                    rows: List.generate(filtered.length, (i) {
                      final m = filtered[i];
                      return DataRow(
                        cells: [
                          DataCell(Text('${i + 1}')),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (auth.isAdmin)
                                  IconButton(
                                    tooltip: 'Xem / sửa hồ sơ ${m.fullName}',
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(
                                      Icons.account_circle_outlined,
                                      color: AppColors.primary,
                                      size: 22,
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              MemberEditScreen(member: m),
                                        ),
                                      );
                                    },
                                  ),
                                if (auth.isAdmin) const SizedBox(width: 6),
                                Text(
                                  m.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          DataCell(Text(m.className)),
                          DataCell(
                            StatusBadge(
                              label: m.position,
                              color: m.isAdmin
                                  ? AppColors.primary
                                  : AppColors.secondary,
                            ),
                          ),
                          DataCell(Text(m.dateOfBirth)),
                          DataCell(Text(m.username)),
                          if (auth.isAdmin)
                            DataCell(
                              IconButton(
                                tooltip: auth.currentUser?.id == m.id
                                    ? 'Không thể tự xóa tài khoản đang đăng nhập'
                                    : 'Xóa thành viên ${m.fullName}',
                                icon: Icon(
                                  Icons.close,
                                  color: auth.currentUser?.id == m.id
                                      ? Colors.grey
                                      : AppColors.danger,
                                ),
                                onPressed: auth.currentUser?.id == m.id
                                    ? null
                                    : () async {
                                        final ok = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text(
                                              'Xác nhận xóa thành viên',
                                            ),
                                            content: Text(
                                              'Bạn có chắc chắn muốn xóa thành viên "${m.fullName}" (${m.className}) khỏi danh sách CLB?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(ctx, false),
                                                child: const Text('Hủy'),
                                              ),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      AppColors.danger,
                                                ),
                                                onPressed: () =>
                                                    Navigator.pop(ctx, true),
                                                child: const Text('Xóa'),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (ok == true && context.mounted) {
                                          await auth.deleteMember(m.id);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Đã xóa thành viên ${m.fullName}.',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      },
                              ),
                            ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
