import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/game_palette.dart';
import '../../services/dice_service.dart';
import '../../state/providers/dark_mode_provider.dart';
import '../../state/providers/session_provider.dart';
import '../widgets/game_background.dart';
import '../widgets/ludo_logo.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _name;
  Map<int, int>? _fairness;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: ref.read(sessionProvider).playerName);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const LudoLogo(size: 40),
                      const SizedBox(height: 8),
                      Text(
                        AppInfo.name,
                        textAlign: TextAlign.center,
                        style: AppFonts.uiStyle(size: 18, color: Colors.white),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _name,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Player name',
                          labelStyle: const TextStyle(
                            color: AppColors.textMuted,
                          ),
                          filled: true,
                          fillColor: GamePalette.of(context).card,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onChanged: ref
                            .read(sessionProvider.notifier)
                            .setPlayerName,
                      ),
                      const SizedBox(height: 16),
                      const _DarkModeTile(),
                      if (kDebugMode) ...[
                        const SizedBox(height: 24),
                        GoldButton(
                          label: 'Dice fairness sample (120k)',
                          onPressed: () {
                            const dice = SecureDiceService();
                            final counts = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0};
                            for (var i = 0; i < 120000; i++) {
                              final value = dice.secureRoll();
                              counts[value] = counts[value]! + 1;
                            }
                            setState(() => _fairness = counts);
                          },
                        ),
                      ],
                      if (_fairness != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            _fairness!.entries
                                .map((e) => '${e.key}: ${e.value}')
                                .join('   '),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GoldButton(
                label: 'Done',
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _DarkModeTile extends ConsumerWidget {
  const _DarkModeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = GamePalette.of(context);
    return Material(
      color: palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.panelBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        value: ref.watch(darkModeProvider),
        onChanged: ref.read(darkModeProvider.notifier).set,
        activeThumbColor: Colors.white,
        activeTrackColor: AppColors.goldDeep,
        secondary: const Icon(Icons.dark_mode_rounded, color: AppColors.gold),
        title: Text(
          'Dark mode',
          style: AppFonts.uiStyle(size: 16, color: Colors.white),
        ),
      ),
    );
  }
}
