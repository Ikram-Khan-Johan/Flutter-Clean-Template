part of 'widgets.dart';

/// The layout a [Screen] resolved to for the current window.
enum ScreenLayout { mobilePortrait, mobileLandscape, tablet }

/// Base class for every routed screen, with one layout per form factor.
///
/// A subclass provides its cubits in [buildViewWrapper] and implements the
/// three `build*View` methods. Anything not overridden falls back toward the
/// portrait view (tablet → landscape → portrait).
///
/// The layout is chosen from the window's width and height (Material window
/// size classes) — never from the device type or the aspect ratio — so split
/// screen, Stage Manager and resizable windows all work without detecting
/// them.
abstract class Screen extends StatelessWidget {
  const Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return buildViewWrapper(child: Builder(builder: _buildForLayout));
  }

  /// Classifies a raw width in logical pixels. Pure, so it is unit-testable.
  static WindowSize windowSizeOf(double width) {
    if (width < WindowSizeBreakpoint.medium) return WindowSize.compact;
    if (width < WindowSizeBreakpoint.expanded) return WindowSize.medium;
    if (width < WindowSizeBreakpoint.large) return WindowSize.expanded;
    return WindowSize.large;
  }

  /// The layout a window of [size] resolves to.
  static ScreenLayout layoutOf(Size size) {
    // Wide but short is a phone held sideways, whatever its width class.
    if (size.height < WindowSizeBreakpoint.compactHeight) {
      return ScreenLayout.mobileLandscape;
    }
    if (windowSizeOf(size.width).isAtLeastMedium) {
      return ScreenLayout.tablet;
    }
    return size.width > size.height
        ? ScreenLayout.mobileLandscape
        : ScreenLayout.mobilePortrait;
  }

  /// Reads `MediaQuery.sizeOf` rather than `MediaQuery.of`, so a keyboard
  /// animating `viewInsets` does not rebuild every screen.
  static ScreenLayout layout(BuildContext context) =>
      layoutOf(MediaQuery.sizeOf(context));

  static bool isMobilePortrait(BuildContext context) =>
      layout(context) == ScreenLayout.mobilePortrait;

  static bool isMobileLandscape(BuildContext context) =>
      layout(context) == ScreenLayout.mobileLandscape;

  static bool isTablet(BuildContext context) =>
      layout(context) == ScreenLayout.tablet;

  Widget _buildForLayout(BuildContext context) {
    return switch (layout(context)) {
      ScreenLayout.tablet =>
        buildTabletView(context) ??
            buildMobileLandscapeView(context) ??
            buildMobilePortraitView(context),
      ScreenLayout.mobileLandscape =>
        buildMobileLandscapeView(context) ?? buildMobilePortraitView(context),
      ScreenLayout.mobilePortrait => buildMobilePortraitView(context),
    };
  }

  /// Wraps every layout — provide the screen's cubits here, e.g.
  /// `BlocProvider(create: (_) => injector<XCubit>()..load(), child: child)`.
  Widget buildViewWrapper({required Widget child}) => child;

  Widget buildMobilePortraitView(BuildContext context);

  Widget? buildMobileLandscapeView(BuildContext context) => null;

  Widget? buildTabletView(BuildContext context) => null;
}
