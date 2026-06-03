// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_root_safe_area.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Root safe-area wrapper for routes.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';

/// Wraps each app route respecting [MediaQuery.viewPadding].
class AppRootSafeArea extends StatelessWidget {
  final Widget? child;

  const AppRootSafeArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (child == null) return const SizedBox.shrink();

    return SafeArea(
      minimum: EdgeInsets.zero,
      child: child!,
    );
  }
}

/// [Scaffold] body with safe area; use when global builder does not apply.
class AppSafeBody extends StatelessWidget {
  final Widget child;
  final bool top;
  final EdgeInsets? padding;

  const AppSafeBody({
    super.key,
    required this.child,
    this.top = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = SafeArea(top: top, child: child);
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    return content;
  }
}

/// Standard [Scaffold]: respects phone navigation and keyboard.
class AppScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;

  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: AppSafeBody(
        top: appBar == null,
        child: body,
      ),
    );
  }
}
