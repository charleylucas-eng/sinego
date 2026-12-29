import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TvGardenWidget extends StatefulWidget {
  final String urlInicial;
  TvGardenWidget({this.urlInicial = ''});

  @override
  State<TvGardenWidget> createState() => _TvGardenWidgetState();
}

class _TvGardenWidgetState extends State<TvGardenWidget> {
  late final WebViewController ctrl;
  bool carregando = true;
  int portalAtual = 0;

  // Posicao do Mouse Virtual na Smart TV
  bool modoMouseTV = false;
  double mouseX = 450;
  double mouseY = 260;

  final List<Map<String, String>> portais = [
    {'nome': 'Globo 3D Mundo', 'url': 'https://tvgarden' + '.world/'},
    {'nome': 'Brasil TVs', 'url': 'https://tvgarden' + '.world/br'},
    {'nome': 'Estados Unidos', 'url': 'https://tvgarden' + '.world/us'},
    {'nome': 'Portugal TVs', 'url': 'https://tvgarden' + '.world/pt'},
    {'nome': 'Coreia do Sul', 'url': 'https://tvgarden' + '.world/kr'},
    {'nome': 'Japao TVs', 'url': 'https://tvgarden' + '.world/jp'},
    {'nome': 'Argentina TVs', 'url': 'https://tvgarden' + '.world/ar'},
    {'nome': 'Runtime Filmes', 'url': 'https://www.runtime' + '.tv'},
    {'nome': 'NetMovies Gratis', 'url': 'https://www.netmovies' + '.com.br'},
  ];

  @override
  void initState() {
    super.initState();
    final inicio = widget.urlInicial.isNotEmpty ? widget.urlInicial : portais[0]['url']!;
    ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36')
      ..setBackgroundColor(Color(0xFF0A0C10))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => carregando = true);
          },
          onPageFinished: (_) {
            // Desmuta som e pre-seleciona automaticamente a lista lateral de canais para controle remoto
            ctrl.runJavaScript("""
              setInterval(() => {
                document.querySelectorAll('video, audio').forEach(v => {
                  v.muted = false;
                  v.volume = 1.0;
                });
              }, 1000);
              setTimeout(() => {
                let itens = document.querySelectorAll('a, button, li');
                itens.forEach(el => {
                  el.setAttribute('tabindex', '0');
                  el.style.outlineColor = '#E50914';
                });
                let lista = document.querySelector('aside a, aside button, [class*="channel"] a, [class*="list"] button');
                if (lista) lista.focus();
              }, 1800);
            """);
            if (mounted) setState(() => carregando = false);
          },
          onNavigationRequest: (req) {
            final u = req.url.toLowerCase();
            if (u.contains('tvgarden') || u.contains('runtime') || u.contains('netmovies') || u.contains('pluto') || u.contains('viki')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(inicio));
  }

  void trocarPortal(int idx) {
    setState(() {
      portalAtual = idx;
      carregando = true;
    });
    ctrl.loadRequest(Uri.parse(portais[idx]['url']!));
  }

  void clicarNoPontoMouse() {
    ctrl.runJavaScript("""
      var el = document.elementFromPoint($mouseX, $mouseY);
      if (el) {
        el.focus();
        el.click();
        el.dispatchEvent(new MouseEvent('mousedown', {bubbles: true, clientX: $mouseX, clientY: $mouseY}));
        el.dispatchEvent(new MouseEvent('mouseup', {bubbles: true, clientX: $mouseX, clientY: $mouseY}));
      }
    """);
  }

  @override
  Widget build(BuildContext context) {
    final isTV = MediaQuery.of(context).size.width > 700;

    return Focus(
      autofocus: modoMouseTV,
      onKeyEvent: (node, event) {
        if (!modoMouseTV || event is! KeyDownEvent) return KeyEventResult.ignored;
        const passo = 32.0;
        if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
          setState(() => mouseY = (mouseY - passo).clamp(10.0, 900.0));
          return KeyEventResult.handled;
        } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
          setState(() => mouseY = (mouseY + passo).clamp(10.0, 900.0));
          return KeyEventResult.handled;
        } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
          setState(() => mouseX = (mouseX - passo).clamp(10.0, 1600.0));
          return KeyEventResult.handled;
        } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
          setState(() => mouseX = (mouseX + passo).clamp(10.0, 1600.0));
          return KeyEventResult.handled;
        } else if (event.logicalKey == LogicalKeyboardKey.select || event.logicalKey == LogicalKeyboardKey.enter) {
          clicarNoPontoMouse();
          return KeyEventResult.handled;
        } else if (event.logicalKey == LogicalKeyboardKey.escape || event.logicalKey == LogicalKeyboardKey.goBack) {
          setState(() => modoMouseTV = false);
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: Column(
        children: [
          if (widget.urlInicial.isEmpty)
            Container(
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
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: modoMouseTV ? Colors.amber : Color(0xFF262D3D),
                          foregroundColor: modoMouseTV ? Colors.black : Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: () => setState(() => modoMouseTV = !modoMouseTV),
                        icon: Icon(Icons.mouse, size: 16),
                        label: Text(modoMouseTV ? 'Sair do Mouse (Voltar)' : 'Ativar Seta Mouse', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    );
                  }
                  final idx = isTV ? i - 1 : i;
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: portalAtual == idx ? Color(0xFFE50914) : Color(0xFF1E2433),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: () => trocarPortal(idx),
                      child: Text(portais[idx]['nome']!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              ),
            ),
          Expanded(
            child: Stack(
              children: [
                WebViewWidget(controller: ctrl),
                if (carregando) Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
                if (modoMouseTV)
                  Positioned(
                    left: mouseX,
                    top: mouseY,
                    child: IgnorePointer(
                      child: Icon(Icons.navigation, color: Colors.amber, size: 32, shadows: [Shadow(color: Colors.black, blurRadius: 8)]),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
