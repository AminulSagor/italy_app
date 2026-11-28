import 'package:flutter_test/flutter_test.dart';
import 'package:italir_pothe/core/config/mobile_ads_configuration.dart';
import 'package:italir_pothe/core/config/mobile_ads_production_ids.dart';

void main() {
  test('Android production ad unit IDs are valid and are not sample IDs', () {
    const Set<String> productionIds = <String>{
      MobileAdsProductionIds.androidRewarded,
      MobileAdsProductionIds.androidBanner,
      MobileAdsProductionIds.androidNative,
    };
    const Set<String> sampleIds = <String>{
      MobileAdsConfiguration.androidRewardedTestId,
      MobileAdsConfiguration.androidBannerTestId,
      MobileAdsConfiguration.androidNativeTestId,
    };
    final RegExp adUnitPattern = RegExp(r'^ca-app-pub-\d+/\d+$');

    expect(productionIds, hasLength(3));
    expect(productionIds.every(adUnitPattern.hasMatch), isTrue);
    expect(productionIds.intersection(sampleIds), isEmpty);
    expect(
      productionIds.map((String id) => id.split('/').first).toSet(),
      hasLength(1),
    );
  });
}
