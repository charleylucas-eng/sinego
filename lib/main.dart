import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: LoginScreen()));

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController(), senhaCtrl = TextEditingController();

  void entrar({bool gratis = false}) {
    if (!gratis && (emailCtrl.text.isEmpty || senhaCtrl.text.isEmpty)) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SineGoHome()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08090E),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(children: [
              const Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 64),
              const SizedBox(height: 8),
              const Text('SineGo', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 24),
              TextField(controller: emailCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'E-mail', filled: true, fillColor: Color(0xFF141622))),
              const SizedBox(height: 12),
              TextField(controller: senhaCtrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Senha', filled: true, fillColor: Color(0xFF141622))),
              const SizedBox(height: 18),
              SizedBox(width: double.infinity, height: 48, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: () => entrar(), child: const Text('ENTRAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, height: 46, child: OutlinedButton(style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.greenAccent)), onPressed: () => entrar(gratis: true), child: const Text('TESTAR 5 DIAS GRÁTIS', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)))),
            ]),
          ),
        ),
      ),
    );
  }
}

class SineGoHome extends StatefulWidget {
  const SineGoHome({super.key});
  @override
  State<SineGoHome> createState() => _SineGoHomeState();
}

class _SineGoHomeState extends State<SineGoHome> {
  int aba = 0;
  Map<String, String>? tocando;
  WebViewController? ctrl;
  bool carregando = false;
  final abas = ['Início', 'Esportes', 'Filmes', 'Séries', 'TV Aberta', 'TV Mundo'];

  final List<Map<String, String>> itens = [
    {'t': 'SportyNet Brasil 24H', 'c': 'Esportes', 'b': 'AO VIVO', 'n': '9.9', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Esportes', 'c': 'Esportes', 'b': '24H', 'n': '9.8', 'u': 'https://pluto.tv'},
    {'t': 'FIFA+ Futebol Mundial', 'c': 'Esportes', 'b': 'MUNDIAL', 'n': '9.8', 'u': 'https://pluto.tv'},
    {'t': 'TBC Goianão ao Vivo', 'c': 'Esportes', 'b': 'GOIÁS', 'n': '9.7', 'u': 'https://tbcflix.com.br'},
    {'t': 'Super FGF TV Goiás', 'c': 'Esportes', 'b': 'REGIONAL', 'n': '9.6', 'u': 'https://youtube.com'},
    {'t': 'CazéTV ao Vivo', 'c': 'Esportes', 'b': 'NACIONAL', 'n': '10.0', 'u': 'https://youtube.com'},
    {'t': 'Canal GOAT Jogos', 'c': 'Esportes', 'b': 'JOGOS', 'n': '9.7', 'u': 'https://canalgoat.com.br'},
    {'t': 'Pluto TV Cine Sucessos', 'c': 'Filmes', 'b': 'DUBLADO', 'n': '9.6', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Filmes Ação', 'c': 'Filmes', 'b': 'AÇÃO', 'n': '9.5', 'u': 'https://pluto.tv'},
    {'t': 'NetMovies Catálogo', 'c': 'Filmes', 'b': 'CATÁLOGO', 'n': '9.4', 'u': 'https://netmovies.com.br'},
    {'t': 'Pluto TV Séries Policiais', 'c': 'Séries', 'b': 'MARATONA', 'n': '9.7', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Séries Drama', 'c': 'Séries', 'b': 'DUBLADO', 'n': '9.5', 'u': 'https://pluto.tv'},
    {'t': 'SBT ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.2', 'u': 'https://sbt.com.br'},
    {'t': 'Band ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.1', 'u': 'https://uol.com.br'},
    {'t': 'TV Garden — Globo 3D Mundo', 'c': 'TV Mundo', 'b': 'MUNDO 3D', 'n': '9.9', 'u': 'https://tv.garden'},
    {'t': 'TV Garden — Canais Internacionais', 'c': 'TV Mundo', 'b': 'GLOBAL', 'n': '9.7', 'u': 'https://tv.garden'},
  ];

  void som(WebViewController c) => c.runJavaScript("document.querySelectorAll('video,audio').forEach(v=>{v.muted=false;v.volume=1.0;});");

  void abrir(Map<String, String> item) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    late final WebViewController c;
    c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36')
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) { som(c); if (mounted) setState(() => carregando = false); }))
      ..loadRequest(Uri.parse(item['u']!));
    setState(() { tocando = item; ctrl = c; carregando = true; });
  }

  void fechar() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    setState(() { tocando = null; ctrl = null; });
  }

  void pix() {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF141622),
      title: const Text('Assinatura Pix SineGo', style: TextStyle(color: Colors.white)),
      content: const Text('Plano VIP: R\$ 29,90/mês\nChave Pix: charley_lucas@hotmail.com', style: TextStyle(color: Colors.greenAccent)),
      actions: [TextButton(onPressed: () { Clipboard.setData(const ClipboardData(text: 'charley_lucas@hotmail.com')); Navigator.pop(ctx); }, child: const Text('Copiar Pix'))],
    ));
  }

  void adm() {
    final t = TextEditingController(), u = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF141622),
      title: const Text('ADM — Adicionar', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: t, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Nome')), TextField(controller: u, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Link'))]),
      actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: () { if (t.text.isNotEmpty && u.text.isNotEmpty) { setState(() => itens.insert(0, {'t': t.text.trim(), 'c': 'Esportes', 'b': 'NOVO', 'n': '9.9', 'u': u.text.trim()})); Navigator.pop(ctx); } }, child: const Text('Salvar', style: TextStyle(color: Colors.white)))],
    ));
  }

  Widget card(Map<String, String> item) => GestureDetector(
    onTap: () => abrir(item),
    child: Container(
      width: 145, margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(colors: [Color(0xFF1E293B), Color(0xFF0E1018)]), border: Border.all(color: Colors.white12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFE50914), borderRadius: BorderRadius.circular(4)), child: Text(item['b']!, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white))),
          Text('★ ${item['n']}', style: const TextStyle(fontSize: 11, color: Color(0xFFFFB800))),
        ]),
        const Spacer(),
        Center(child: Icon(item['c'] == 'Esportes' ? Icons.sports_soccer : item['c'] == 'TV Mundo' ? Icons.public : Icons.movie, size: 38, color: Colors.white70)),
        const Spacer(),
        Text(item['t']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
      ]),
    ),
  );

  Widget row(String tit, String cat) {
    final l = itens.where((e) => e['c'] == cat).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Text(tit, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white))),
      SizedBox(height: 175, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: l.length, itemBuilder: (_, i) => card(l[i]))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (tocando != null && ctrl != null) {
      return Scaffold(backgroundColor: Colors.black, appBar: AppBar(backgroundColor: Colors.black, leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: fechar), title: Text(tocando!['t']!, style: const TextStyle(fontSize: 15, color: Colors.white)), actions: [IconButton(icon: const Icon(Icons.volume_up, color: Colors.greenAccent), onPressed: () => som(ctrl!))]), body: Stack(children: [WebViewWidget(controller: ctrl!), if (carregando) const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)))]));
    }
