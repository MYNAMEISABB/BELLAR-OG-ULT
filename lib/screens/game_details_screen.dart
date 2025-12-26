import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bento_board/theme.dart';
import 'package:bento_board/models/game.dart';
import 'package:bento_board/services/game_service.dart';
import 'package:bento_board/services/user_service.dart';
import 'package:intl/intl.dart';

class GameDetailsScreen extends StatefulWidget {
  final String gameId;

  const GameDetailsScreen({super.key, required this.gameId});

  @override
  State<GameDetailsScreen> createState() => _GameDetailsScreenState();
}

class _GameDetailsScreenState extends State<GameDetailsScreen> {
  final GameService _gameService = GameService();
  final UserService _userService = UserService();
  bool _isJoined = false;
  late Future<_GameDetailsData?> _detailsFuture;

  @override
  void initState() {
    super.initState();
    _detailsFuture = _loadDetails();
  }

  Future<_GameDetailsData?> _loadDetails() async {
    final game = await _gameService.getGameById(widget.gameId);
    if (game == null) return null;
    final user = await _userService.getCurrentUser();
    _isJoined = user != null && game.playerIds.contains(user.id);
    return _GameDetailsData(game: game, currentUserId: user?.id);
  }

  Future<void> _toggleJoin(_GameDetailsData data) async {
    final userId = data.currentUserId;
    if (userId == null) return;

    if (_isJoined) {
      await _gameService.leaveGame(widget.gameId, userId);
    } else {
      await _gameService.joinGame(widget.gameId, userId);
    }

    setState(() {
      _isJoined = !_isJoined;
      _detailsFuture = _loadDetails();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<_GameDetailsData?>(
        future: _detailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: BentoColors.acidLime),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Game not found'));
          }

          final data = snapshot.data!;
          final game = data.game;

          return Stack(
            children: [
            Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.4,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(game.venueImage, fit: BoxFit.cover),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.3),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
               Expanded(
                child: Container(
                  transform: Matrix4.translationValues(0, -40, 0),
                  decoration: const BoxDecoration(
                    color: BentoColors.deepCharcoal,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                  ),
                   child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(game.title, style: context.textStyles.headlineMedium),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: BentoColors.acidLime,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                game.isFree ? 'FREE' : '${game.price} MZN',
                                style: context.textStyles.titleMedium?.withColor(Colors.black),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: _InfoCard(
                                icon: Icons.calendar_today,
                                title: 'Date & Time',
                                subtitle: '${DateFormat('EEE, MMM d').format(game.dateTime)}\n${DateFormat('HH:mm').format(game.dateTime)}',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _InfoCard(
                                icon: Icons.people,
                                title: 'Players',
                                subtitle: '${game.currentPlayers}/${game.maxPlayers}\njoined',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: BentoColors.cardSurface,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: BentoColors.acidLime,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    game.organizerAvatar,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Organized by', style: context.textStyles.bodySmall),
                                    Text(game.organizerName, style: context.textStyles.titleMedium),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: BentoColors.deepCharcoal,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.chat_bubble_outline, color: BentoColors.textGrey, size: 20),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text('About', style: context.textStyles.titleLarge),
                        const SizedBox(height: 12),
                        Text(
                          game.description,
                          style: context.textStyles.bodyMedium?.withColor(BentoColors.textGrey),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: BentoColors.textGrey, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                game.location,
                                style: context.textStyles.bodyMedium?.withColor(BentoColors.textGrey),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: AppSpacing.paddingMd,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _ActionButton(
                    icon: Icons.arrow_back,
                    onTap: () => context.pop(),
                  ),
                  _ActionButton(
                    icon: Icons.share,
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: BentoColors.deepCharcoal,
                border: Border(
                  top: BorderSide(color: BentoColors.cardSurface, width: 1),
                ),
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                     child: ElevatedButton(
                     onPressed: game.currentPlayers >= game.maxPlayers && !_isJoined
                         ? null
                         : () => _toggleJoin(data),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isJoined ? BentoColors.errorRed : BentoColors.acidLime,
                      foregroundColor: _isJoined ? Colors.white : Colors.black,
                      disabledBackgroundColor: BentoColors.cardSurface,
                      disabledForegroundColor: BentoColors.textGrey,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    child: Text(
                      _isJoined ? 'Leave Game' : game.currentPlayers >= game.maxPlayers ? 'Game Full' : 'Join Game',
                      style: context.textStyles.labelLarge,
                    ),
                  ),
                ),
              ),
            ),
           ),
         ],
       );
        },
      ),
    );
  }
}

class _GameDetailsData {
  final Game game;
  final String? currentUserId;

  _GameDetailsData({required this.game, required this.currentUserId});
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: BentoColors.deepCharcoal.withValues(alpha: 0.9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BentoColors.periwinkle,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 12),
          Text(title, style: context.textStyles.labelSmall?.withColor(Colors.white.withValues(alpha: 0.8))),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: context.textStyles.titleSmall?.withColor(Colors.white),
          ),
        ],
      ),
    );
  }
}
