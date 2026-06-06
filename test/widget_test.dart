import 'package:flutter_test/flutter_test.dart';

import 'package:loyiha/core/constants.dart';

void main() {
  test('app constants are available', () {
    expect(AppConstants.supabaseUrl, isNotEmpty);
    expect(AppConstants.supabaseAnonKey, isNotEmpty);
  });
}
