import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_clean_template/shared/base_widgets/widgets.dart';

void main() {
  test('resolves the layout from window width and height', () {
    expect(Screen.layoutOf(const Size(402, 874)), ScreenLayout.mobilePortrait);
    expect(Screen.layoutOf(const Size(874, 402)), ScreenLayout.mobileLandscape);
    expect(Screen.layoutOf(const Size(820, 1180)), ScreenLayout.tablet);
    expect(Screen.layoutOf(const Size(1180, 820)), ScreenLayout.tablet);
  });
}
