import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/club_provider.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';
import 'event_form_screen.dart';

class EventListManageScreen extends StatefulWidget {
  const EventListManageScreen({super.key});

  @override
  State<EventListManageScreen> createState() => _EventListManageScreenState();
}

class _EventListManageScreenState extends State<EventListManageScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final club = context.watch<ClubProvider>();
    final isAdmin = auth.isAdmin;

    final filtered = club.events.where((e) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return e.title.toLowerCase().contains(q) ||
          e.category.toLowerCase().contains(q) ||
          e.date.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'Quản lý sự kiện' : 'Danh sách hoạt động'),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EventFormScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Tạo sự kiện'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Tìm kiếm sự kiện, danh mục, ngày...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v.trim()),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('Không tìm thấy hoạt động phù hợp.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final event = filtered[index];
                      return EventCard(
                        event: event,
                        isFavorite: club.isFavorite(event.id),
                        onToggleFavorite: () => club.toggleFavorite(event.id),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EventDetailScreen(event: event),
                            ),
                          );
                        },
                        trailingAction: isAdmin
                            ? IconButton(
                                tooltip: 'Sửa sự kiện',
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EventFormScreen(
                                        existingEvent: event,
                                      ),
                                    ),
                                  );
                                },
                              )
                            : const Text('Chi tiết →'),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
