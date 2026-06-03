// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : app_colors.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Institutional OMEGA color palette (MPF §6 constants / §7.6.2).
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Level 0 — Main backgrounds (Base Surface)
  static const Color baseSurface = Color(0xFFFFFDFC);

  // Level 1 — Cards, drawer, disabled inputs (Surface)
  static const Color surface = Color(0xFFEBE1DF);

  // Interaction — Zebra rows, active selection (Subtle Warm)
  static const Color subtleWarm = Color(0xFFFAEFED);

  // Primary action — Save / Send / Confirm (Primary Coral)
  static const Color primaryCoral = Color(0xFFF28B66);

  // Informational — Table headers (Heading Sky)
  static const Color headingSky = Color(0xFF9ABBC9);

  // Badges — Neutral informational chips (Cloud Blue)
  static const Color cloudBlue = Color(0xFFD2ECF7);

  // Form borders — Normal/rest state (Border Sky)
  static const Color borderSky = Color(0xFFB2CFDB);

  // Success (Success Green)
  static const Color successGreen = Color(0xFF10B981);

  // Critical / error (Action Red)
  static const Color actionRed = Color(0xFFD77552);

  // Warning / temporary selection (Subtle Coral)
  static const Color warningOrange = Color(0xFFFFAE91);

  // Typography — H1 titles (Deep Navy)
  static const Color deepNavy = Color(0xFF233B54);

  // Secondary action — Back / Cancel (Heading Dark)
  static const Color headingDark = Color(0xFF517399);

  // Form labels (Steel Blue)
  static const Color steelBlue = Color(0xFF405A75);

  // Body text (Onyx Grey)
  static const Color onyxGrey = Color(0xFF303030);

  // Inactive menu items (Typographic level 2)
  static const Color neutralGrey = Color(0xFF595959);

  static const Color pureBlack = Color(0xFF000000);

  /// Text and icons on Primary Coral / Action Red buttons.
  static const Color onPrimary = baseSurface;

  /// Modal scrim (40% black per §7.1.3).
  static const Color scrim = Color(0x66000000);
}