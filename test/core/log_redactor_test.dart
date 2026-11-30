import 'package:by3ly/core/utils/log_redactor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const secret = 's3cr3t-token-value';
  const password = 'P@ssw0rd!';
  const otp = '123456';
  const bearer = 'Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.signature';

  group('redactMap', () {
    test('masks credential headers and fields', () {
      final result = redactMap({
        'Authorization': bearer,
        'Content-Type': 'application/json',
        'password': password,
        'otp': otp,
        'activation_code': otp,
        'device_token': secret,
        'query': {'token': secret, 'page': 2},
      });

      expect(result['Authorization'], kRedacted);
      expect(result['password'], kRedacted);
      expect(result['otp'], kRedacted);
      expect(result['activation_code'], kRedacted);
      expect(result['device_token'], kRedacted);
      expect(result['Content-Type'], 'application/json');
      expect(result['query'], {'token': kRedacted, 'page': 2});

      final flat = result.toString();
      expect(flat, isNot(contains(secret)));
      expect(flat, isNot(contains(password)));
      expect(flat, isNot(contains(otp)));
    });

    test('redacts credentials inside lists and does not mutate input', () {
      final input = <String, dynamic>{
        'users': [
          {'email': 'user@example.com', 'name': 'Ahmed'},
        ],
      };
      final result = redactMap(input);

      final users = result['users'] as List;
      expect((users.first as Map)['email'], kRedacted);
      expect((users.first as Map)['name'], 'Ahmed');
      expect((input['users'] as List).first['email'], 'user@example.com');
    });
  });

  group('redactString', () {
    test('removes bearer tokens and JWTs', () {
      final result = redactString('failed with $bearer');

      expect(result, isNot(contains('eyJhbGci')));
      expect(result, isNot(contains('signature')));
      expect(result, contains('Bearer $kRedacted'));
    });

    test('removes key=value and key: value secrets', () {
      final result = redactString(
        'payload {"password": "$password", token=$secret} otp: $otp',
      );

      expect(result, isNot(contains(password)));
      expect(result, isNot(contains(secret)));
      expect(result, isNot(contains(otp)));
    });

    test('strips signed URL query values even under unknown keys', () {
      final url =
          'https://cdn.example.com/a.png?X-Amz-Signature=abc123&Expires=999';
      final result = redactString(url);

      expect(result, isNot(contains('abc123')));
      expect(result, contains('X-Amz-Signature=$kRedacted'));
      expect(result, contains('Expires=$kRedacted'));
    });
  });

  test('safeUrl keeps only scheme, host and path', () {
    expect(
      safeUrl('https://cdn.example.com/files/a.png?token=$secret#frag'),
      'https://cdn.example.com/files/a.png',
    );
    expect(safeUrl('uploads/a.png?token=$secret'), 'uploads/a.png');
    expect(safeUrl(null), '<empty>');
  });

  test('maskSecret never reveals the whole value', () {
    expect(maskSecret(null), '<none>');
    expect(maskSecret('short'), kRedacted);
    final masked = maskSecret(secret);
    expect(masked, 's3cr…alue');
    expect(masked, isNot(secret));
  });

  test('redact scrubs custom objects via toString', () {
    final result = redact('FormData{password: $password}');
    expect(result, isNot(contains(password)));
  });
}
