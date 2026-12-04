import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/result.dart';

void main() {
  test('fold calls onSuccess for Success', () {
    const Result<int> result = Success(42);

    final output = result.fold((value) => 'ok $value', (_) => 'ko');

    expect(output, 'ok 42');
  });

  test('fold calls onFailure for Err', () {
    const Result<int> result = Err(NetworkFailure());

    final output = result.fold((_) => 'ok', (failure) => failure.message);

    expect(output, 'network');
  });

  test('unwrap returns the value for Success', () {
    expect(unwrap(const Success('spot')), 'spot');
  });

  test('unwrap throws the failure for Err', () {
    const failure = NotFoundFailure();

    expect(() => unwrap<String>(const Err(failure)), throwsA(same(failure)));
  });
}
