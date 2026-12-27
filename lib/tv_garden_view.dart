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
    {'nome': 'Pluto TV (Sem Login)', 'url': 'https://pluto' + '.tv/br/live-tv'},
    {'nome': 'Runtime Filmes', 'url': 'https://www.runtime' + '.tv'},
    {'nome': 'NetMovies Gratis', 'url': 'https://www.netmovies' + '.com.br'},
    {'nome': 'Rakuten Viki', 'url': 'https://www.viki' + '.com'},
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
            // Fecha automaticamente banners de cookies para deixar a tela limpa
            ctrl.runJavaScript("""
              document.querySelectorAll('button, a').forEach(b => {
                let t = (b.innerText || '').toLowerCase().trim();
                if (t === 'ok' || t === 'aceitar' || t === 'accept' || t === 'concordo') b.click();
              });
            """);
            if (mounted) setState(() => carregando = false);
          },
          onNavigationRequest: (req) {
            final u = req.url.toLowerCase();
            if (u.contains('tvgarden') ||
                u.contains('pluto') ||
                u.contains('netmovies') ||
                u.contains('viki') ||
                u.contains('runtime') ||
                u.contains('redbull') ||
                u.contains('mercadolivre') ||
                u.contains('google') ||
                u.contains('facebook')) {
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
            height: 44,
            color: Color(0xFF0E1117),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              itemCount: portais.length,
              itemBuilder: (c, i) => Padding(
                padding: EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(portais[i]['nome']!, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  selected: portalAtual == i,
                  selectedColor: Color(0xFFE50914),
                  onSelected: (_) => trocarPortal(i),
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
