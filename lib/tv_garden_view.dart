import 'package:flutter/material.dart';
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

  final List<Map<String, String>> portais = [
    {'nome': 'TV Garden (Globo 3D)', 'url': 'https://tvgarden' + '.world/'},
    {'nome': 'Pluto TV Ao Vivo', 'url': 'https://pluto' + '.tv/br/live-tv'},
    {'nome': 'Pluto TV Filmes', 'url': 'https://pluto' + '.tv/br/on-demand'},
    {'nome': 'Runtime Brasil', 'url': 'https://www.runtime' + '.tv'},
    {'nome': 'NetMovies Gratis', 'url': 'https://www.netmovies' + '.com.br'},
    {'nome': 'Red Bull TV', 'url': 'https://www.redbull' + '.com/br-pt/live-events'},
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
            // Forca som ligado (desmuta) e volume 100% em qualquer player web
            ctrl.runJavaScript("""
              setInterval(() => {
                document.querySelectorAll('video, audio').forEach(v => {
                  v.muted = false;
                  v.volume = 1.0;
                });
                document.querySelectorAll('button, [aria-label]').forEach(b => {
                  let lbl = (b.getAttribute('aria-label') || b.innerText || '').toLowerCase();
                  if (lbl.includes('unmute') || lbl.includes('ativar som') || lbl.includes('ativar o som') || lbl === 'ok' || lbl === 'aceitar') {
                    b.click();
                  }
                });
              }, 1000);
            """);
            if (mounted) setState(() => carregando = false);
          },
          onNavigationRequest: (req) {
            final u = req.url.toLowerCase();
            if (u.contains('tvgarden') || u.contains('pluto') || u.contains('runtime') || u.contains('netmovies') || u.contains('redbull') || u.contains('viki')) {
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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.urlInicial.isEmpty)
          Container(
            height: 48,
            color: Color(0xFF0E1117),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              itemCount: portais.length,
              itemBuilder: (c, i) => Padding(
                padding: EdgeInsets.only(right: 8),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: portalAtual == i ? Color(0xFFE50914) : Color(0xFF1E2433),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 14),
                  ),
                  onPressed: () => trocarPortal(i),
                  child: Text(portais[i]['nome']!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        Expanded(
          child: Stack(
            children: [
              WebViewWidget(controller: ctrl),
              if (carregando) Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
            ],
          ),
        ),
      ],
    );
  }
}
