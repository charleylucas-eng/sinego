import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: SineGoHome()));

class SineGoHome extends StatefulWidget {
  const SineGoHome({super.key});
  @override
  State<SineGoHome> createState() => _SineGoHomeState();
}

class _SineGoHomeState extends State<SineGoHome> {
  int aba = 0;
  String busca = '';
  Map<String, String>? tocando;
  WebViewController? ctrl;
  bool carregando = false;

  final List<String> abas = ['Início', 'Filmes', 'Séries', 'Esportes', 'TV Aberta'];

  final List<Map<String, String>> itens = [
    // === FILMES ===
    {'t': 'Pluto TV Cine Sucessos', 'c': 'Filmes', 'g': 'Ação & Sucessos', 'b': 'DUBLADO • HD', 'n': '9.6', 'cor': '0xFF4C1D95', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Filmes Ação', 'c': 'Filmes', 'g': 'Ação & Aventura', 'b': 'DUBLADO • 24H', 'n': '9.5', 'cor': '0xFF831843', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Cine Terror', 'c': 'Filmes', 'g': 'Terror & Suspense', 'b': 'DUBLADO • HD', 'n': '9.3', 'cor': '0xFF1F2937', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Cine Comédia', 'c': 'Filmes', 'g': 'Comédia', 'b': 'DUBLADO • 24H', 'n': '9.2', 'cor': '0xFF78350F', 'u': 'https://pluto.tv'},
    {'t': 'NetMovies Catálogo Grátis', 'c': 'Filmes', 'g': 'On Demand', 'b': 'CATÁLOGO', 'n': '9.4', 'cor': '0xFF1E3A8A', 'u': 'https://netmovies.com.br'},
    {'t': 'Runtime Filmes Brasil', 'c': 'Filmes', 'g': 'Cinema 24h', 'b': 'FULL HD', 'n': '9.5', 'cor': '0xFF7F1D1D', 'u': 'https://runtime.tv'},

    // === SÉRIES ===
    {'t': 'Pluto TV Séries Policiais', 'c': 'Séries', 'g': 'Ação & Crime', 'b': 'MARATONA 24H', 'n': '9.7', 'cor': '0xFF0F766E', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Séries Drama', 'c': 'Séries', 'g': 'Drama & Suspense', 'b': 'DUBLADO • HD', 'n': '9.5', 'cor': '0xFF312E81', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Ficção Científica', 'c': 'Séries', 'g': 'Sci-Fi & Fantasia', 'b': 'SÉRIES 24H', 'n': '9.4', 'cor': '0xFF1E293B', 'u': 'https://pluto.tv'},
    {'t': 'Runtime Séries Brasil', 'c': 'Séries', 'g': 'Temporadas', 'b': 'ON DEMAND', 'n': '9.6', 'cor': '0xFF3F6212', 'u': 'https://runtime.tv'},

    // === ESPORTES ===
    {'t': 'SportyNet Brasil 24H', 'c': 'Esportes', 'g': 'Futebol Nacional/Int.', 'b': 'AO VIVO', 'n': '9.9', 'cor': '0xFF14532D', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Esportes', 'c': 'Esportes', 'g': 'Esportes 24h', 'b': '24H ESPORTE', 'n': '9.8', 'cor': '0xFF065F46', 'u': 'https://pluto.tv'},
    {'t': 'FIFA+ Futebol Mundial', 'c': 'Esportes', 'g': 'Mundial FIFA', 'b': 'MUNDIAL', 'n': '9.8', 'cor': '0xFF1E40AF', 'u': 'https://pluto.tv'},
    {'t': 'TBC Goianão ao Vivo', 'c': 'Esportes', 'g': 'Estadual Goiás', 'b': 'ESTADUAL GO', 'n': '9.7', 'cor': '0xFF15803D', 'u': 'https://tbcflix.com.br'},
    {'t': 'Super FGF TV Goiás', 'c': 'Esportes', 'g': 'Regional Goiás', 'b': 'REGIONAL', 'n': '9.6', 'cor': '0xFF166534', 'u': 'https://youtube.com'},
    {'t': 'CazéTV ao Vivo', 'c': 'Esportes', 'g': 'Brasileirão & Copas', 'b': 'NACIONAL', 'n': '10.0', 'cor': '0xFF991B1B', 'u': 'https://youtube.com'},
    {'t': 'Canal GOAT ao Vivo', 'c': 'Esportes', 'g': 'Jogos ao Vivo', 'b': 'JOGOS', 'n': '9.7', 'cor': '0xFF365314', 'u': 'https://canalgoat.com.br'},

    // === TV ABERTA ===
    {'t': 'SBT ao Vivo', 'c': 'TV Aberta', 'g': 'Sinal Nacional', 'b': 'ABERTA', 'n': '9.2', 'cor': '0xFF1E293B', 'u': 'https://sbt.com.br'},
    {'t': 'Band ao Vivo', 'c': 'TV Aberta', 'g': 'Sinal Nacional', 'b': 'ABERTA', 'n': '9.1', 'cor': '0xFF334155', 'u': 'https://uol.com.br'},
  ];

  void ativarSomAutomatico(WebViewController c) {
    c.runJavaScript('''
      setInterval(function() {
        document.querySelectorAll('video, audio').forEach(function(v) {
          v.muted = false;
          v.volume = 1.0;
        });
        var btns = document.querySelectorAll('[aria-label*="Unmute"], [aria-label*="Ativar som"], [title*="Unmute"], .mute-btn');
        btns.forEach(function(b) { b.click(); });
      }, 1500);
    ''');
  }

  void abrir(Map<String, String> item) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    late final WebViewController c;
    c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36')
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) {
        ativarSomAutomatico(c);
        if (mounted) setState(() => carregando = false);
      }))
      ..loadRequest(Uri.parse(item['u']!));
    setState(() { tocando = item; ctrl = c; carregando = true; });
  }

  void fechar() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    setState(() { tocando = null; ctrl = null; });
  }

  void adm() {
    final t = TextEditingController(), u = TextEditingController();
    String cat = 'Filmes';
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDlg) => AlertDialog(
      backgroundColor: const Color(0xFF141622),
      title: const Text('ADM — Adicionar Conteúdo', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: t, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Título do Filme / Série / Canal')),
        const SizedBox(height: 8),
        Wrap(spacing: 6, children: ['Filmes', 'Séries', 'Esportes', 'TV Aberta'].map((op) => ChoiceChip(
          label: Text(op, style: const TextStyle(fontSize: 12)),
          selected: cat == op,
          selectedColor: const Color(0xFFE50914),
          onSelected: (_) => setDlg(() => cat = op),
        )).toList()),
        TextField(controller: u, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Link da Transmissão (https://...)')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: () {
          if (t.text.isNotEmpty && u.text.isNotEmpty) {
            setState(() => itens.insert(0, {'t': t.text.trim(), 'c': cat, 'g': 'Novo', 'b': 'HD • NOVO', 'n': '9.9', 'cor': '0xFF7F1D1D', 'u': u.text.trim()}));
            Navigator.pop(ctx);
          }
        }, child: const Text('Salvar', style: TextStyle(color: Colors.white))),
      ],
    )));
  }

  Widget card(Map<String, String> item) {
    final corHex = int.tryParse(item['cor'] ?? '0xFF1E293B') ?? 0xFF1E293B;
    return GestureDetector(
      onTap: () => abrir(item),
      child: Container(
        width: 145, margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(corHex), const Color(0xFF0A0C12)]),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFE50914), borderRadius: BorderRadius.circular(4)), child: Text(item['b'] ?? 'HD', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white))),
            Text('★ ${item['n']}', style: const TextStyle(fontSize: 11, color: Color(0xFFFFB800))),
          ]),
          const Spacer(),
          Center(child: Icon(item['c'] == 'Esportes' ? Icons.sports_soccer : item['c'] == 'Filmes' ? Icons.movie_creation_outlined : item['c'] == 'Séries' ? Icons.video_library_outlined : Icons.live_tv, size: 38, color: Colors.white70)),
          const Spacer(),
          Text(item['t']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 2),
          Text(item['g'] ?? item['c']!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: Colors.white60)),
        ]),
      ),
    );
  }

  Widget fileira(String tit, String cat) {
    final l = itens.where((e) => e['c'] == cat).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(tit, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
        GestureDetector(onTap: () => setState(() => aba = abas.indexOf(cat)), child: const Text('Ver mais >', style: TextStyle(fontSize: 12, color: Color(0xFFE50914), fontWeight: FontWeight.bold))),
      ])),
      SizedBox(height: 185, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: l.length, itemBuilder: (_, i) => card(l[i]))),
    ]);
