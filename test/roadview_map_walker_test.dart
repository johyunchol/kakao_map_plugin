import 'package:flutter_test/flutter_test.dart';
import 'package:kakao_map_plugin/kakao_map_plugin.dart';
import 'package:kakao_map_plugin/src/js/roadview/js_roadview_link.dart';

void main() {
  test('The combined Roadview marker has no external sprite dependency', () {
    AuthRepository.initialize(appKey: 'test_key');

    final html = htmlWrapperWithRoadview(
      JsRoadviewLink.getScript(
        center: null,
        currentLevel: 3,
        radius: 50,
        showRoadviewOverlay: true,
        useMapWalker: true,
        isIOS: false,
      ),
    );

    expect(html, contains('https://dapi.kakao.com/v2/maps/sdk.js'));
    expect(html, contains('.MapWalker .direction'));
    expect(html, contains('pointer-events: none'));
    expect(html, isNot(contains('roadview_minimap_wk_2018.png')));
    expect(html, isNot(contains('daumcdn.net')));
    expect(const KakaoMapRoadviewView().useMapWalker, isTrue);
  });
}
