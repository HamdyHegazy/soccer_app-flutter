import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:final_whistle_app/cubits/match_details_cubit.dart';
import 'package:final_whistle_app/cubits/settings_cubit.dart';
import 'package:final_whistle_app/widgets/details/details_tabs.dart';
import 'package:final_whistle_app/widgets/details/events_tab.dart';
import 'package:final_whistle_app/widgets/details/lineups_tab.dart';
import 'package:final_whistle_app/widgets/details/match_header.dart';
import 'package:final_whistle_app/widgets/details/stats_tab.dart';

/// One match: header with the score, and the Overview / Statistics / Lineups
/// tabs. Needs a [MatchDetailsCubit] above it (provided by the router).
class MatchDetailsScreen extends StatefulWidget {
  const MatchDetailsScreen({super.key});

  @override
  State<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends State<MatchDetailsScreen> {
  int _tab = 0;

  void _selectTab(int index) {
    setState(() => _tab = index);
    final cubit = context.read<MatchDetailsCubit>();
    if (index == 1) cubit.loadStats();
    if (index == 2) cubit.loadLineups();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MatchDetailsCubit>();
    final match = cubit.match;

    return Scaffold(
      body: BlocBuilder<MatchDetailsCubit, MatchDetailsState>(
        builder: (context, state) {
          return Column(
            children: [
              BlocBuilder<SettingsCubit, SettingsState>(
                buildWhen: (a, b) => a.favoriteLeagues != b.favoriteLeagues,
                builder: (context, settings) {
                  final code = match.league?.code;
                  return MatchHeader(
                    match: match,
                    goals: state.goals.data ?? const [],
                    isFavorite: settings.favoriteLeagues.contains(code),
                    onBack: () => context.pop(),
                    onToggleFavorite: () {
                      if (code != null) {
                        context.read<SettingsCubit>().toggleFavorite(code);
                      }
                    },
                  );
                },
              ),
              DetailsTabs(index: _tab, onChanged: _selectTab),
              Expanded(
                child: switch (_tab) {
                  1 => StatsTab(
                      match: match,
                      stats: state.stats,
                      onRetry: () => cubit.loadStats(force: true),
                    ),
                  2 => LineupsTab(
                      match: match,
                      lineups: state.lineups,
                      onRetry: () => cubit.loadLineups(force: true),
                    ),
                  _ => EventsTab(
                      match: match,
                      goals: state.goals,
                      onRetry: cubit.loadGoals,
                    ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
