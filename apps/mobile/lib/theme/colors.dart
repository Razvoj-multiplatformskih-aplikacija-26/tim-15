import 'package:flutter/material.dart';
import 'package:scoreboard_shared/scoreboard_shared.dart';

abstract final class AppColorSchemes {
  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(DesignTokens.primaryLight),
    onPrimary: Color(DesignTokens.onPrimaryLight),
    primaryContainer: Color(DesignTokens.primaryContainerLight),
    onPrimaryContainer: Color(DesignTokens.onPrimaryContainerLight),
    secondary: Color(DesignTokens.secondaryLight),
    onSecondary: Color(DesignTokens.onSecondaryLight),
    secondaryContainer: Color(DesignTokens.secondaryContainerLight),
    onSecondaryContainer: Color(DesignTokens.onSecondaryContainerLight),
    tertiary: Color(DesignTokens.tertiaryLight),
    onTertiary: Color(DesignTokens.onTertiaryLight),
    tertiaryContainer: Color(DesignTokens.tertiaryContainerLight),
    onTertiaryContainer: Color(DesignTokens.onTertiaryContainerLight),
    error: Color(DesignTokens.errorLight),
    onError: Color(DesignTokens.onErrorLight),
    errorContainer: Color(DesignTokens.errorContainerLight),
    onErrorContainer: Color(DesignTokens.onErrorContainerLight),
    surface: Color(DesignTokens.surfaceLight),
    onSurface: Color(DesignTokens.onSurfaceLight),
    surfaceDim: Color(DesignTokens.surfaceDimLight),
    surfaceBright: Color(DesignTokens.surfaceBrightLight),
    surfaceContainerLowest: Color(DesignTokens.surfaceContainerLowestLight),
    surfaceContainerLow: Color(DesignTokens.surfaceContainerLowLight),
    surfaceContainer: Color(DesignTokens.surfaceContainerLight),
    surfaceContainerHigh: Color(DesignTokens.surfaceContainerHighLight),
    surfaceContainerHighest: Color(DesignTokens.surfaceContainerHighestLight),
    onSurfaceVariant: Color(DesignTokens.onSurfaceVariantLight),
    outline: Color(DesignTokens.outlineLight),
    outlineVariant: Color(DesignTokens.outlineVariantLight),
    inverseSurface: Color(DesignTokens.inverseSurfaceLight),
    onInverseSurface: Color(DesignTokens.onInverseSurfaceLight),
    inversePrimary: Color(DesignTokens.inversePrimaryLight),
    shadow: Color(DesignTokens.shadowLight),
    scrim: Color(DesignTokens.scrimLight),
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(DesignTokens.primaryDark),
    onPrimary: Color(DesignTokens.onPrimaryDark),
    primaryContainer: Color(DesignTokens.primaryContainerDark),
    onPrimaryContainer: Color(DesignTokens.onPrimaryContainerDark),
    secondary: Color(DesignTokens.secondaryDark),
    onSecondary: Color(DesignTokens.onSecondaryDark),
    secondaryContainer: Color(DesignTokens.secondaryContainerDark),
    onSecondaryContainer: Color(DesignTokens.onSecondaryContainerDark),
    tertiary: Color(DesignTokens.tertiaryDark),
    onTertiary: Color(DesignTokens.onTertiaryDark),
    tertiaryContainer: Color(DesignTokens.tertiaryContainerDark),
    onTertiaryContainer: Color(DesignTokens.onTertiaryContainerDark),
    error: Color(DesignTokens.errorDark),
    onError: Color(DesignTokens.onErrorDark),
    errorContainer: Color(DesignTokens.errorContainerDark),
    onErrorContainer: Color(DesignTokens.onErrorContainerDark),
    surface: Color(DesignTokens.surfaceDark),
    onSurface: Color(DesignTokens.onSurfaceDark),
    surfaceDim: Color(DesignTokens.surfaceDimDark),
    surfaceBright: Color(DesignTokens.surfaceBrightDark),
    surfaceContainerLowest: Color(DesignTokens.surfaceContainerLowestDark),
    surfaceContainerLow: Color(DesignTokens.surfaceContainerLowDark),
    surfaceContainer: Color(DesignTokens.surfaceContainerDark),
    surfaceContainerHigh: Color(DesignTokens.surfaceContainerHighDark),
    surfaceContainerHighest:
        Color(DesignTokens.surfaceContainerHighestDark),
    onSurfaceVariant: Color(DesignTokens.onSurfaceVariantDark),
    outline: Color(DesignTokens.outlineDark),
    outlineVariant: Color(DesignTokens.outlineVariantDark),
    inverseSurface: Color(DesignTokens.inverseSurfaceDark),
    onInverseSurface: Color(DesignTokens.onInverseSurfaceDark),
    inversePrimary: Color(DesignTokens.inversePrimaryDark),
    shadow: Color(DesignTokens.shadowDark),
    scrim: Color(DesignTokens.scrimDark),
  );
}

@immutable
class EntryStatusColors extends ThemeExtension<EntryStatusColors> {
  const EntryStatusColors({
    required this.pending,
    required this.onPending,
    required this.approved,
    required this.onApproved,
    required this.rejected,
    required this.onRejected,
    required this.archived,
    required this.onArchived,
  });

  final Color pending;
  final Color onPending;
  final Color approved;
  final Color onApproved;
  final Color rejected;
  final Color onRejected;
  final Color archived;
  final Color onArchived;

  static const light = EntryStatusColors(
    pending: Color(DesignTokens.pendingLight),
    onPending: Color(DesignTokens.onPendingLight),
    approved: Color(DesignTokens.approvedLight),
    onApproved: Color(DesignTokens.onApprovedLight),
    rejected: Color(DesignTokens.rejectedLight),
    onRejected: Color(DesignTokens.onRejectedLight),
    archived: Color(DesignTokens.archivedLight),
    onArchived: Color(DesignTokens.onArchivedLight),
  );

  static const dark = EntryStatusColors(
    pending: Color(DesignTokens.pendingDark),
    onPending: Color(DesignTokens.onPendingDark),
    approved: Color(DesignTokens.approvedDark),
    onApproved: Color(DesignTokens.onApprovedDark),
    rejected: Color(DesignTokens.rejectedDark),
    onRejected: Color(DesignTokens.onRejectedDark),
    archived: Color(DesignTokens.archivedDark),
    onArchived: Color(DesignTokens.onArchivedDark),
  );

  @override
  EntryStatusColors copyWith({
    Color? pending,
    Color? onPending,
    Color? approved,
    Color? onApproved,
    Color? rejected,
    Color? onRejected,
    Color? archived,
    Color? onArchived,
  }) {
    return EntryStatusColors(
      pending: pending ?? this.pending,
      onPending: onPending ?? this.onPending,
      approved: approved ?? this.approved,
      onApproved: onApproved ?? this.onApproved,
      rejected: rejected ?? this.rejected,
      onRejected: onRejected ?? this.onRejected,
      archived: archived ?? this.archived,
      onArchived: onArchived ?? this.onArchived,
    );
  }

  @override
  EntryStatusColors lerp(EntryStatusColors? other, double t) {
    if (other == null) return this;
    return EntryStatusColors(
      pending: Color.lerp(pending, other.pending, t)!,
      onPending: Color.lerp(onPending, other.onPending, t)!,
      approved: Color.lerp(approved, other.approved, t)!,
      onApproved: Color.lerp(onApproved, other.onApproved, t)!,
      rejected: Color.lerp(rejected, other.rejected, t)!,
      onRejected: Color.lerp(onRejected, other.onRejected, t)!,
      archived: Color.lerp(archived, other.archived, t)!,
      onArchived: Color.lerp(onArchived, other.onArchived, t)!,
    );
  }
}

extension EntryStatusColorsX on ThemeData {
  EntryStatusColors get statusColors => extension<EntryStatusColors>() ?? EntryStatusColors.light;
}
