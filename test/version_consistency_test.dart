import 'dart:io';

import 'package:czas_na_post/app/constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the version shown in settings matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(\d+\.\d+\.\d+)\+\d+',
      multiLine: true,
    ).firstMatch(pubspec);

    expect(match, isNotNull, reason: 'pubspec.yaml must declare x.y.z+build');
    expect(
      AppConstants.appVersion,
      match!.group(1),
      reason: 'bump AppConstants.appVersion together with pubspec.yaml',
    );
  });
}
