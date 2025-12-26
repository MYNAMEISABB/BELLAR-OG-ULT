import 'package:flutter/material.dart';
import 'package:bento_board/theme.dart';
import 'package:bento_board/services/user_service.dart';
import 'package:bento_board/services/game_service.dart';
import 'package:bento_board/components/game_card.dart';
import 'package:bento_board/models/user.dart';
import 'package:bento_board/models/game.dart';
import 'package:go_router/go_router.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  static bool _hasShownLocationSheet = false;

  String _searchQuery = '';
  final UserService _userService = UserService();
  late Future<List<User>> _playersFuture;

  @override
  void initState() {
    super.initState();

    // Show the location permission sheet only the first time
    if (!_hasShownLocationSheet) {
      _hasShownLocationSheet = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLocationPermissionSheet(context);
      });
    }

      _playersFuture = _userService.getNearbyPlayers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NEARBY PLAYERS',
                      style: context.textStyles.headlineLarge),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (value) => setState(() => _searchQuery = value),
                    style: context.textStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Search players by name',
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
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<User>>(
                future: _playersFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: BentoColors.acidLime,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Failed to load nearby players',
                        style: context.textStyles.bodyMedium
                            ?.withColor(BentoColors.textGrey),
                      ),
                    );
                  }

                  var players = snapshot.data ?? [];
                  if (_searchQuery.trim().isNotEmpty) {
                    final query = _searchQuery.trim().toLowerCase();
                    players = players
                        .where((p) =>
                            p.name.toLowerCase().contains(query))
                        .toList();
                  }

                  if (players.isEmpty) {
                    return Center(
                      child: Text(
                        'No players found nearby.',
                        style: context.textStyles.bodyMedium
                            ?.withColor(BentoColors.textGrey),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: players.length,
                    itemBuilder: (context, index) {
                      final player = players[index];
                      return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: BentoColors.cardSurface,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: BentoColors.skyBlue,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(player.avatar,
                                style: const TextStyle(fontSize: 28)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(player.name,
                                  style: context.textStyles.titleMedium),
                              const SizedBox(height: 4),
                              Text(player.role,
                                  style: context.textStyles.bodySmall),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.navigation,
                                      color: BentoColors.acidLime, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${player.distance} km',
                                    style: context.textStyles.labelSmall
                                        ?.withColor(BentoColors.acidLime),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            backgroundColor: BentoColors.acidLime
                                .withValues(alpha: 0.15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          onPressed: () =>
                              _showInviteSheet(context, player.name),
                          icon: const Icon(Icons.sports_soccer,
                              color: BentoColors.acidLime, size: 18),
                          label: Text(
                            'Invite',
                            style: context.textStyles.labelMedium
                                ?.withColor(BentoColors.acidLime),
                          ),
                        ),
                      ],
                    ),
                     );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInviteSheet(BuildContext context, String playerName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return FutureBuilder<List<Game>>(
          future: GameService().getAllGames(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: BentoColors.acidLime,
                ),
              );
            }

            if (snapshot.hasError) {
              return Container(
                height: MediaQuery.of(context).size.height * 0.7,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: BentoColors.deepCharcoal,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: Center(
                  child: Text(
                    'Failed to load games.',
                    style: context.textStyles.bodyMedium
                        ?.withColor(BentoColors.textGrey),
                  ),
                ),
              );
            }

            final allGames = snapshot.data ?? [];
            final upcomingGames = allGames
                .where((g) => g.dateTime.isAfter(DateTime.now()))
                .toList();

            return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: BentoColors.deepCharcoal,
            borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: BentoColors.textGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Invite $playerName',
                style: context.textStyles.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Select a session to invite this player to join.',
                style:
                    context.textStyles.bodySmall?.withColor(BentoColors.textGrey),
              ),
               const SizedBox(height: 24),
               if (upcomingGames.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.sentiment_dissatisfied,
                            color: BentoColors.textGrey, size: 40),
                        const SizedBox(height: 12),
                        Text(
                          'No upcoming sessions available.\nCreate one from the Explore tab.',
                          style: context.textStyles.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                 )
               else
                 Expanded(
                   child: ListView.builder(
                     itemCount: upcomingGames.length,
                     itemBuilder: (context, index) => Padding(
                       padding: const EdgeInsets.only(bottom: 16),
                       child: GameCard(
                         game: upcomingGames[index],
                         onTap: () {
                           Navigator.pop(context);
                           ScaffoldMessenger.of(context).showSnackBar(
                             SnackBar(
                               content: Text(
                                   'Invite sent to $playerName for ${upcomingGames[index].title}'),
                             ),
                           );
                         },
                       ),
                     ),
                   ),
                 ),
            ],
          ),
         );
          },
        );
      },
    );
  }

  void _showLocationPermissionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: BentoColors.deepCharcoal,
            borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: BentoColors.textGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Use your real location?',
                style: context.textStyles.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Allow Google location so we can suggest players and games that are truly near you.',
                style: context.textStyles.bodySmall
                    ?.withColor(BentoColors.textGrey),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Not now',
                          style: context.textStyles.labelLarge
                              ?.withColor(BentoColors.textGrey)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Allow',
                        style: context.textStyles.labelLarge
                            ?.withColor(Colors.black),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
