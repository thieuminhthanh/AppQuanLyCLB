import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/seed_data.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';

class MemberEditScreen extends StatefulWidget {
  const MemberEditScreen({super.key, this.member});

  final ClubMember? member;

  @override
  State<MemberEditScreen> createState() => _MemberEditScreenState();
}

class _MemberEditScreenState extends State<MemberEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _classController;
  late final TextEditingController _dobController;
  late final TextEditingController _studentCodeController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  static const _positions = ['Chủ nhiệm', 'Phó chủ nhiệm', 'Thành viên'];
  late String _selectedPosition;

  bool get _isEditing => widget.member != null;

  @override
  void initState() {
    super.initState();
    final m = widget.member;
    _fullNameController = TextEditingController(text: m?.fullName ?? '');
    _classController = TextEditingController(text: m?.className ?? '');
    _dobController = TextEditingController(text: m?.dateOfBirth ?? '');
    _studentCodeController = TextEditingController(text: m?.studentCode ?? '');
    _emailController = TextEditingController(text: m?.email ?? '');
    _phoneController = TextEditingController(text: m?.phone ?? '');
    _selectedPosition =
        (m != null && _positions.contains(m.position)) ? m.position : 'Thành viên';
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _classController.dispose();
    _dobController.dispose();
    _studentCodeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String _toUsername(String fullName) {
    const viet =
        'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ'
        'ÀÁẠẢÃÂẦẤẬẨẪĂẰẮẶẲẴÈÉẸẺẼÊỀẾỆỂỄÌÍỊỈĨÒÓỌỎÕÔỒỐỘỔỖƠỜỚỢỞỠÙÚỤỦŨƯỪỨỰỬỮỲÝỴỶỸĐ';
    const latin =
        'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd'
        'AAAAAAAAAAAAAAAAAEEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOOOUUUUUUUUUUUYYYYYD';
    var out = fullName;
    for (var i = 0; i < viet.length; i++) {
      out = out.replaceAll(viet[i], latin[i]);
    }
    return out.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
  }

  ImageProvider _resolveAvatar(String? path) {
    if (path == null || path.isEmpty) {
      return const AssetImage(SeedData.logoAsset);
    }
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return NetworkImage(path);
    }
    return AssetImage(path);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthProvider>();
    final fullName = _fullNameController.text.trim();
    final className = _classController.text.trim();
    final dob = _dobController.text.trim();
    final role = (_selectedPosition == 'Chủ nhiệm' ||
            _selectedPosition == 'Phó chủ nhiệm')
        ? UserRole.admin
        : UserRole.member;

    if (_isEditing) {
      final updated = widget.member!.copyWith(
        fullName: fullName,
        className: className,
        position: _selectedPosition,
        dateOfBirth: dob,
        studentCode: _studentCodeController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
      );
      await auth.updateMember(updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã cập nhật hồ sơ của ${updated.fullName}!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } else {
      final username = _toUsername(fullName);
      final password = dob.replaceAll('/', '');
      final created = ClubMember(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName,
        className: className,
        position: _selectedPosition,
        dateOfBirth: dob,
        username: username,
        password: password,
        role: role,
        studentCode: _studentCodeController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
      );
      final error = await auth.addMember(created);
      if (!mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: AppColors.danger),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã thêm $fullName (TK: $username • MK: $password)',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.member;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Chỉnh sửa hồ sơ thành viên' : 'Thêm thành viên mới',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (m != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: _resolveAvatar(m.avatarAsset),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.fullName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Tài khoản: ${m.username}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ] else
              Card(
                color: AppColors.primary.withValues(alpha: 0.08),
                margin: const EdgeInsets.only(bottom: 16),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Tài khoản đăng nhập sẽ tự tạo từ họ tên viết liền không dấu, mật khẩu là ngày sinh (ddmmyyyy).',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            TextFormField(
              controller: _fullNameController,
              decoration: const InputDecoration(
                labelText: 'Họ và tên *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Vui lòng nhập họ và tên' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _classController,
              decoration: const InputDecoration(
                labelText: 'Lớp sinh hoạt *',
                prefixIcon: Icon(Icons.school_outlined),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Vui lòng nhập lớp' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedPosition,
              decoration: const InputDecoration(
                labelText: 'Chức vụ',
                prefixIcon: Icon(Icons.workspace_premium_outlined),
              ),
              items: _positions
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedPosition = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dobController,
              decoration: InputDecoration(
                labelText: _isEditing
                    ? 'Ngày sinh (dd/MM/yyyy)'
                    : 'Ngày sinh (dd/MM/yyyy) *',
                hintText: 'Ví dụ: 04/11/2003',
                prefixIcon: const Icon(Icons.cake_outlined),
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (!_isEditing && t.isEmpty) {
                  return 'Vui lòng nhập ngày sinh để tạo mật khẩu';
                }
                if (t.isNotEmpty &&
                    !RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(t)) {
                  return 'Định dạng dd/MM/yyyy (ví dụ: 04/11/2003)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _studentCodeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Mã sinh viên (MSSV)',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isNotEmpty && !RegExp(r'^\d{8,12}$').hasMatch(t)) {
                  return 'MSSV gồm 8-12 chữ số';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isNotEmpty &&
                    !RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\.\-]+$').hasMatch(t)) {
                  return 'Email không đúng định dạng';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isNotEmpty && !RegExp(r'^0\d{9,10}$').hasMatch(t)) {
                  return 'SĐT bắt đầu bằng 0 và gồm 10-11 số';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _save,
              icon: Icon(_isEditing ? Icons.save_outlined : Icons.person_add),
              label: Text(_isEditing ? 'Lưu thay đổi' : 'Thêm thành viên'),
            ),
          ],
        ),
      ),
    );
  }
}
