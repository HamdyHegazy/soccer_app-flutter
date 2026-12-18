import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:final_whistle_app/cubits/fixtures_cubit.dart';
import 'package:final_whistle_app/cubits/settings_cubit.dart';
import 'package:final_whistle_app/models/league_group.dart';
import 'package:final_whistle_app/widgets/day_selector.dart';
import 'package:final_whistle_app/widgets/league_section.dart';
import 'package:final_whistle_app/widgets/state_message.dart';

/// Matches of the selected day, grouped by league.
class FixturesScreen extends StatelessWidget {
  const FixturesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FixturesCubit, FixturesState>(
      builder: (context, state) {
        final cubit = context.read<FixturesCubit>();
        return Column(
          children: [
            DateNavigator(
              date: state.date,
              onPrevious: cubit.previousDay,
              onNext: cubit.nextDay,
            ),
            Expanded(child: _Body(state: state)),
          ],
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state});

  final FixturesState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FixturesCubit>();

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.hasError) {
      return Center(
        child: StateMessage(
          text: state.error ?? 'Could not load matches.',
          icon: Icons.wifi_off_rounded,
          onRetry: () => cubit.loadDay(force: true),
        ),
      );
    }
    if (state.isEmpty) {
      return const Center(child: StateMessage(text: 'No matches for this day'));
    }

    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (a, b) => a.favoriteLeagues != b.favoriteLeagues,
      builder: (context, settings) {
        final groups =
            LeagueGroup.from(state.matches, settings.favoriteLeagues);
        return RefreshIndicator(
          onRefresh: cubit.refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            itemCount: groups.length,
            separatorBuilder: (context, index) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final group = groups[index];
              return LeagueSection(
                group: group,
                isFavorite: settings.favoriteLeagues.contains(group.code),
                onToggleFavorite: () =>
                    context.read<SettingsCubit>().toggleFavorite(group.code!),
                onMatchTap: (match) =>
                    context.push('/match/${match.id}', extra: match),
              );
            },
          ),
        );
      },
    );
  }
}
