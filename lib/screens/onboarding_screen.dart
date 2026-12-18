import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/cubits/settings_cubit.dart';
import 'package:final_whistle_app/models/league.dart';

/// First screen: asks for a name and (optionally) favourite leagues. The
/// router keeps users here until this form has been completed.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final Set<String> _favorites = {};

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Please enter your name';
    if (name.length < 2) return 'Name must be at least 2 characters';
    if (name.length > 20) return 'Name must be 20 characters or fewer';
    if (!RegExp(r'^[\p{L} ]+$', unicode: true).hasMatch(name)) {
      return 'Use letters and spaces only';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await context
        .read<SettingsCubit>()
        .completeOnboarding(_nameController.text.trim(), _favorites);
    if (!mounted) return;
    context.go('/fixtures');
  }

  void _toggle(String code) {
    setState(() {
      if (!_favorites.remove(code)) _favorites.add(code);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Icon(Icons.sports_soccer,
                    size: 56, color: context.colors.primary),
                const SizedBox(height: 16),
                Text('The Final Whistle',
                    style: context.ts(28, weight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  'Live scores, standings and match details.',
                  style: context.ts(14, color: context.palette.muted),
                ),
                const SizedBox(height: 32),
                Text('What should we call you?',
                    style: context.ts(15, weight: FontWeight.w600)),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  validator: _validateName,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(hintText: 'Your name'),
                ),
                const SizedBox(height: 28),
                Text('Favourite leagues (optional)',
                    style: context.ts(15, weight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  'They are shown first in Fixtures.',
                  style: context.ts(12, color: context.palette.muted),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 3.4,
                  children: [
                    for (final league in footballLeagues)
                      FilterChip(
                        label: Text(
                          league.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: _favorites.contains(league.code),
                        onSelected: (_) => _toggle(league.code),
                      ),
                  ],
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Get started'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
