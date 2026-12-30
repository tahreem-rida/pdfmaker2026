
import 'package:flutter_test/flutter_test.dart';

int addNumbers(int a, int b) {
  return a + b;
}

void main() {
  group('Unit Tests', () {
    test('Addition of two numbers', () {
      expect(addNumbers(5, 3), 8);
    });

    test('Addition with zero', () {
      expect(addNumbers(5, 0), 5);
    });
  });
}
