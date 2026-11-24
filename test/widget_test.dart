import 'package:flutter_test/flutter_test.dart';
import 'package:handwrite_app/common/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('defines Handwrite Studio branding and paper asset paths', () {
      expect(AppConfig.appTitle, 'Handwrite Studio');
      expect(AppConfig.applicationId, 'com.handwrite.studio');
      expect(AppConfig.gridPaperAsset, 'assets/papers/grid.jpg');
      expect(AppConfig.ruledPaperAsset, 'assets/papers/ruled.pdf');
      expect(AppConfig.ruledPaperImageAsset, 'assets/papers/ruled.png');
      expect(AppConfig.defaultInkColorHex, '#1447FF');
      expect(AppConfig.defaultBodySizePt, 54.0);
    });
  });
}
