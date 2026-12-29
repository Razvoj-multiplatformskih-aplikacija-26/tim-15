
abstract final class DesignTokens {

  static const radiusCard = 16.0;
  static const radiusControl = 14.0;
  static const radiusDialog = 20.0;
  static const radiusSnack = 12.0;
  static const minTouchTarget = 48.0;
  static const minButtonSize = 64.0;
  static const minButtonHeight = 52.0;

  static const primaryLight = 0xFF6C3FEF;
  static const onPrimaryLight = 0xFFFFFFFF;
  static const primaryContainerLight = 0xFFE8DEFF;
  static const onPrimaryContainerLight = 0xFF1D0060;
  static const secondaryLight = 0xFF00A896;
  static const onSecondaryLight = 0xFFFFFFFF;
  static const secondaryContainerLight = 0xFFD0F4F0;
  static const onSecondaryContainerLight = 0xFF00201C;
  static const tertiaryLight = 0xFFFF7A00;
  static const onTertiaryLight = 0xFFFFFFFF;
  static const tertiaryContainerLight = 0xFFFFE0CC;
  static const onTertiaryContainerLight = 0xFF4A2200;
  static const errorLight = 0xFFB3261E;
  static const onErrorLight = 0xFFFFFFFF;
  static const errorContainerLight = 0xFFF9DEDC;
  static const onErrorContainerLight = 0xFF410E0B;
  static const surfaceLight = 0xFFF8F7FC;
  static const onSurfaceLight = 0xFF1C1B1F;
  static const surfaceDimLight = 0xFFDAD9E0;
  static const surfaceBrightLight = 0xFFFFFFFF;
  static const surfaceContainerLowestLight = 0xFFFFFFFF;
  static const surfaceContainerLowLight = 0xFFF2F1F9;
  static const surfaceContainerLight = 0xFFECEBF4;
  static const surfaceContainerHighLight = 0xFFE6E5EE;
  static const surfaceContainerHighestLight = 0xFFDAD9E0;
  static const onSurfaceVariantLight = 0xFF49454F;
  static const outlineLight = 0xFF79747E;
  static const outlineVariantLight = 0xFFCAC4D0;
  static const inverseSurfaceLight = 0xFF313033;
  static const onInverseSurfaceLight = 0xFFF4EFF4;
  static const inversePrimaryLight = 0xFFCFBCFF;
  static const shadowLight = 0xFF000000;
  static const scrimLight = 0xFF000000;

  static const primaryDark = 0xFFCFBCFF;
  static const onPrimaryDark = 0xFF321179;
  static const primaryContainerDark = 0xFF4F378B;
  static const onPrimaryContainerDark = 0xFFE8DEFF;
  static const secondaryDark = 0xFF7EE0D6;
  static const onSecondaryDark = 0xFF003731;
  static const secondaryContainerDark = 0xFF005048;
  static const onSecondaryContainerDark = 0xFFD0F4F0;
  static const tertiaryDark = 0xFFFFB77C;
  static const onTertiaryDark = 0xFF4A2200;
  static const tertiaryContainerDark = 0xFF6B3300;
  static const onTertiaryContainerDark = 0xFFFFE0CC;
  static const errorDark = 0xFFF2B8B5;
  static const onErrorDark = 0xFF601410;
  static const errorContainerDark = 0xFF8C1D18;
  static const onErrorContainerDark = 0xFFFFB4AB;
  static const surfaceDark = 0xFF141218;
  static const onSurfaceDark = 0xFFE6E1E5;
  static const surfaceDimDark = 0xFF141218;
  static const surfaceBrightDark = 0xFF3B383E;
  static const surfaceContainerLowestDark = 0xFF0F0D13;
  static const surfaceContainerLowDark = 0xFF1C1B20;
  static const surfaceContainerDark = 0xFF211F26;
  static const surfaceContainerHighDark = 0xFF2B292F;
  static const surfaceContainerHighestDark = 0xFF36343B;
  static const onSurfaceVariantDark = 0xFFCAC4D0;
  static const outlineDark = 0xFF938F99;
  static const outlineVariantDark = 0xFF49454F;
  static const inverseSurfaceDark = 0xFFE6E1E5;
  static const onInverseSurfaceDark = 0xFF313033;
  static const inversePrimaryDark = 0xFF6C3FEF;
  static const shadowDark = 0xFF000000;
  static const scrimDark = 0xFF000000;

  static const pendingLight = 0xFFFFF0C2;
  static const onPendingLight = 0xFF6D5000;
  static const approvedLight = 0xFFD0F4E0;
  static const onApprovedLight = 0xFF00522A;
  static const rejectedLight = 0xFFFFDAD6;
  static const onRejectedLight = 0xFF93000A;
  static const archivedLight = 0xFFE8E7EC;
  static const onArchivedLight = 0xFF49454F;

  static const pendingDark = 0xFF5C4700;
  static const onPendingDark = 0xFFFFE08F;
  static const approvedDark = 0xFF00522A;
  static const onApprovedDark = 0xFFA0F0C0;
  static const rejectedDark = 0xFF93000A;
  static const onRejectedDark = 0xFFFFB4AB;
  static const archivedDark = 0xFF36343B;
  static const onArchivedDark = 0xFFCAC4D0;

  static String cssColor(int argb) =>
      '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

typedef Palette = Map<String, int>;
