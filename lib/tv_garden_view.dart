import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TvGardenWidget extends StatefulWidget {
  @override
  State<TvGardenWidget> createState() => _TvGardenWidgetState();
}

class _TvGardenWidgetState extends State<TvGardenWidget> {
  late final WebViewController ctrl;
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    final urlGarden = 'https://tvgarden' + '.world/';
    ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Color(0xFF0A0C10))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => carregando = false);
          },
          onNavigationRequest: (req) {
            // Bloqueia pop-ups externos de anuncios e mantem navegacao dentro do TV Garden
            if (req.url.contains('tvgarden') || req.url.contains('youtube') || req.url.contains('googlevideo')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(urlGarden));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: ctrl),
        if (carregando) Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
      ],
    );
  }
}
