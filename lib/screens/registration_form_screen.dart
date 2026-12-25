import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../providers/club_provider.dart';

class RegistrationFormScreen extends StatefulWidget {
  const RegistrationFormScreen({super.key, required this.event});

  final ClubEvent event;

  @override
  State<RegistrationFormScreen> createState() => _RegistrationFormScreenState();
}

class _RegistrationFormScreenState extends State<RegistrationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _studentCodeController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  final _noteController = TextEditingController();
  bool _agreeCommitment = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _studentCodeController =
        TextEditingController(text: user?.studentCode ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _studentCodeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreeCommitment) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng tick xác nhận cam kết tham gia hoạt động.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final club = context.read<ClubProvider>();
    final isAdmin = user.isAdmin;
    final reg = EventRegistration(
      id: 'r_${DateTime.now().millisecondsSinceEpoch}',
      eventId: widget.event.id,
      eventTitle: widget.event.title,
      memberUsername: user.username,
      memberName: user.fullName,
      memberClass: user.className,
      studentCode: _studentCodeController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      note: _noteController.text.trim(),
      status: isAdmin
          ? RegistrationStatus.approved
          : RegistrationStatus.pending,
      attended: isAdmin,
      createdAt: DateFormat('dd/MM/yyyy').format(DateTime.now()),
    );

    await club.submitRegistration(reg);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAdmin
                ? 'Đã thêm thẳng vào danh sách tham gia sự kiện!'
                : 'Gửi đơn đăng ký thành công!',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Đăng ký tham gia')),
      body: Form(
        key: _formKey,
        child: ListView(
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
                      widget.event.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${widget.event.date} • ${widget.event.location}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Người đăng ký: ${user?.fullName ?? ''} (${user?.className ?? ''})',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _studentCodeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Mã sinh viên (MSSV) *',
                hintText: 'Ví dụ: 2321050012',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (!RegExp(r'^\d{8,12}$').hasMatch(t)) {
                  return 'MSSV gồm từ 8 đến 12 chữ số';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email liên hệ *',
                hintText: 'name@humg.edu.vn',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (!RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\.\-]+$').hasMatch(t)) {
                  return 'Email không đúng định dạng';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại *',
                hintText: '09xxxxxxxx',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (!RegExp(r'^0\d{9,10}$').hasMatch(t)) {
                  return 'SĐT phải bắt đầu bằng 0 và gồm 10-11 số';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Ghi chú / Vị trí muốn hỗ trợ (tùy chọn)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _agreeCommitment,
              onChanged: (v) => setState(() => _agreeCommitment = v ?? false),
              title: const Text(
                'Tôi cam kết tham gia đúng giờ và tuân thủ nội quy CLB IT HUMG.',
                style: TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.send_outlined),
              label: const Text('Gửi đơn đăng ký'),
            ),
          ],
        ),
      ),
    );
  }
}
