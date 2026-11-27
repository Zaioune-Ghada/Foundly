import 'package:flutter_test/flutter_test.dart';
import 'package:foundly/core/utils/validators.dart';

void main() {
  test('Validators verify email and password rules', () {
    expect(Validators.email('maria@ensia.edu.dz'), isNull);
    expect(Validators.email('invalid-email'), isNotNull);
    expect(Validators.password('1234567'), isNotNull);
    expect(Validators.password('12345678'), isNull);
  });
}
