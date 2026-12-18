import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:final_whistle_app/core/network/dio_helper.dart';
import 'package:final_whistle_app/core/router/app_router.dart';
import 'package:final_whistle_app/core/theme/app_theme.dart';
import 'package:final_whistle_app/cubits/fixtures_cubit.dart';
import 'package:final_whistle_app/cubits/settings_cubit.dart';
import 'package:final_whistle_app/cubits/standings_cubit.dart';
import 'package:final_whistle_app/services/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DioHelper.init();
  final storage = await LocalStorage.create();
  runApp(MyApp(storage: storage));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.storage});

  final LocalStorage storage;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final SettingsCubit _settings = SettingsCubit(widget.storage);
  late final GoRouter _router = buildRouter(_settings);

  @override
  void dispose() {
    _router.dispose();
    _settings.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _settings),
        // Created the first time the Fixtures / Standings tabs read them.
        BlocProvider(create: (_) => FixturesCubit()),
        BlocProvider(create: (_) => StandingsCubit(storage: widget.storage)),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (a, b) => a.themeMode != b.themeMode,
        builder: (context, settings) => MaterialApp.router(
          title: 'The Final Whistle',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          routerConfig: _router,
        ),
      ),
    );
  }
}
