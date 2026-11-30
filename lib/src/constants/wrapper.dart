import '../basic/constants/kakao_map_library.dart';
import '../basic/kakao_map_theme.dart';
import '../repository/auth_repository.dart';

/// 두 래퍼가 공유하는 기본 스타일입니다.
const String _baseStyles = '''
    /* 앱처럼 보이도록 하는 기본 스타일: 시스템 글꼴, 탭 하이라이트·텍스트 선택·롱프레스 콜아웃 제거,
       오버스크롤/스크롤바/포커스 링 제거. 선택 가능해야 하는 요소는 .kmp-selectable 을 주세요. */
    html, body { margin: 0; padding: 0; width: 100%; height: 100%; overflow: hidden; overscroll-behavior: none; }
    html { -webkit-text-size-adjust: 100%; text-size-adjust: 100%; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Apple SD Gothic Neo", Roboto, "Noto Sans KR", "Malgun Gothic", sans-serif;
      -webkit-tap-highlight-color: transparent;
      -webkit-touch-callout: none;
      -webkit-user-select: none;
      user-select: none;
      word-break: keep-all;
    }
    input, textarea, [contenteditable], .kmp-selectable { -webkit-user-select: text; user-select: text; }
    img { -webkit-touch-callout: none; -webkit-user-drag: none; }
    button, a { -webkit-tap-highlight-color: transparent; }
    :focus:not(:focus-visible) { outline: none; }
''';

/// 두 래퍼가 공유하는 기본 스크립트입니다.
const String _baseScript = '''
  <script>
    (function () {
      // 페이지 자체의 핀치 줌(iOS)과 롱프레스/우클릭 메뉴를 막아 앱처럼 보이게 합니다.
      document.addEventListener('gesturestart', function (e) { e.preventDefault(); });
      document.addEventListener('contextmenu', function (e) { e.preventDefault(); });
      // 콘텐츠 안의 링크를 탭하면 WebView 가 그 주소로 이동해 지도가 사라지므로,
      // 이동을 막고 Flutter(onLinkTap)에 알립니다.
      document.addEventListener('click', function (e) {
        var el = e.target;
        while (el && el !== document && !(el.tagName === 'A' && el.getAttribute('href'))) el = el.parentNode;
        if (!el || el === document) return;
        var href = el.getAttribute('href');
        if (!href || href.charAt(0) === '#' || href.indexOf('javascript:') === 0) return;
        e.preventDefault();
        if (typeof onLinkTap !== 'undefined' && onLinkTap && onLinkTap.postMessage) {
          onLinkTap.postMessage(JSON.stringify({ url: el.href }));
        }
      }, true);
    })();
  </script>
''';

/// 카카오 지도 JavaScript SDK 를 불러오는 HTML 문서를 생성합니다.
///
/// [script]는 `<body>` 안에 삽입될 `<script>` 블록입니다.
/// [libraries]는 함께 불러올 확장 라이브러리 집합이며, 생략하면
/// [AuthRepository.libraries]에 설정된 값(기본값: 전체)을 사용합니다.
///
/// 라이브러리 내부에서 사용하는 함수입니다. 직접 호출할 필요는 없습니다.
String htmlWrapper(String script,
    {Set<KakaoMapLibrary>? libraries, KakaoMapTheme? theme}) {
  final selected = libraries ?? AuthRepository.instance.libraries;
  final themeCss = (theme ?? AuthRepository.instance.theme)?.toCss() ?? '';
  final librariesValue = KakaoMapLibrary.toQueryValue(selected);
  final librariesParam =
      librariesValue.isEmpty ? '' : '&libraries=$librariesValue';
  final appKey = Uri.encodeQueryComponent(AuthRepository.instance.appKey);

  return '''
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport"
        content="width=device-width, user-scalable=no, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0" />
  <script type="text/javascript"
          src="https://dapi.kakao.com/v2/maps/sdk.js?autoload=false&appkey=$appKey$librariesParam"></script>
  <style>
$_baseStyles
    /* iOS touch event optimization for CustomOverlay tap */
    .custom-overlay-clickable {
      cursor: pointer;
      -webkit-tap-highlight-color: transparent;
      -webkit-touch-callout: none;
      -webkit-user-select: none;
      user-select: none;
      touch-action: manipulation;
    }
$themeCss
  </style>
$_baseScript
</head>

<body style="margin: 0;">
<div id="map" style="width: 100vw; height: 100vh;"></div>

$script

</body>

</html>''';
}

/// 지도와 로드뷰를 한 문서 안에 나란히 두는 HTML 을 생성합니다.
///
/// 지도와 로드뷰를 서로 연동하려면(지도 클릭으로 로드뷰 이동, 동동이 표시 등)
/// 두 객체가 같은 JavaScript 컨텍스트에 있어야 합니다. WebView 를 두 개
/// 띄우면 카카오 SDK 인스턴스가 분리되어 서로를 참조할 수 없으므로,
/// 하나의 WebView 안에 `#map` 과 `#roadview` 를 두고 Flutter 는 표시 비율만
/// 제어합니다.
///
/// [script]는 `<body>` 안에 삽입될 `<script>` 블록입니다.
/// [libraries]는 함께 불러올 확장 라이브러리 집합입니다.
///
/// 라이브러리 내부에서 사용하는 함수입니다. 직접 호출할 필요는 없습니다.
String htmlWrapperWithRoadview(String script,
    {Set<KakaoMapLibrary>? libraries, KakaoMapTheme? theme}) {
  final themeCss = (theme ?? AuthRepository.instance.theme)?.toCss() ?? '';
  final selected = libraries ?? AuthRepository.instance.libraries;
  final librariesValue = KakaoMapLibrary.toQueryValue(selected);
  final librariesParam =
      librariesValue.isEmpty ? '' : '&libraries=$librariesValue';
  final appKey = Uri.encodeQueryComponent(AuthRepository.instance.appKey);

  return """
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport"
        content="width=device-width, user-scalable=no, initial-scale=1.0, maximum-scale=1.0, minimum-scale=1.0" />
  <script type="text/javascript"
          src="https://dapi.kakao.com/v2/maps/sdk.js?autoload=false&appkey=$appKey$librariesParam"></script>
  <style>
$_baseStyles
    html, body { margin: 0; padding: 0; width: 100%; height: 100%; }

    /* 지도와 로드뷰를 나란히 배치합니다. 방향과 비율은 JS 로 제어합니다. */
    #container { position: relative; width: 100vw; height: 100vh; overflow: hidden; }
    #mapWrapper { position: absolute; left: 0; top: 0; width: 100%; height: 100%; }
    #map { width: 100%; height: 100%; }
    #roadview { position: absolute; left: 0; top: 0; width: 100%; height: 100%; display: none; }

    /* iOS touch event optimization for CustomOverlay tap */
    .custom-overlay-clickable {
      cursor: pointer;
      -webkit-tap-highlight-color: transparent;
      -webkit-touch-callout: none;
      -webkit-user-select: none;
      user-select: none;
      touch-action: manipulation;
    }

    /* 로드뷰 방향 표시: 외부 이미지 없이 지도 좌표를 중심으로 회전합니다. */
    .MapWalker {
      position: relative; width: 56px; height: 56px; pointer-events: none;
    }
    .MapWalker .direction {
      position: absolute; inset: 0; transform-origin: center;
    }
    .MapWalker .direction::before {
      content: ''; position: absolute; left: 10px; top: 2px;
      border-left: 18px solid transparent; border-right: 18px solid transparent;
      border-top: 26px solid rgba(0, 100, 220, 0.4);
    }
    .MapWalker .direction::after {
      content: ''; position: absolute; left: 21px; top: 7px;
      border-left: 7px solid transparent; border-right: 7px solid transparent;
      border-bottom: 12px solid #005dbc;
    }
    .MapWalker .position {
      position: absolute; left: 22px; top: 22px; width: 12px; height: 12px;
      box-sizing: border-box; border: 2px solid #fff; border-radius: 50%;
      background: #005dbc; box-shadow: 0 0 2px #333;
    }
$themeCss
  </style>
$_baseScript
</head>

<body>
<div id="container">
  <div id="mapWrapper"><div id="map"></div></div>
  <div id="roadview"></div>
</div>

$script

</body>

</html>""";
}
