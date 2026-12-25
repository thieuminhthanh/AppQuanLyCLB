import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/club_provider.dart';
import '../widgets/event_card.dart';
import 'event_detail_screen.dart';

class FavoriteEventsScreen extends StatelessWidget {
  const FavoriteEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final club = context.watch<ClubProvider>();
    final favorites = club.favoriteEvents;

    return Scaffold(
      appBar: AppBar(title: const Text('Sự kiện yêu thích')),
      body: favorites.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border, size: 56, color: Colors.grey),
                    SizedBox(height: 12),
                    Text(
                      'Bạn chưa lưu sự kiện yêu thích nào.\nHãy nhấn biểu tượng trái tim trên mỗi sự kiện để lưu bền vững.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final event = favorites[index];
                return EventCard(
                  event: event,
                  isFavorite: true,
                  onToggleFavorite: () => club.toggleFavorite(event.id),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventDetailScreen(event: event),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
