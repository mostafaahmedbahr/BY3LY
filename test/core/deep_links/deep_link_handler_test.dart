import 'package:by3ly/core/deep_links/deep_link_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  int? id(String url) => DeepLinkHandler.productIdFrom(Uri.parse(url));

  test('reads the ad id from by3li.com ad links', () {
    expect(id('https://by3li.com/ad/158'), 158);
    expect(id('https://www.by3li.com/ad/158'), 158);
    expect(id('https://BY3LI.com/ad/158/'), 158);
    expect(id('https://by3li.com/ad/158?utm_source=share'), 158);
  });

  test('ignores other links', () {
    expect(id('https://by3li.com/'), isNull);
    expect(id('https://by3li.com/ad/'), isNull);
    expect(id('https://by3li.com/ad/abc'), isNull);
    expect(id('https://evil.com/ad/158'), isNull);
  });
}
