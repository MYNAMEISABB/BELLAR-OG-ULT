import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bento_board/theme.dart';
import 'package:bento_board/services/game_service.dart';
import 'package:bento_board/services/user_service.dart';
import 'package:bento_board/components/game_card.dart';
import 'package:bento_board/screens/create_game_modal.dart';
import 'package:bento_board/models/game.dart';
import 'package:intl/intl.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final GameService _gameService = GameService();
  final UserService _userService = UserService();
  DateTime? _selectedDate; // null means "ALL" dates
  String _selectedTab = 'Explore';
  String _searchQuery = '';

  List<DateTime> _generateDates() {
    final List<DateTime> dates = [];
    for (int i = 0; i < 7; i++) {
      dates.add(DateTime.now().add(Duration(days: i)));
    }
    return dates;
  }

  @override
  Widget build(BuildContext context) {
    final dates = _generateDates();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: AppSpacing.paddingLg,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _showCreateGameModal(context),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: BentoColors.salmon,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add,
                          color: Colors.black, size: 28),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      onChanged: (value) => setState(() => _searchQuery = value),
                      style: context.textStyles.bodyMedium,
                      decoration: InputDecoration(
                        hintText: 'Search by game, sport or venue',
                        hintStyle: context.textStyles.bodyMedium
                            ?.withColor(BentoColors.textGrey),
                        prefixIcon: const Icon(Icons.search,
                            color: BentoColors.textGrey, size: 20),
                        filled: true,
                        fillColor: BentoColors.cardSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 0),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  _TabButton(
                    label: 'Explore',
                    isSelected: _selectedTab == 'Explore',
                    onTap: () => setState(() => _selectedTab = 'Explore'),
                  ),
                  const SizedBox(width: 12),
                  _TabButton(
                    label: 'My Games',
                    isSelected: _selectedTab == 'My Games',
                    onTap: () => setState(() => _selectedTab = 'My Games'),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate ?? now,
                        firstDate: now.subtract(const Duration(days: 365)),
                        lastDate: now.add(const Duration(days: 365)),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: BentoColors.acidLime,
                                surface: BentoColors.deepCharcoal,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    icon: const Icon(
                      Icons.calendar_today,
                      color: BentoColors.textGrey,
                      size: 18,
                    ),
                    label: Text(
                      _selectedDate == null
                          ? 'Pick date'
                          : DateFormat('dd MMM').format(_selectedDate!),
                      style: context.textStyles.labelMedium
                          ?.withColor(BentoColors.textGrey),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: dates.length + 2,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _DateChip(
                      label: 'ALL',
                      isSelected: _selectedDate == null,
                      onTap: () => setState(() => _selectedDate = null),
                    );
                  }
                  if (index == dates.length + 1) {
                    // Custom date picker chip
                    return _DateChip(
                      label: '+',
                      subtitle: 'Pick',
                      isSelected: false,
                      onTap: () async {
                        final now = DateTime.now();
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate ?? now,
                          firstDate: now.subtract(const Duration(days: 365)),
                          lastDate: now.add(const Duration(days: 365)),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: BentoColors.acidLime,
                                  surface: BentoColors.deepCharcoal,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() => _selectedDate = picked);
                        }
                      },
                    );
                  }

                  final date = dates[index - 1];
                  final isToday = date.day == DateTime.now().day;
                  return _DateChip(
                    label: DateFormat('dd').format(date),
                    subtitle:
                        isToday ? 'Today' : DateFormat('EEE').format(date),
                    isSelected: _selectedDate != null &&
                        _selectedDate!.year == date.year &&
                        _selectedDate!.month == date.month &&
                        _selectedDate!.day == date.day,
                    onTap: () => setState(() => _selectedDate = date),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<Game>>(
                future: _loadGames(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: BentoColors.acidLime),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Failed to load games',
                        style: context.textStyles.bodyMedium
                            ?.withColor(BentoColors.textGrey),
                      ),
                    );
                  }

                  final games = snapshot.data ?? [];
                  if (games.isEmpty) {
                    return Center(
                      child: Text(
                        'No games found for this filter.',
                        style: context.textStyles.bodyMedium
                            ?.withColor(BentoColors.textGrey),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: games.length,
                    itemBuilder: (context, index) => GameCard(
                      game: games[index],
                      onTap: () => context.push('/game/${games[index].id}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateGameModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const CreateGameModal(),
    );
  }

  Future<List<Game>> _loadGames() async {
    final currentUser = await _userService.getCurrentUser();
    final userId = currentUser?.id;

    List<Game> games;
    if (_selectedTab == 'My Games') {
      if (userId == null) {
        return [];
      }
      if (_selectedDate == null) {
        games = await _gameService.getGamesForUser(userId);
      } else {
        games = await _gameService.getGamesForUserByDate(userId, _selectedDate!);
      }
    } else {
      if (_selectedDate == null) {
        games = await _gameService.getAllGames();
      } else {
        games = await _gameService.getGamesByDate(_selectedDate!);
      }
    }

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      games = games.where((game) {
        final title = game.title.toLowerCase();
        final category = game.category.toLowerCase();
        final location = game.location.toLowerCase();
        return title.contains(query) ||
            category.contains(query) ||
            location.contains(query);
      }).toList();
    }

    return games;
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? BentoColors.salmon : BentoColors.cardSurface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.black : BentoColors.textGrey,
          ),
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _DateChip({
    required this.label,
    this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : BentoColors.cardSurface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isSelected ? Colors.black : BentoColors.textWhite,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Colors.black.withValues(alpha: 0.6)
                      : BentoColors.textGrey,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
