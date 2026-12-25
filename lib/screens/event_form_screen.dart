import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/club_provider.dart';
import '../widgets/smart_image.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.existingEvent});

  final ClubEvent? existingEvent;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _locationController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _participantsController;
  late final TextEditingController _facebookController;

  static const _categories = [
    'Workshop & Học thuật',
    'Học thuật',
    'Cuộc thi',
    'Vinh danh',
    'Phong trào',
    'Gắn kết nội bộ',
    'Sự kiện lớn',
    'Văn nghệ & Phong trào',
  ];

  late String _selectedCategory;
  late String _selectedDate;
  late bool _isUpcoming;
  String? _selectedImage;

  static const _presetImages = [
    'assets/images/activities/workshop_ai_2026.jpg',
    'assets/images/activities/running_it.jpg',
    'assets/images/activities/on_tap_lt_1.jpg',
    'assets/images/activities/on_tap_lt_2.jpg',
    'assets/images/activities/humg_60_years.jpg',
    'assets/images/activities/hoi_dien_van_nghe.jpg',
    'assets/images/activities/nha_giao_vn.jpg',
    'assets/images/activities/quoc_te_nam_gioi.jpg',
  ];

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingEvent;
    _titleController = TextEditingController(text: e?.title ?? '');
    _locationController = TextEditingController(
      text: e?.location ?? 'Hội trường HUMG',
    );
    _descriptionController = TextEditingController(text: e?.description ?? '');
    _participantsController = TextEditingController(
      text: e?.participants ?? 'Toàn thể thành viên CLB IT HUMG',
    );
    _facebookController = TextEditingController(text: e?.facebookUrl ?? '');
    _selectedCategory = (e != null && _categories.contains(e.category))
        ? e.category
        : _categories.first;
    _selectedDate = e?.date ?? DateFormat('dd/MM/yyyy').format(DateTime.now());
    _isUpcoming = e?.isUpcoming ?? true;
    _selectedImage = e?.imageAsset;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _participantsController.dispose();
    _facebookController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final club = context.read<ClubProvider>();
    final participants = _participantsController.text.trim();
    final fb = _facebookController.text.trim();

    if (_isEditing) {
      final updated = widget.existingEvent!.copyWith(
        title: _titleController.text.trim(),
        category: _selectedCategory,
        date: _selectedDate,
        location: _locationController.text.trim(),
        description: _descriptionController.text.trim(),
        imageAsset: _selectedImage,
        participants: participants,
        isUpcoming: _isUpcoming,
        requireApproval: false,
        facebookUrl: fb.isEmpty ? null : fb,
      );
      await club.updateEvent(updated);
    } else {
      final created = ClubEvent(
        id: 'e_${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text.trim(),
        category: _selectedCategory,
        date: _selectedDate,
        location: _locationController.text.trim(),
        description: _descriptionController.text.trim(),
        imageAsset: _selectedImage,
        participants: participants,
        isUpcoming: _isUpcoming,
        requireApproval: false,
        facebookUrl: fb.isEmpty ? null : fb,
      );
      await club.addEvent(created);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Đã cập nhật sự kiện thành công!'
                : 'Đã thêm sự kiện mới thành công!',
          ),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Chỉnh sửa sự kiện' : 'Thêm sự kiện mới'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildImagePickerCard(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Tên hoạt động / sự kiện *',
                prefixIcon: Icon(Icons.title),
              ),
              maxLines: 2,
              validator: (v) {
                if ((v ?? '').trim().length < 5) {
                  return 'Tên sự kiện tối thiểu 5 ký tự';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Danh mục hoạt động',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedCategory = v);
              },
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Ngày tổ chức (bấm để chọn)',
                  prefixIcon: Icon(Icons.calendar_month_outlined),
                ),
                child: Text(_selectedDate),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: 'Địa điểm *',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Vui lòng nhập địa điểm' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _participantsController,
              decoration: const InputDecoration(
                labelText: 'Thành phần tham gia *',
                hintText: 'Ví dụ: Toàn thể thành viên CLB IT HUMG',
                prefixIcon: Icon(Icons.groups_outlined),
              ),
              validator: (v) => (v ?? '').trim().isEmpty
                  ? 'Vui lòng nhập thành phần tham gia'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Mô tả chi tiết *',
                alignLabelWithHint: true,
              ),
              validator: (v) => (v ?? '').trim().length < 10
                  ? 'Mô tả tối thiểu 10 ký tự'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _facebookController,
              decoration: const InputDecoration(
                labelText: 'Link bài viết Facebook (tùy chọn)',
                prefixIcon: Icon(Icons.link),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                title: const Text('Mở đăng ký / Sự kiện sắp diễn ra'),
                value: _isUpcoming,
                onChanged: (v) => setState(() => _isUpcoming = v),
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isEditing ? 'Lưu thay đổi' : 'Tạo sự kiện'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePickerCard() {
    final hasImage = _selectedImage != null && _selectedImage!.isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: SmartEventImage(path: _selectedImage, iconSize: 40),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: _showImagePickerSheet,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(hasImage ? 'Đổi ảnh hoạt động' : 'Cập nhật ảnh'),
                ),
                const Spacer(),
                if (hasImage)
                  TextButton(
                    onPressed: () => setState(() => _selectedImage = null),
                    child: const Text('Gỡ ảnh'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFromDevice(BuildContext sheetContext) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        setState(() => _selectedImage = picked.path);
        if (sheetContext.mounted) Navigator.pop(sheetContext);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể mở thư viện ảnh: $e')),
        );
      }
    }
  }

  void _showImagePickerSheet() {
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
                'Cập nhật ảnh hoạt động',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _pickFromDevice(ctx),
                icon: const Icon(Icons.folder_open_outlined),
                label: const Text('Chọn ảnh từ thư mục / thiết bị'),
              ),
              const SizedBox(height: 14),
              const Text(
                'Hoặc chọn ảnh có sẵn của CLB:',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _presetImages.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (_, idx) {
                  final path = _presetImages[idx];
                  return InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      setState(() => _selectedImage = path);
                      Navigator.pop(ctx);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(path, fit: BoxFit.cover),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              TextField(
                controller: urlController,
                decoration: const InputDecoration(
                  labelText: 'Hoặc dán URL ảnh (https://...)',
                  prefixIcon: Icon(Icons.link),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () {
                  final url = urlController.text.trim();
                  if (!url.startsWith('http://') &&
                      !url.startsWith('https://')) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'URL ảnh phải bắt đầu bằng http:// hoặc https://',
                        ),
                      ),
                    );
                    return;
                  }
                  setState(() => _selectedImage = url);
                  Navigator.pop(ctx);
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
}
