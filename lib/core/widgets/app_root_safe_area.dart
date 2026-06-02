// =============================================================================
// Evita que el contenido quede bajo notch, barra de estado o navegación.
// =============================================================================

import 'package:flutter/material.dart';

/// Envuelve cada ruta de la app respetando [MediaQuery.viewPadding].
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

/// Cuerpo de [Scaffold] con área segura; usar cuando no aplica el builder global.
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

/// [Scaffold] estándar: respeta navegación del teléfono y teclado.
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
