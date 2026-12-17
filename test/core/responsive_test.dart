import 'package:connectme_app/core/utils/responsive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a phone keeps the full width', () {
    expect(Responsive.contentWidthFor(360), 360);
    expect(Responsive.isWideFor(360), isFalse);
    expect(Responsive.horizontalPaddingFor(360), 22);
  });

  test('a wide screen gets a readable centred column', () {
    expect(Responsive.contentWidthFor(1024), Responsive.maxContentWidth);
    expect(Responsive.isWideFor(1024), isTrue);
    expect(Responsive.horizontalPaddingFor(1024), 32);
  });
}
