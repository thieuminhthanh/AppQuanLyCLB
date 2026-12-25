# Quản lý hoạt động Câu lạc bộ Công nghệ thông tin HUMG (CLB IT / IT Club)

Ứng dụng di động đa nền tảng xây dựng bằng **Flutter** & **Material Design 3**, phục vụ quản lý hoạt động, thành viên, sự kiện và đăng ký tham gia của **Câu lạc bộ Công nghệ thông tin HUMG** (Trường Đại học Mỏ - Địa chất).

---

## Thông tin đồ án

- **Họ và tên sinh viên:** Thiều Minh Thành
- **Mã số sinh viên (MSSV):** *2321050015*
- **Lớp:** DCCTKH68B
- **Môn học:** *Phát triển ứng dụng di động đa nền tảng 1*
- **Giảng viên hướng dẫn:** *Trần Trường Giang*

---

## Chức năng chính

### 1. Phân quyền đăng nhập (2 vai trò)
- **Không có chức năng đăng ký tự do**; sử dụng danh sách **28 thành viên** chính thức của CLB.
- **Quy tắc tài khoản:**
  - **Tên đăng nhập:** Họ và tên viết liền không dấu, chữ thường (ví dụ: `thieuminhthanh`).
  - **Mật khẩu:** Ngày tháng năm sinh định dạng `ddmmyyyy` (ví dụ: `04112003`).
- **Tài khoản mẫu:**
  - **Ban chủ nhiệm (Admin):** `thieuminhthanh` / `04112003` (Chủ nhiệm)
  - **Ban chủ nhiệm (Admin):** `daothidiemquynh` / `15032006` (Phó chủ nhiệm)
  - **Thành viên (Member):** `nguyentienkhoi` / `22062005`

### 2. Điều hướng sau khi đăng nhập (`BottomNavigationBar` 2 tab + `Drawer`)
- **Trang chủ (`HomeTab`):**
  - Thống kê nhanh thành viên, hoạt động, đơn chờ duyệt.
  - `TabBar` gồm **Hoạt động CLB** (9 hoạt động thực tế + ảnh sự kiện + banner vinh danh 05 Sinh viên 5 tốt) và **Thông báo (API)** lấy dữ liệu từ REST API `JSONPlaceholder` (kèm `CircularProgressIndicator`, bắt lỗi `try-catch`, kéo để làm mới).
- **Trang chức năng (`FeaturesGridTab` - `GridView` phân quyền):**
  - **Ban chủ nhiệm (6 thẻ):** Quản lý sự kiện (thêm/sửa/xóa), Duyệt đăng ký (`DataTable`), Quản lý thành viên (`DataTable`), Điểm danh hoạt động, Gương mặt SV5T, Thống kê tổng quan.
  - **Thành viên (4 thẻ):** Lịch sự kiện của tôi, Đăng ký hoạt động, Sự kiện yêu thích, Hồ sơ cá nhân (cập nhật MSSV/email/SĐT + bật/tắt Dark Mode).

---

## Kiến trúc mã nguồn

```text
lib/
├── core/
│   ├── constants/     # Màu sắc HUMG, dữ liệu mẫu CLB (28 TV, 9 sự kiện, 5 SV5T)
│   └── theme/         # Material 3 Light & Dark Theme
├── models/            # ClubMember, ClubEvent, EventRegistration, Announcement
├── providers/         # AuthProvider, ThemeProvider, ClubProvider (ChangeNotifier)
├── services/          # ApiService (http), StorageService (shared_preferences)
├── screens/           # Các màn hình nghiệp vụ cho 2 Role
├── widgets/           # AppDrawer, EventCard, FeatureGridCard, StatusBadge
└── main.dart
```

---

## Đáp ứng 08 tiêu chí kỹ thuật

1. **Layout Widgets:** `Row`, `Column`, `Stack`, `Expanded`, `Flexible`, `Wrap`, `ListView`, `GridView`, `AspectRatio`, `ConstrainedBox`, `SingleChildScrollView`.
2. **Useful Widgets:** `AppBar`, `Drawer`, `BottomNavigationBar`, `TabBar`, `SnackBar`, `AlertDialog`, `Card`, `DataTable`, `ElevatedButton`, `IconButton`, `FloatingActionButton`, `SwitchListTile`, `CheckboxListTile`.
3. **Form & Validation:** Form đăng nhập, Form tạo/sửa sự kiện (BCN), Form đăng ký hoạt động (Member), Form cập nhật hồ sơ cá nhân — đều dùng `GlobalKey<FormState>` + `validator` kiểm tra rỗng, MSSV, email, SĐT, `DatePicker`, `DropdownButtonFormField`.
4. **Đa màn hình & Điều hướng:** `Navigator.push`, `Navigator.pop`, `Navigator.pushReplacement`, `Navigator.pushAndRemoveUntil`, truyền trực tiếp object `ClubEvent` sang `EventDetailScreen` / `EventFormScreen` / `RegistrationFormScreen`.
5. **Local Storage (`shared_preferences`):** Lưu bền vững phiên đăng nhập, chế độ Dark/Light, danh sách yêu thích, danh sách sự kiện, đơn đăng ký và thông tin hồ sơ đã cập nhật.
6. **REST API (`http`):** Gọi `https://jsonplaceholder.typicode.com/posts?_limit=8`, parse JSON qua `Announcement.fromJson`, hiển thị `CircularProgressIndicator`, xử lý ngoại lệ `try-catch` kèm nút thử lại.
7. **State Management (`ChangeNotifier` + `provider`):** Tách biệt hoàn toàn logic và UI qua `AuthProvider`, `ThemeProvider`, `ClubProvider`.
8. **Tài liệu `README.md`:** Đầy đủ thông tin cài đặt, tài khoản mẫu và khung ảnh chụp màn hình.

---

## Yêu cầu môi trường & Hướng dẫn chạy

- **Flutter SDK:** `>= 3.22.0`
- **Dart SDK:** `>= 3.2.0 < 4.0.0`

```bash
# 1. Cài đặt các thư viện phụ thuộc
flutter pub get

# 2. (Nếu chưa có thư mục platform android/ios/windows/web, chạy lệnh sau một lần)
flutter create . --project-name humg_it_club_manager

# 3. Chạy ứng dụng
flutter run
```

---

## Ảnh chụp màn hình (Screenshots)

| Đăng nhập | Trang chủ | Lưới chức năng (BCN) | 
| :---: | :---: | :---: | :---: |
| ![alt text](screenshot/image-1.png) | ![alt text](screenshot/image-2.png) | ![alt text](screenshot/image-3.png) | 

| Duyệt đăng ký | Quản lý thành viên | Hồ sơ & Dark Mode |
| :---: | :---: | :---: | :---: |
| ![alt text](screenshot/image-4.png) | ![alt text](screenshot/image-5.png) | ![alt text](screenshot/image-6.png) |
