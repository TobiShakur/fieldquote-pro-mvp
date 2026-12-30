import 'package:fieldquote_pro_mvp/core/platform/external_link_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('allows lowercase https with non-empty host targeting _blank', () {
    final result = validateExternalLinkUrl('https://github.com/TobiShakur');
    expect(result, isNotNull);
    expect(result!.uri, 'https://github.com/TobiShakur');
    expect(result.target, '_blank');
  });

  test('allows lowercase mailto with email address targeting _self', () {
    final result = validateExternalLinkUrl('mailto:tobigutierrez26@gmail.com');
    expect(result, isNotNull);
    expect(result!.uri, 'mailto:tobigutierrez26@gmail.com');
    expect(result.target, '_self');
  });

  test('rejects disallowed schemes, uppercase scheme, empty hosts, and CRLF controls', () {
    expect(validateExternalLinkUrl('javascript:alert(1)'), isNull);
    expect(validateExternalLinkUrl('data:text/html,<h1>x</h1>'), isNull);
    expect(validateExternalLinkUrl('http://example.com'), isNull);
    expect(validateExternalLinkUrl('file:///etc/passwd'), isNull);
    expect(validateExternalLinkUrl('HTTPS://github.com/TobiShakur'), isNull);
    expect(validateExternalLinkUrl('MAILTO:a@b.com'), isNull);
    expect(validateExternalLinkUrl('https://'), isNull);
    expect(validateExternalLinkUrl('mailto:'), isNull);
    expect(validateExternalLinkUrl('mailto:invalid'), isNull);
    expect(validateExternalLinkUrl('https://example.com\r\nX-Injected: 1'), isNull);
    expect(validateExternalLinkUrl('   '), isNull);
  });
}
