import 'package:flutter_test/flutter_test.dart';

import 'package:warmup_form/validators.dart';

void main() {
  test('email must not be empty and must contain @', () {
    expect(validateEmail(''), 'Enter an email');
    expect(validateEmail('   '), 'Enter an email');
    expect(validateEmail('ali.kbtu.kz'), 'Email must contain @');
    expect(validateEmail('ali@kbtu.kz'), null);
  });

  test('password must be at least 6 characters', () {
    expect(validatePassword(''), 'Enter a password');
    expect(validatePassword('12345'), 'At least 6 characters');
    expect(validatePassword('123456'), null);
  });
}
