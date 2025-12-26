import 'package:flutter/material.dart';
import 'package:bento_board/theme.dart';
import 'package:bento_board/services/venue_service.dart';
import 'package:bento_board/services/game_service.dart';
import 'package:bento_board/models/venue.dart';
import 'package:bento_board/models/game.dart';
import 'package:bento_board/components/game_card.dart';
import 'package:go_router/go_router.dart';

class FieldsScreen extends StatelessWidget {
  const FieldsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: AppSpacing.paddingLg,
              child: Text('FIELDS', style: context.textStyles.headlineLarge),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<Venue>>(
                future: VenueService().getAllVenues(),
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
                        'Failed to load fields',
                        style: context.textStyles.bodyMedium
                            ?.withColor(BentoColors.textGrey),
                      ),
                    );
                  }

                  final venues = snapshot.data ?? [];
                  if (venues.isEmpty) {
                    return Center(
                      child: Text(
                        'No fields available yet.',
                        style: context.textStyles.bodyMedium
                            ?.withColor(BentoColors.textGrey),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: venues.length,
                    itemBuilder: (context, index) => VenueCard(venue: venues[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VenueCard extends StatelessWidget {
  final Venue venue;

  const VenueCard({super.key, required this.venue});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showVenueGames(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: BentoColors.cardSurface,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(32)),
                  child: Image.asset(
                    venue.image,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: venue.type == 'Indoor'
                          ? BentoColors.periwinkle
                          : BentoColors.pastelYellow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      venue.type,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: venue.type == 'Indoor'
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(venue.name, style: context.textStyles.titleLarge),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: BentoColors.textGrey, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        venue.location,
                        style: context.textStyles.bodySmall
                            ?.withColor(BentoColors.textGrey),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color:
                              BentoColors.acidLime.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.sports_soccer,
                                color: BentoColors.acidLime, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '${venue.activeSessions} Active',
                              style: context.textStyles.labelSmall
                                  ?.withColor(BentoColors.acidLime),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVenueGames(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return FutureBuilder<List<Game>>(
          future: GameService().getGamesByLocation(venue.name),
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
                height: MediaQuery.of(context).size.height * 0.75,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: BentoColors.deepCharcoal,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: Center(
                  child: Text(
                    'Failed to load games for this field.',
                    style: context.textStyles.bodyMedium
                        ?.withColor(BentoColors.textGrey),
                  ),
                ),
              );
            }

            final games = snapshot.data ?? [];

            return Container(
          height: MediaQuery.of(context).size.height * 0.75,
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
                venue.name,
                style: context.textStyles.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Sessions at this field',
                style:
                    context.textStyles.bodySmall?.withColor(BentoColors.textGrey),
              ),
               const SizedBox(height: 24),
               if (games.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.sentiment_satisfied,
                            color: BentoColors.textGrey, size: 40),
                        const SizedBox(height: 12),
                        Text(
                          'No games scheduled here yet.',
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
                     itemCount: games.length,
                     itemBuilder: (context, index) => Padding(
                       padding: const EdgeInsets.only(bottom: 16),
                       child: GameCard(
                         game: games[index],
                         onTap: () {
                           context.pop();
                           context.push('/game/${games[index].id}');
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
}
