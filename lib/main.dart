import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: LoginScreen()));

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final e = TextEditingController(), s = TextEditingController();
    void go() => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SineGoHome()));
    return Scaffold(
      backgroundColor: const Color(0xFF08090E),
      body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 60),
        const Text('SineGo', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
        const SizedBox(height: 16),
        TextField(controller: e, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'E-mail', filled: true, fillColor: Color(0xFF141622))),
        const SizedBox(height: 10),
        TextField(controller: s, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Senha', filled: true, fillColor: Color(0xFF141622))),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, height: 46, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: go, child: const Text('ENTRAR', style: TextStyle(color: Colors.white)))),
        const SizedBox(height: 8),
        SizedBox(width: double.infinity, height: 44, child: OutlinedButton(onPressed: go, child: const Text('TESTAR 5 DIAS GRÁTIS', style: TextStyle(color: Colors.greenAccent)))),
      ]))),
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
  final abas = ['Início', 'Esportes', 'Filmes', 'Séries', 'TV Aberta', 'TV Mundo'];

  final List<Map<String, String>> itens = [
    // === ESPORTES AO VIVO (Direto na grade esportiva, sem filmes) ===
    {'t': 'Grade Esportes & SportyNet', 'c': 'Esportes', 'b': 'AO VIVO 24H', 'n': '9.9', 'k': '0xFF14532D', 'u': 'https://pluto.tv'},
    {'t': 'CazéTV — Jogos ao Vivo', 'c': 'Esportes', 'b': 'NACIONAL', 'n': '10.0', 'k': '0xFF991B1B', 'u': 'https://youtube.com'},
    {'t': 'Canal GOAT — Futebol ao Vivo', 'c': 'Esportes', 'b': 'JOGOS', 'n': '9.8', 'k': '0xFF3F6212', 'u': 'https://canalgoat.com.br'},
    {'t': 'TBC Goianão ao Vivo', 'c': 'Esportes', 'b': 'ESTADUAL GO', 'n': '9.7', 'k': '0xFF065F46', 'u': 'https://tbcflix.com.br'},
    {'t': 'Super FGF TV Goiás', 'c': 'Esportes', 'b': 'REGIONAL GO', 'n': '9.6', 'k': '0xFF166534', 'u': 'https://youtube.com'},
    {'t': 'Red Bull TV Esportes', 'c': 'Esportes', 'b': 'MUNDIAL HD', 'n': '9.5', 'k': '0xFF1E3A8A', 'u': 'https://redbull.com'},
    {'t': 'ge / Globo Esporte ao Vivo', 'c': 'Esportes', 'b': 'ESPORTES', 'n': '9.6', 'k': '0xFF15803D', 'u': 'https://globo.com'},

    // === FILMES (Com Cartazes Temáticos) ===
    {'t': 'Cine Sucessos & Ação', 'c': 'Filmes', 'b': 'DUBLADO HD', 'n': '9.7', 'k': '0xFF7F1D1D', 'u': 'https://pluto.tv'},
    {'t': 'NetMovies Cinema Grátis', 'c': 'Filmes', 'b': 'CATÁLOGO', 'n': '9.5', 'k': '0xFF4C1D95', 'u': 'https://netmovies.com.br'},
    {'t': 'Runtime Filmes Brasil', 'c': 'Filmes', 'b': 'FULL HD', 'n': '9.6', 'k': '0xFF831843', 'u': 'https://runtime.tv'},
    {'t': 'Plex Filmes On Demand', 'c': 'Filmes', 'b': 'GRÁTIS HD', 'n': '9.4', 'k': '0xFF1E3A8A', 'u': 'https://plex.tv'},
    {'t': 'Libreflix Cinema Aberto', 'c': 'Filmes', 'b': 'NACIONAL', 'n': '9.3', 'k': '0xFF78350F', 'u': 'https://libreflix.org'},

    // === SÉRIES (Completas e Variadas) ===
    {'t': 'Pluto TV Séries 24H', 'c': 'Séries', 'b': 'MARATONA', 'n': '9.7', 'k': '0xFF0F766E', 'u': 'https://pluto.tv'},
    {'t': 'Runtime Séries & Drama', 'c': 'Séries', 'b': 'DUBLADO', 'n': '9.5', 'k': '0xFF312E81', 'u': 'https://runtime.tv'},
    {'t': 'Plex Séries Completas', 'c': 'Séries', 'b': 'TEMPORADAS', 'n': '9.6', 'k': '0xFF1E293B', 'u': 'https://plex.tv'},
    {'t': 'Viki Doramas & Séries', 'c': 'Séries', 'b': 'DORAMAS', 'n': '9.8', 'k': '0xFF86198F', 'u': 'https://viki.com'},
    {'t': 'Crunchyroll Animes & Séries', 'c': 'Séries', 'b': 'ANIMES', 'n': '9.9', 'k': '0xFF9A3412', 'u': 'https://crunchyroll.com'},

    // === TV ABERTA (Canais Nacionais e Regionais) ===
    {'t': 'SBT ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA HD', 'n': '9.4', 'k': '0xFF1E3A8A', 'u': 'https://sbt.com.br'},
    {'t': 'Band ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA HD', 'n': '9.3', 'k': '0xFF15803D', 'u': 'https://uol.com.br'},
    {'t': 'Record / PlayPlus Ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA HD', 'n': '9.2', 'k': '0xFF7F1D1D', 'u': 'https://playplus.com'},
    {'t': 'RedeTV! ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA HD', 'n': '9.0', 'k': '0xFF312E81', 'u': 'https://uol.com.br'},
    {'t': 'TV Cultura ao Vivo', 'c': 'TV Aberta', 'b': 'CULTURA', 'n': '9.3', 'k': '0xFF0F766E', 'u': 'https://uol.com.br'},
    {'t': 'TV Brasil ao Vivo', 'c': 'TV Aberta', 'b': 'NACIONAL', 'n': '9.1', 'k': '0xFF3F6212', 'u': 'https://ebc.com.br'},
    {'t': 'CNN Brasil ao Vivo', 'c': 'TV Aberta', 'b': 'NOTÍCIAS 24H', 'n': '9.5', 'k': '0xFF991B1B', 'u': 'https://youtube.com'},

    // === TV MUNDO (Canais Internacionais) ===
    {'t': 'TV Garden Globo 3D', 'c': 'TV Mundo', 'b': 'MUNDO 3D', 'n': '9.9', 'k': '0xFF0369A1', 'u': 'https://tv.garden'},
    {'t': 'Pluto TV Canais Ao Vivo', 'c': 'TV Mundo', 'b': '+100 CANAIS', 'n': '9.8', 'k': '0xFF4338CA', 'u': 'https://pluto.tv'},
    {'t': 'Plex Live TV Global', 'c': 'TV Mundo', 'b': 'INTERNACIONAL', 'n': '9.6', 'k': '0xFF0F766E', 'u': 'https://plex.tv'},
    {'t': 'Samsung TV Plus Web', 'c': 'TV Mundo', 'b': 'CANAIS FAST', 'n': '9.7', 'k': '0xFF1D4ED8', 'u': 'https://samsungtvplus.com'},
  ];

  void som(WebViewController c) => c.runJavaScript("document.querySelectorAll('video,audio').forEach(v=>{v.muted=false;v.volume=1.0;});");

  void abrir(Map<String, String> item) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    late final WebViewController c;
    c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36')
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) => som(c)))
      ..loadRequest(Uri.parse(item['u']!));
    setState(() { tocando = item; ctrl = c; });
  }

  void fechar() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    setState(() { tocando = null; ctrl = null; });
  }

  void pix() => showDialog(context: context, builder: (ctx) => AlertDialog(backgroundColor: const Color(0xFF141622), title: const Text('Assinatura Pix SineGo', style: TextStyle(color: Colors.white)), content: const Text('Plano VIP: R\$ 29,90/mês\nPix: charley_lucas@hotmail.com', style: TextStyle(color: Colors.greenAccent)), actions: [TextButton(onPressed: () { Clipboard.setData(const ClipboardData(text: 'charley_lucas@hotmail.com')); Navigator.pop(ctx); }, child: const Text('Copiar Pix'))]));

  void adm() {
    final t = TextEditingController(), u = TextEditingController();
    String cat = 'Filmes';
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setD) => AlertDialog(
      backgroundColor: const Color(0xFF141622),
      title: const Text('ADM — Adicionar Cartaz', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: t, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Nome do Filme / Série / Canal')),
        Wrap(spacing: 4, children: ['Esportes', 'Filmes', 'Séries', 'TV Aberta', 'TV Mundo'].map((op) => ChoiceChip(label: Text(op, style: const TextStyle(fontSize: 10)), selected: cat == op, selectedColor: const Color(0xFFE50914), onSelected: (_) => setD(() => cat = op))).toList()),
        TextField(controller: u, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Link (https://...)')),
      ]),
      actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: () { if (t.text.isNotEmpty && u.text.isNotEmpty) { setState(() => itens.insert(0, {'t': t.text.trim(), 'c': cat, 'b': 'NOVO HD', 'n': '9.9', 'k': '0xFF7F1D1D', 'u': u.text.trim()})); Navigator.pop(ctx); } }, child: const Text('Salvar', style: TextStyle(color: Colors.white)))],
    )));
  }

  Widget card(Map<String, String> item) {
    final cor = int.tryParse(item['k'] ?? '0xFF1E293B') ?? 0xFF1E293B;
    return GestureDetector(onTap: () => abrir(item), child: Container(
      width: 145, margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(cor), const Color(0xFF0A0C12)]), border: Border.all(color: Colors.white12)),
