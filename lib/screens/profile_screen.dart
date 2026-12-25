import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/seed_data.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _classController;
  late final TextEditingController _studentCodeController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;

  static const _presetAvatars = [
    SeedData.logoAsset,
    'assets/images/sv5t/thieu_minh_thanh.jpg',
    'assets/images/sv5t/dao_thi_diem_quynh.jpg',
    'assets/images/sv5t/nguyen_tien_khoi.jpg',
    'assets/images/sv5t/le_thi_hue.jpg',
    'assets/images/sv5t/dan_thi_thuy_duong.jpg',
    'assets/images/activities/running_it.jpg',
    'assets/images/activities/workshop_ai_2026.jpg',
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _classController = TextEditingController(text: user?.className ?? '');
    _studentCodeController =
        TextEditingController(text: user?.studentCode ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _classController.dispose();
    _studentCodeController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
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

  void _showChangeAvatarSheet() {
    final urlController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Thay đổi ảnh đại diện',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Chọn nhanh từ bộ ảnh CLB hoặc dán đường dẫn URL ảnh cá nhân:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _presetAvatars.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (_, index) {
                  final path = _presetAvatars[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(40),
                    onTap: () async {
                      await context.read<AuthProvider>().updateAvatar(path);
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Đã cập nhật ảnh đại diện!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
                    child: CircleAvatar(
                      backgroundImage: AssetImage(path),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  labelText: 'Hoặc dán URL ảnh (https://...)',
                  prefixIcon: Icon(Icons.link),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () async {
                  final url = urlController.text.trim();
                  if (!url.startsWith('http://') &&
                      !url.startsWith('https://')) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text('URL ảnh phải bắt đầu bằng http:// hoặc https://'),
                      ),
                    );
                    return;
                  }
                  await context.read<AuthProvider>().updateAvatar(url);
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã cập nhật ảnh đại diện từ URL!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.check),
                label: const Text('Áp dụng URL ảnh'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    await context.read<AuthProvider>().updateCurrentProfile(
          studentCode: _studentCodeController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          className: _classController.text,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã cập nhật hồ sơ và lưu vào thiết bị!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ cá nhân')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 38,
                          backgroundImage: _resolveAvatar(user?.avatarAsset),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: InkWell(
                            onTap: _showChangeAvatarSheet,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? '',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${user?.position ?? ''} • ${user?.dateOfBirth ?? ''}',
                          ),
                          Text(
                            'Tài khoản: ${user?.username ?? ''}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: _showChangeAvatarSheet,
                            icon: const Icon(Icons.photo_outlined, size: 16),
                            label: const Text('Thay ảnh đại diện'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                secondary: Icon(
                  themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
                title: const Text('Chế độ tối (Dark Mode)'),
                subtitle: const Text('Tự động lưu lại bằng SharedPreferences'),
                value: themeProvider.isDarkMode,
                onChanged: (v) => themeProvider.setDarkMode(v),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Cập nhật thông tin liên hệ',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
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
                  return 'SĐT phải bắt đầu bằng 0 và gồm 10-11 số';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Lưu hồ sơ'),
            ),
          ],
        ),
      ),
    );
  }
}
