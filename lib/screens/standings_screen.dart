import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/cubits/standings_cubit.dart';
import 'package:final_whistle_app/models/league.dart';
import 'package:final_whistle_app/models/standing_row.dart';
import 'package:final_whistle_app/widgets/crest_avatar.dart';
import 'package:final_whistle_app/widgets/league_tiles.dart';
import 'package:final_whistle_app/widgets/section_view.dart';
import 'package:final_whistle_app/widgets/standings_table.dart';
import 'package:final_whistle_app/widgets/zone_legend.dart';

/// League tables; horizontal pills at the top switch between leagues.
class StandingsScreen extends StatelessWidget {
  const StandingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StandingsCubit, StandingsState>(
      builder: (context, state) {
        final cubit = context.read<StandingsCubit>();
        final League league = state.selected;
        return Column(
          children: [
            const SizedBox(height: 4),
            LeagueTiles(
              leagues: standingsLeagues,
              selected: league,
              onSelected: cubit.select,
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => cubit.load(force: true),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: [
                    SectionView<List<StandingRow>>(
                      section: state.current,
                      onRetry: () => cubit.load(force: true),
                      emptyText: 'No standings available',
                      isEmpty: (rows) => rows.isEmpty,
                      builder: (rows) {
                        final zones = [for (final r in rows) r.zoneIn(league)];
                        final int maxPlayed = rows.fold<int>(
                          0,
                          (m, r) => r.played > m ? r.played : m,
                        );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _LeagueBanner(
                              league: league,
                              matchweek: maxPlayed,
                            ),
                            const SizedBox(height: 12),
                            StandingsTable(rows: rows, league: league),
                            const SizedBox(height: 12),
                            ZoneLegend(zones: zones),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LeagueBanner extends StatelessWidget {
  const _LeagueBanner({required this.league, required this.matchweek});

  final League league;
  final int matchweek;

  @override
  Widget build(BuildContext context) {
    final String sub = matchweek > 0
        ? '${league.country} • Matchweek $matchweek'
        : league.country;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.palette.border),
      ),
      child: Row(
        children: [
          CrestAvatar(url: league.logo, size: 38, padding: 6, dark: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  league.name,
                  style: context.ts(15.5, weight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: context.ts(12, color: context.palette.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
