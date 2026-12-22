import 'package:flutter/material.dart';

import 'constants.dart';

/// Surface colours that differ between the classic blue look and dark mode.
/// Seat colours, gold and the board itself are the same in both.
@immutable
class GamePalette extends ThemeExtension<GamePalette> {
  const GamePalette({
    required this.backdropInner,
    required this.backdropMid,
    required this.backdropOuter,
    required this.artOpacity,
    required this.panel,
    required this.panelBorder,
    required this.card,
    required this.fieldTop,
    required this.fieldBottom,
    required this.fieldBorder,
    required this.fieldLip,
    required this.control,
    required this.controlBorder,
    required this.rowTop,
    required this.rowBottom,
    required this.dialogTop,
    required this.dialogBottom,
    required this.dialogRim,
    required this.dialogTitle,
    required this.dialogText,
  });

  static const classic = GamePalette(
    backdropInner: Color(0xFF1D52B8),
    backdropMid: Color(0xFF133E94),
    backdropOuter: Color(0xFF0A2566),
    artOpacity: 1,
    panel: AppColors.navyPanel,
    panelBorder: AppColors.navyBorder,
    card: AppColors.card,
    fieldTop: Color(0xFF04134A),
    fieldBottom: Color(0xFF061C62),
    fieldBorder: Color(0xFF1C74F0),
    fieldLip: Color(0xFF0B3FA8),
    control: Color(0xFF0A3183),
    controlBorder: Color(0xFF104199),
    rowTop: Color(0xFF123274),
    rowBottom: Color(0xFF0C2558),
    dialogTop: Color(0xFFFFFDF8),
    dialogBottom: Color(0xFFF7EEDC),
    dialogRim: Color(0xFFFFF4D6),
    dialogTitle: Color(0xFF0E2A80),
    dialogText: Color(0xFF4A5670),
  );

  static const dark = GamePalette(
    backdropInner: Color(0xFF172036),
    backdropMid: Color(0xFF0E1423),
    backdropOuter: Color(0xFF070A12),
    artOpacity: 0.5,
    panel: Color(0xE6121929),
    panelBorder: Color(0xFF3A4A6B),
    card: Color(0xE61B2438),
    fieldTop: Color(0xFF0C111D),
    fieldBottom: Color(0xFF131A2A),
    fieldBorder: Color(0xFF3A4A6B),
    fieldLip: Color(0xFF242F47),
    control: Color(0xFF222C42),
    controlBorder: Color(0xFF33405C),
    rowTop: Color(0xFF1E273B),
    rowBottom: Color(0xFF161D2D),
    dialogTop: Color(0xFF20293D),
    dialogBottom: Color(0xFF151C2B),
    dialogRim: Color(0xFF3A4A6B),
    dialogTitle: AppColors.gold,
    dialogText: Color(0xFFC5CEDF),
  );

  /// Falls back to [classic] when the theme carries no palette.
  static GamePalette of(BuildContext context) =>
      Theme.of(context).extension<GamePalette>() ?? classic;

  final Color backdropInner;
  final Color backdropMid;
  final Color backdropOuter;

  /// Strength of the crown, stars and leaves behind every screen.
  final double artOpacity;

  final Color panel;
  final Color panelBorder;
  final Color card;

  /// Recessed inputs and unselected pills.
  final Color fieldTop;
  final Color fieldBottom;
  final Color fieldBorder;
  final Color fieldLip;

  /// Small icon buttons inside a field.
  final Color control;
  final Color controlBorder;

  /// Non-winning rows of the results table.
  final Color rowTop;
  final Color rowBottom;

  final Color dialogTop;
  final Color dialogBottom;
  final Color dialogRim;
  final Color dialogTitle;
  final Color dialogText;

  LinearGradient get fieldGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [fieldTop, fieldBottom],
  );

  /// The two looks are fixed, so there is nothing to override piecemeal.
  @override
  GamePalette copyWith() => this;

  @override
  GamePalette lerp(covariant GamePalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return GamePalette(
      backdropInner: mix(backdropInner, other.backdropInner),
      backdropMid: mix(backdropMid, other.backdropMid),
      backdropOuter: mix(backdropOuter, other.backdropOuter),
      artOpacity: artOpacity + (other.artOpacity - artOpacity) * t,
      panel: mix(panel, other.panel),
      panelBorder: mix(panelBorder, other.panelBorder),
      card: mix(card, other.card),
      fieldTop: mix(fieldTop, other.fieldTop),
      fieldBottom: mix(fieldBottom, other.fieldBottom),
      fieldBorder: mix(fieldBorder, other.fieldBorder),
      fieldLip: mix(fieldLip, other.fieldLip),
      control: mix(control, other.control),
      controlBorder: mix(controlBorder, other.controlBorder),
      rowTop: mix(rowTop, other.rowTop),
      rowBottom: mix(rowBottom, other.rowBottom),
      dialogTop: mix(dialogTop, other.dialogTop),
      dialogBottom: mix(dialogBottom, other.dialogBottom),
      dialogRim: mix(dialogRim, other.dialogRim),
      dialogTitle: mix(dialogTitle, other.dialogTitle),
      dialogText: mix(dialogText, other.dialogText),
    );
  }
}
