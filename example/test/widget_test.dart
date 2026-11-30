import 'package:flutter_test/flutter_test.dart';
import 'package:kakao_map_plugin_example/main.dart';

void main() {
  testWidgets('Shows the map sample menu at startup', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('카카오맵 샘플'), findsOneWidget);
    expect(find.text('지도 생성하기'), findsOneWidget);
  });
}
