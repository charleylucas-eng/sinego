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
  final FocusNode mouseFocusNode = FocusNode();
  bool carregando = true;
  int portalAtual = 0;

  bool modoMouseTV = false;
  double mouseX = 500;
  double mouseY = 300;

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
            ctrl.runJavaScript("""
              setInterval(() => {
                document.querySelectorAll('video, audio').forEach(v => {
                  v.muted = false;
                  v.volume = 1.0;
                });
              }, 1000);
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

  @override
  void dispose() {
    mouseFocusNode.dispose();
    super.dispose();
  }

  void ativarOuSairMouse(bool ativar) {
    setState(() => modoMouseTV = ativar);
    if (ativar) {
      Future.delayed(Duration(milliseconds: 80), () {
        if (mounted) mouseFocusNode.requestFocus();
      });
    }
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
      (function() {
        var el = document.elementFromPoint($mouseX, $mouseY);
        if (!el) return;
        var opts = {bubbles: true, cancelable: true, view: window, clientX: $mouseX, clientY: $mouseY, button: 0, buttons: 1};
        el.dispatchEvent(new PointerEvent('pointerdown', opts));
        el.dispatchEvent(new MouseEvent('mousedown', opts));
        el.dispatchEvent(new PointerEvent('pointerup', opts));
        el.dispatchEvent(new MouseEvent('mouseup', opts));
        el.dispatchEvent(new MouseEvent('click', opts));
        if (el.click) el.click();
        var parentBtn = el.closest('button, a, li, [role="button"]');
        if (parentBtn && parentBtn !== el) parentBtn.click();
      })();
    """);
  }

  void rolarListaDireita(double deltaY) {
    ctrl.runJavaScript("""
      (function() {
        var el = document.elementFromPoint($mouseX, $mouseY);
        while (el && el !== document.body) {
          if (el.scrollHeight > el.clientHeight) {
            el.scrollBy({top: $deltaY, behavior: 'smooth'});
            return;
          }
          el = el.parentElement;
        }
        window.scrollBy({top: $deltaY, behavior: 'smooth'});
      })();
    """);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTV = size.width > 700;

    return PopScope(
      canPop: !modoMouseTV,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && modoMouseTV) ativarOuSairMouse(false);
      },
      child: Column(
        children: [
          if (widget.urlInicial.isEmpty)
            ExcludeFocus(
              excluding: modoMouseTV,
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
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: modoMouseTV ? Colors.amber : Color(0xFF262D3D),
                            foregroundColor: modoMouseTV ? Colors.black : Colors.white,
                            padding: EdgeInsets.symmetric(horizontal: 12),
                          ),
                          onPressed: () => ativarOuSairMouse(!modoMouseTV),
                          icon: Icon(Icons.mouse, size: 16),
                          label: Text(modoMouseTV ? 'Mouse Ativo' : 'Ativar Seta Mouse', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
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
            ),
          Expanded(
            child: Focus(
              focusNode: mouseFocusNode,
              onKeyEvent: (node, event) {
                if (!modoMouseTV) return KeyEventResult.ignored;
                if (event is KeyDownEvent || event is KeyRepeatEvent) {
                  const passo = 26.0;
                  if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    if (mouseY <= 25) rolarListaDireita(-180);
                    else setState(() => mouseY = (mouseY - passo).clamp(10.0, size.height - 90));
                    return KeyEventResult.handled;
                  } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                    if (mouseY >= size.height - 130) rolarListaDireita(180);
                    else setState(() => mouseY = (mouseY + passo).clamp(10.0, size.height - 90));
                    return KeyEventResult.handled;
                  } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                    setState(() => mouseX = (mouseX - passo).clamp(10.0, size.width - 20));
                    return KeyEventResult.handled;
                  } else if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                    setState(() => mouseX = (mouseX + passo).clamp(10.0, size.width - 20));
                    return KeyEventResult.handled;
                  } else if (event.logicalKey == LogicalKeyboardKey.select || event.logicalKey == LogicalKeyboardKey.enter) {
                    if (event is KeyDownEvent) clicarNoPontoMouse();
                    return KeyEventResult.handled;
                  } else if (event.logicalKey == LogicalKeyboardKey.escape || event.logicalKey == LogicalKeyboardKey.goBack) {
                    ativarOuSairMouse(false);
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.handled;
              },
              child: Stack(
                children: [
                  ExcludeFocus(excluding: modoMouseTV, child: WebViewWidget(controller: ctrl)),
                  if (carregando) Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
                  if (modoMouseTV) ...[
                    Positioned(
                      left: mouseX,
                      top: mouseY,
                      child: IgnorePointer(
                        child: Icon(Icons.near_me, color: Colors.amber, size: 32, shadows: [Shadow(color: Colors.black, blurRadius: 8)]),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      bottom: 14,
                      child: GestureDetector(
                        onTap: () => ativarOuSairMouse(false),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.amber)),
