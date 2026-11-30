import 'package:by3ly/core/utils/external_link_guard.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExternalLinkGuard', () {
    test('allows only https on allowlisted hosts', () {
      expect(
        ExternalLinkGuard.allow('https://by3li.com/a?b=1#c')?.toString(),
        'https://by3li.com/a?b=1#c',
      );
      expect(
        ExternalLinkGuard.allow('by3li.axeviadigital.com/x')?.toString(),
        'https://by3li.axeviadigital.com/x',
      );
      expect(
        ExternalLinkGuard.allow('HTTPS://BY3LI.COM/x')?.host,
        'by3li.com',
      );
      expect(
        ExternalLinkGuard.allow('//by3li.com/x')?.toString(),
        'https://by3li.com/x',
      );
      expect(
        ExternalLinkGuard.allow('https://by3li.com:443/x')?.toString(),
        'https://by3li.com/x',
      );
    });

    test('rejects unknown hosts, subdomains and lookalikes', () {
      for (final link in [
        'https://example.com',
        'https://www.by3li.com',
        'https://by3li.com.evil.test',
        'https://evil.test/?next=by3li.com',
        'https://by3li.com@evil.test/',
        'https://by3li.com./x',
      ]) {
        expect(ExternalLinkGuard.allow(link), isNull, reason: link);
      }
    });

    test('rejects non-HTTPS and non-web schemes', () {
      for (final link in [
        'http://by3li.com',
        'javascript:alert(1)',
        'tel:+201110690299',
        'mailto:info@by3li.com',
        'file:///etc/passwd',
        'data:text/html,<script>alert(1)</script>',
      ]) {
        expect(ExternalLinkGuard.allow(link), isNull, reason: link);
      }
    });

    test('rejects malformed, credentialed or non-default-port URLs', () {
      for (final link in [
        '',
        '   ',
        'https://user:pass@by3li.com',
        'https://by3li.com:8443/x',
        'https:/by3li.com/x',
        'by3li.com/x with spaces',
        'https://by3li.com/\nLocation: https://evil.test',
      ]) {
        expect(ExternalLinkGuard.allow(link), isNull, reason: link);
      }
    });

    test('host list is derived from the API base URL', () {
      expect(
        ExternalLinkGuard.allowedHosts,
        contains(Uri.parse('https://by3li.axeviadigital.com/api/').host),
      );
    });
  });
}
