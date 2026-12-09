part of "widgets.dart";

/// Material 3 window size classes, keyed off the window's *width* in logical
/// pixels.
///
/// Width — not the device's shortest side — is what decides a layout. A
/// half-width tablet window has a phone's width and wants a phone's layout,
/// whichever device it runs on, so multitasking, Stage Manager, Android
/// free-form and a resized desktop window all fall out of this one rule
/// without ever detecting the mode itself.
enum WindowSize {
  /// `< 600` — phones, and any window narrowed to phone width.
  compact,

  /// `600 – 839` — small tablets, half-screen tablet windows.
  medium,

  /// `840 – 1199` — tablets.
  expanded,

  /// `>= 1200` — large tablets, desktop, web.
  large;

  bool get isAtLeastMedium => index >= WindowSize.medium.index;

  bool get isAtLeastExpanded => index >= WindowSize.expanded.index;
}

/// Thresholds for [WindowSize], in raw logical pixels.
///
/// Deliberately *not* in `AppConstant`: breakpoints describe the window being
/// measured, so they must never be scaled by `flutter_screenutil` (`.w` /
/// `.h`). Scaling the ruler you measure with makes the measurement circular.
abstract final class WindowSizeBreakpoint {
  /// Lower bound of [WindowSize.medium].
  static const double medium = 600;

  /// Lower bound of [WindowSize.expanded].
  static const double expanded = 840;

  /// Lower bound of [WindowSize.large].
  static const double large = 1200;

  /// Below this height a window is phone-in-landscape shaped: wide, but with
  /// too little vertical room for a tablet layout. M3 calls this the compact
  /// *height* class, and it is the reason width alone cannot decide — a
  /// 956x440 phone in landscape is [WindowSize.expanded] by width.
  static const double compactHeight = 480;
}
