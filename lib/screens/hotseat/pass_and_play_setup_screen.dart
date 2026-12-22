import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants.dart';
import '../../core/game_palette.dart';
import '../../domain/models/player_color.dart';
import '../../game/tokens/pawn_painter.dart';
import '../../state/providers/session_provider.dart';
import '../widgets/game_background.dart';
import '../widgets/ludo_logo.dart';

const _ink = Color(0xFF071440);

class PassAndPlaySetupScreen extends ConsumerStatefulWidget {
  const PassAndPlaySetupScreen({super.key});

  @override
  ConsumerState<PassAndPlaySetupScreen> createState() =>
      _PassAndPlaySetupScreenState();
}

class _PassAndPlaySetupScreenState
    extends ConsumerState<PassAndPlaySetupScreen> {
  var _count = BoardConstants.minPlayers;
  var _starting = false;
  final _names = List.generate(
    BoardConstants.maxPlayers,
    (i) => TextEditingController(text: 'Player ${i + 1}'),
  );
  final _focusNodes = List.generate(
    BoardConstants.maxPlayers,
    (_) => FocusNode(),
  );

  @override
  void dispose() {
    for (final controller in _names) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _editName(int i) {
    _names[i].selection = TextSelection(
      baseOffset: 0,
      extentOffset: _names[i].text.length,
    );
    _focusNodes[i].requestFocus();
  }

  Future<void> _start() async {
    if (_starting) {
      return;
    }
    _starting = true;
    try {
      await ref
          .read(sessionProvider.notifier)
          .startPassAndPlay(
            playerCount: _count,
            names: _names.take(_count).map((c) => c.text).toList(),
          );
      if (mounted) {
        await Navigator.pushNamed(context, '/game');
      }
    } finally {
      _starting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final compact = media.size.height - media.padding.vertical < 720;
    // The footer steps aside while typing, leaving the room to the fields.
    final typing = media.viewInsets.bottom > 0;
    final colors = BoardConstants.seatColors(_count);
    return GameBackground(
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  children: [
                    SizedBox(height: compact ? 4 : 12),
                    LudoLogo(size: compact ? 40 : 58),
                    SizedBox(height: compact ? 4 : 10),
                    _Tagline(compact: compact),
                    SizedBox(height: compact ? 6 : 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.group_rounded,
                          color: AppColors.yellow,
                          size: 26,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Players',
                          style: AppFonts.uiStyle(
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 6 : 10),
                    Row(
                      children: [
                        for (
                          var n = BoardConstants.minPlayers;
                          n <= BoardConstants.maxPlayers;
                          n++
                        ) ...[
                          if (n > BoardConstants.minPlayers)
                            const SizedBox(width: 8),
                          Expanded(
                            child: _PlayerCountChip(
                              count: n,
                              height: compact ? 42 : 52,
                              selected: _count == n,
                              onTap: () => setState(() => _count = n),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: compact ? 8 : 12),
                    for (var i = 0; i < _count; i++)
                      Padding(
                        padding: EdgeInsets.only(bottom: compact ? 4 : 8),
                        child: _PlayerNameField(
                          color: colors[i],
                          hint: 'Player ${i + 1}',
                          height: compact ? 52 : 62,
                          controller: _names[i],
                          focusNode: _focusNodes[i],
                          isLast: i == _count - 1,
                          onEdit: () => _editName(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!typing)
              Padding(
                padding: EdgeInsets.fromLTRB(22, 6, 22, compact ? 4 : 14),
                child: Column(
                  children: [
                    _StartButton(height: compact ? 52 : 64, onTap: _start),
                    SizedBox(height: compact ? 8 : 14),
                    _BackButton(onTap: () => Navigator.pop(context)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Subtitle flanked by little yellow "ta-da" strokes.
class _Tagline extends StatelessWidget {
  const _Tagline({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    const rays = CustomPaint(size: Size(16, 28), painter: _RaysPainter());
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        rays,
        const SizedBox(width: 14),
        Flexible(
          child: Text(
            'Pass the phone each turn.\nNo Wi-Fi needed.',
            textAlign: TextAlign.center,
            style: AppFonts.uiStyle(
              size: compact ? 13 : 15,
              weight: 700,
              height: 1.35,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Transform.flip(flipX: true, child: rays),
      ],
    );
  }
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.yellow
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;
    canvas.drawLine(Offset(w * 0.4, h * 0.05), Offset(w, h * 0.24), paint);
    canvas.drawLine(Offset(0, h * 0.5), Offset(w * 0.75, h * 0.54), paint);
    canvas.drawLine(Offset(w * 0.45, h * 0.98), Offset(w, h * 0.8), paint);
  }

  @override
  bool shouldRepaint(covariant _RaysPainter oldDelegate) => false;
}

/// Pill with a thick bottom lip: glossy gold, or navy with a blue rim.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.height,
    required this.gold,
    required this.onTap,
    required this.child,
  });

  final double height;
  final bool gold;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.of(context);
    final radius = BorderRadius.circular(height / 2);
    final lip = gold ? height * 0.09 : 2.0;
    return Container(
      height: height,
      padding: EdgeInsets.only(bottom: lip),
      decoration: BoxDecoration(
        color: gold ? const Color(0xFFF08A00) : palette.fieldLip,
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D000B33),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: gold
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFE93B),
                      Color(0xFFFFD21A),
                      Color(0xFFFFB800),
                    ],
                  )
                : palette.fieldGradient,
            border: Border.all(
              color: gold ? const Color(0xFFFFEE8A) : palette.fieldBorder,
              width: 2,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _PlayerCountChip extends StatelessWidget {
  const _PlayerCountChip({
    required this.count,
    required this.height,
    required this.selected,
    required this.onTap,
  });

  final int count;
  final double height;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: _Pill(
        height: height,
        gold: selected,
        onTap: onTap,
        child: Text(
          '$count',
          style: AppFonts.uiStyle(
            size: 22,
            weight: 900,
            color: selected ? _ink : Colors.white,
          ),
        ),
      ),
    );
  }
}

/// Name input framed in the seat's colour, with its pawn on the left and the
/// colour's name on a tab straddling the top edge.
class _PlayerNameField extends StatelessWidget {
  const _PlayerNameField({
    required this.color,
    required this.hint,
    required this.height,
    required this.controller,
    required this.focusNode,
    required this.isLast,
    required this.onEdit,
  });

  final PlayerColor color;
  final String hint;
  final double height;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isLast;
  final VoidCallback onEdit;

  static const _tabOverhang = 6.0;
  static const _pawnWidth = 62.0;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.of(context);
    final seat = AppColors.of(color);
    final radius = BorderRadius.circular(18);
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: _tabOverhang),
          child: ListenableBuilder(
            listenable: focusNode,
            builder: (context, child) => AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: height,
              decoration: BoxDecoration(
                gradient: palette.fieldGradient,
                borderRadius: radius,
                border: Border.all(color: seat, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: focusNode.hasFocus
                        ? seat.withValues(alpha: 0.55)
                        : const Color(0x4D000B33),
                    blurRadius: focusNode.hasFocus ? 12 : 6,
                    offset: Offset(0, focusNode.hasFocus ? 0 : 3),
                  ),
                ],
              ),
              child: child,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onEdit,
                  behavior: HitTestBehavior.opaque,
                  child: SizedBox(
                    width: _pawnWidth,
                    child: Center(
                      child: SizedBox(
                        height: height * 0.76,
                        child: AspectRatio(
                          aspectRatio: PawnPainter.aspectRatio,
                          child: CustomPaint(painter: PawnPainter(color)),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: isLast
                        ? TextInputAction.done
                        : TextInputAction.next,
                    cursorColor: seat,
                    style: AppFonts.uiStyle(size: 18, color: Colors.white),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      // Fills the row so all of it is tappable; the text sits
                      // slightly low to clear the colour tab.
                      contentPadding: EdgeInsets.fromLTRB(
                        12,
                        height / 2 - 9,
                        8,
                        height / 2 - 21,
                      ),
                      hintText: hint,
                      hintStyle: AppFonts.uiStyle(
                        size: 18,
                        color: Colors.white38,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  tooltip: 'Edit ${color.displayName} name',
                  icon: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: palette.control,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: palette.controlBorder),
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
          ),
        ),
        Positioned(
          left: _pawnWidth + 4,
          top: 0,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: seat,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                color.displayName,
                style: AppFonts.uiStyle(size: 12.5, color: _ink),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.height, required this.onTap});

  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: _Pill(
        height: height,
        gold: true,
        onTap: onTap,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              const Icon(Icons.play_arrow_rounded, color: _ink, size: 42),
              const SizedBox(width: 6),
              Text(
                'START GAME',
                style: AppFonts.uiStyle(size: 25, weight: 900, color: _ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = GamePalette.of(context);
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: palette.fieldBottom.withValues(alpha: 0.4),
        side: BorderSide(color: palette.fieldBorder, width: 2),
        shape: const StadiumBorder(),
        minimumSize: const Size(120, 42),
      ),
      icon: const Icon(Icons.arrow_back_rounded, size: 20),
      label: Text(
        'Back',
        style: AppFonts.uiStyle(size: 15, color: Colors.white),
      ),
    );
  }
}
