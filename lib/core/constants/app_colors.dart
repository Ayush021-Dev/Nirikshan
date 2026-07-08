import 'package:flutter/material.dart';

/// Restrained, high-contrast institutional palette.
///
/// Default direction: deep navy accent (like an official seal/uniform tone)
/// on a neutral off-white/charcoal base. A deep-green alternate is included
/// below, commented out — swap it in if you'd rather go that direction.
/// Please confirm one of these two (or propose your own hex) before I build
/// out full screens, since the PRD calls this out as a firm requirement.
class AppColors {
  AppColors._();

  // ---- Primary institutional accent ----------------------------------
  static const Color primary = Color(0xFF1B2A4A); // deep navy
  static const Color primaryDark = Color(0xFF10192F);
  static const Color primaryLight = Color(0xFF3A4B73);

  // Alternate direction — deep green (uncomment to use instead of navy,
  // and update `primary`/`primaryDark`/`primaryLight` above accordingly):
  // static const Color primary = Color(0xFF1F3D2B);
  // static const Color primaryDark = Color(0xFF13251A);
  // static const Color primaryLight = Color(0xFF3F6349);

  // ---- Neutral base ----------------------------------------------------
  static const Color background = Color(0xFFF6F5F1); // off-white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFEDEBE4);
  static const Color charcoal = Color(0xFF2A2A28); // primary text
  static const Color charcoalMuted = Color(0xFF5B5B57); // secondary text
  static const Color divider = Color(0xFFD8D6CD);

  // ---- Functional status colors — used sparingly, only where the color ----
  // ---- itself carries real meaning (never decorative) ------------------
  static const Color statusPending = Color(0xFFB8860B); // amber, muted
  static const Color statusApproved = Color(0xFF2E6B3E); // green
  static const Color statusRejected = Color(0xFFA23B3B); // red, muted
  static const Color statusAlert = Color(0xFFA23B3B); // sos / breach
  static const Color statusOnDuty = Color(0xFF2E6B3E);
  static const Color statusOffDuty = Color(0xFF5B5B57);
  static const Color statusEmergency = Color(0xFF8C1F1F);

  // Compliance indicator — deliberately calm, never framed as fault
  static const Color complianceInside = Color(0xFF2E6B3E);
  static const Color complianceOutside = Color(0xFFB8860B);

  // ---- On-color text -----------------------------------------------------
  static const Color onPrimary = Color(0xFFF6F5F1);
  static const Color onStatus = Color(0xFFFFFFFF);
}