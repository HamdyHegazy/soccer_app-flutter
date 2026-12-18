import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/cubits/settings_cubit.dart';
import 'package:final_whistle_app/cubits/standings_cubit.dart';
import 'package:final_whistle_app/widgets/app_bottom_nav.dart';
import 'package:final_whistle_app/widgets/app_header.dart';

/// Frame around the two main tabs: header, the current tab, bottom bar.
class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final bool isStandings = navigationShell.currentIndex == 1;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, settings) {
                return BlocBuilder<StandingsCubit, StandingsState>(
                  builder: (context, standingsState) {
                    final rows = standingsState.current.data;
                    final String season = (rows != null &&
                            rows.isNotEmpty &&
                            rows.first.season.isNotEmpty)
                        ? 'Season ${rows.first.season}'
                        : 'League tables';

                    final String fixturesSub = settings.userName.isEmpty
                        ? 'Live scores & stats'
                        : 'Live scores & stats • ${settings.userName}';

                    return AppHeader(
                      title: isStandings ? 'STANDINGS' : 'THE FINAL WHISTLE',
                      subtitle: isStandings ? season : fixturesSub,
                      showLogo: !isStandings,
                      actions: [
                        IconButton(
                          tooltip: 'Switch theme',
                          onPressed: context.read<SettingsCubit>().toggleTheme,
                          icon: Icon(
                            settings.themeMode == ThemeMode.dark
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                            size: 20,
                            color: context.palette.muted,
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            Expanded(child: navigationShell),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        index: navigationShell.currentIndex,
        onTap: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
