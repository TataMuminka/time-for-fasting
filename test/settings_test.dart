import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:czas_na_post/data/repositories/settings_repository.dart';

void main() {
  test('defaults to Europe and keeps unit/hide-plan settings', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsRepository(await SharedPreferences.getInstance());

    expect(settings.unitSystem, 'europe');
    expect(settings.hideOtherPlans, false);

    await settings.setUnitSystem('us');
    await settings.setHideOtherPlans(true);

    expect(settings.unitSystem, 'us');
    expect(settings.hideOtherPlans, true);
  });

  test('migrates the legacy lb setting to the US system', () async {
    SharedPreferences.setMockInitialValues({'units': 'lb'});
    final settings = SettingsRepository(await SharedPreferences.getInstance());

    expect(settings.unitSystem, 'us');
  });
}
