import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'mouse_tv.dart';

class TvGardenWidget extends StatefulWidget {
  final String urlInicial;
  TvGardenWidget({this.urlInicial = ''});
  @override
  State<TvGardenWidget> createState() => _TvGardenWidgetState();
}

class _TvGardenWidgetState extends State<TvGardenWidget> {
  late final WebViewController ctrl;
  final FocusNode mouseFocus = FocusNode();
  bool carregando = true;
  int portalAtual = 0;
  bool modoMouse = false;
  double mx = 500, my = 300;

  final portais = [
    {'nome': 'Globo 3D Mundo', 'url': 'https://tvgarden' + '.world/'},
    {'nome': 'Brasil TVs', 'url': 'https://tvgarden' + '.world/br'},
    {'nome': 'Estados Unidos', 'url': 'https://tvgarden' + '.world/us'},
    {'nome': 'Portugal TVs', 'url': 'https://tvgarden' + '.world/pt'},
    {'nome': 'Coreia do Sul', 'url': 'https://tvgarden' + '.world/kr'},
    {'nome': 'Japao TVs', 'url': 'https://tvgarden' + '.world/jp'},
    {'nome': 'FIFA+ Esportes', 'url': 'https://plus.fifa' + '.com'},
    {'nome': 'Runtime Filmes', 'url': 'https://www.runtime' + '.tv'},
    {'nome': 'NetMovies Gratis', 'url': 'https://www.netmovies' + '.com.br'},
  ];

  @override
  void initState() {
    super.initState();
    final inicio = widget.urlInicial.isNotEmpty ? widget.urlInicial : portais[0]['url']!;
    ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120.0.0.0 Mobile Safari/537.36')
      ..setBackgroundColor(Color(0xFF0A0C10))
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) { if (mounted) setState(() => carregando = true); },
        onPageFinished: (_) {
          ctrl.runJavaScript("setInterval(() => document.querySelectorAll('video,audio').forEach(v => { v.muted=false; v.volume=1; }), 1000);");
          if (mounted) setState(() => carregando = false);
        },
        onNavigationRequest: (r) => r.url.contains('tvgarden') || r.url.contains('runtime') || r.url.contains('netmovies') || r.url.contains('pluto') || r.url.contains('viki') || r.url.contains('fifa') || r.url.contains('redbull') ? NavigationDecision.navigate : NavigationDecision.prevent,
      ))
      ..loadRequest(Uri.parse(inicio));
  }

  void toggleMouse(bool v) {
    setState(() => modoMouse = v);
    if (v) Future.delayed(Duration(milliseconds: 60), () { if (mounted) mouseFocus.requestFocus(); });
  }

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.of(context).size;
    final isTV = sz.width > 700;
    return PopScope(
      canPop: !modoMouse,
      onPopInvokedWithResult: (didPop, _) { if (!didPop && modoMouse) toggleMouse(false); },
      child: Column(children: [
        if (widget.urlInicial.isEmpty)
          ExcludeFocus(
            excluding: modoMouse,
            child: Container(
              height: 48,
              color: Color(0xFF0E1117),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                itemCount: portais.length + (isTV ? 1 : 0),
                itemBuilder: (c, i) {
                  if (isTV && i == 0) {
                    return Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: modoMouse ? Colors.amber : Color(0xFF262D3D), foregroundColor: modoMouse ? Colors.black : Colors.white), onPressed: () => toggleMouse(!modoMouse), icon: Icon(Icons.mouse, size: 16), label: Text(modoMouse ? 'Mouse Ativo' : 'Ativar Seta Mouse', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                    );
                  }
                  final idx = isTV ? i - 1 : i;
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: portalAtual == idx ? Color(0xFFE50914) : Color(0xFF1E2433), foregroundColor: Colors.white), onPressed: () { setState(() { portalAtual = idx; carregando = true; }); ctrl.loadRequest(Uri.parse(portais[idx]['url']!)); }, child: Text(portais[idx]['nome']!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                  );
                },
              ),
            ),
          ),
        Expanded(
          child: Focus(
            focusNode: mouseFocus,
            onKeyEvent: (n, e) {
              if (!modoMouse) return KeyEventResult.ignored;
              if (e is KeyDownEvent || e is KeyRepeatEvent) {
                if (e.logicalKey == LogicalKeyboardKey.arrowUp) { my <= 25 ? rolarPaginaWeb(ctrl, mx, my, -180) : setState(() => my = (my - 26).clamp(10.0, sz.height - 90)); return KeyEventResult.handled; }
                if (e.logicalKey == LogicalKeyboardKey.arrowDown) { my >= sz.height - 130 ? rolarPaginaWeb(ctrl, mx, my, 180) : setState(() => my = (my + 26).clamp(10.0, sz.height - 90)); return KeyEventResult.handled; }
                if (e.logicalKey == LogicalKeyboardKey.arrowLeft) { setState(() => mx = (mx - 26).clamp(10.0, sz.width - 20)); return KeyEventResult.handled; }
                if (e.logicalKey == LogicalKeyboardKey.arrowRight) { setState(() => mx = (mx + 26).clamp(10.0, sz.width - 20)); return KeyEventResult.handled; }
                if (e.logicalKey == LogicalKeyboardKey.select || e.logicalKey == LogicalKeyboardKey.enter) { if (e is KeyDownEvent) executarCliqueMouseWeb(ctrl, mx, my); return KeyEventResult.handled; }
                if (e.logicalKey == LogicalKeyboardKey.escape || e.logicalKey == LogicalKeyboardKey.goBack) { toggleMouse(false); return KeyEventResult.handled; }
              }
              return KeyEventResult.handled;
            },
            child: Stack(children: [
              ExcludeFocus(excluding: modoMouse, child: WebViewWidget(controller: ctrl)),
              if (carregando) Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
              if (modoMouse) construirOverlayMouse(mx, my, () => toggleMouse(false)),
            ]),
          ),
        ),
      ]),
    );
  }
}
