import 'package:arsenal/src/avatar_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('on the web, blob, data and relative addresses load too', () {
    for (final url in ['blob:https://a.dev/1', 'data:image/png;base64,AA==', 'assets/a.png', '/a.png']) {
      expect(isLoadableAvatarUrl(url, web: true), isTrue, reason: url);
      expect(isLoadableAvatarUrl(url, web: false), isFalse, reason: url);
    }
  });

  test('http and https load everywhere, other schemes nowhere', () {
    for (final web in [true, false]) {
      expect(isLoadableAvatarUrl('https://a.dev/a.png', web: web), isTrue);
      expect(isLoadableAvatarUrl('http://a.dev/a.png', web: web), isTrue);
      for (final url in ['ftp://a.dev/a.png', 'file:///etc/passwd', 'javascript:alert(1)', '', 'http://', '::bad']) {
        expect(isLoadableAvatarUrl(url, web: web), isFalse, reason: url);
      }
    }
  });
}
