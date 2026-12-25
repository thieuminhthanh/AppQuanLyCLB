import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/club_provider.dart';
import '../widgets/feature_grid_card.dart';
import 'event_list_manage_screen.dart';
import 'favorite_events_screen.dart';
import 'member_list_screen.dart';
import 'my_registrations_screen.dart';
import 'profile_screen.dart';
import 'registration_approval_screen.dart';
import 'statistics_screen.dart';

class FeaturesGridTab extends StatelessWidget {
  const FeaturesGridTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final club = context.watch<ClubProvider>();
    final isAdmin = auth.isAdmin;
    final user = auth.currentUser;

    final adminCards = [
      FeatureGridCard(
        title: 'Quản lý sự kiện',
        subtitle: 'Thêm, sửa, xóa hoạt động của CLB',
        icon: Icons.event_available_outlined,
        color: AppColors.primary,
        badgeCount: club.events.length,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EventListManageScreen()),
        ),
      ),
      FeatureGridCard(
        title: 'Duyệt & Điểm danh',
        subtitle: 'Xác nhận tham gia & điểm danh thành viên',
        icon: Icons.how_to_reg_outlined,
        color: AppColors.warning,
        badgeCount: club.pendingRegistrationsCount,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const RegistrationApprovalScreen(),
          ),
        ),
      ),
      FeatureGridCard(
        title: 'Quản lý thành viên',
        subtitle: 'Danh sách thành viên CLB IT HUMG',
        icon: Icons.groups_outlined,
        color: AppColors.secondary,
        badgeCount: auth.members.length,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MemberListScreen()),
        ),
      ),
      FeatureGridCard(
        title: 'Thống kê tổng quan',
        subtitle: 'Chi tiết từng hoạt động & người tham gia',
        icon: Icons.bar_chart_outlined,
        color: AppColors.success,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const StatisticsScreen()),
        ),
      ),
    ];

    final memberCards = [
      FeatureGridCard(
        title: 'Lịch sự kiện của tôi',
        subtitle: 'Các hoạt động bạn đã đăng ký',
        icon: Icons.event_note_outlined,
        color: AppColors.primary,
        badgeCount: user == null
            ? 0
            : club.registrationsForUser(user.username).length,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MyRegistrationsScreen()),
        ),
      ),
      FeatureGridCard(
        title: 'Đăng ký hoạt động',
        subtitle: 'Chọn sự kiện & gửi đơn tham gia',
        icon: Icons.app_registration_outlined,
        color: AppColors.secondary,
        badgeCount: club.upcomingEvents.length,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EventListManageScreen()),
        ),
      ),
      FeatureGridCard(
        title: 'Sự kiện yêu thích',
        subtitle: 'Lưu bền vững bằng SharedPreferences',
        icon: Icons.favorite_outline,
        color: AppColors.danger,
        badgeCount: club.favoriteEventIds.length,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FavoriteEventsScreen()),
        ),
      ),
      FeatureGridCard(
        title: 'Hồ sơ cá nhân',
        subtitle: 'Đổi ảnh đại diện, cập nhật & giao diện',
        icon: Icons.person_outline,
        color: AppColors.success,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ),
      ),
    ];

    final cards = isAdmin ? adminCards : memberCards;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAdmin
                          ? 'Bảng chức năng Ban chủ nhiệm'
                          : 'Bảng chức năng Thành viên',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isAdmin
                          ? 'Quyền quản trị toàn diện CLB IT HUMG'
                          : 'Theo dõi và đăng ký hoạt động CLB IT HUMG',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Chip(
                avatar: Icon(
                  isAdmin ? Icons.admin_panel_settings : Icons.badge_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                label: Text(isAdmin ? 'Admin' : 'Member'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              itemCount: cards.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (_, index) => cards[index],
            ),
          ),
        ],
      ),
    );
  }
}
