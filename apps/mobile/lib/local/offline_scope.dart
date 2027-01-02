import 'package:flutter/material.dart';

import 'offline_repository.dart';


class OfflineScope extends InheritedWidget {
  const OfflineScope({
    super.key,
    required this.offline,
    required super.child,
  });

  final OfflineRepository offline;

  static OfflineRepository? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<OfflineScope>()
      ?.offline;

  @override
  bool updateShouldNotify(OfflineScope oldWidget) =>
      oldWidget.offline != offline;
}
