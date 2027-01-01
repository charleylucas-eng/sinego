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
  Map<String, String>? tocando;
  WebViewController? ctrl;
  bool carregando = false;
  final abas = ['Início', 'Esportes', 'TV Aberta', 'Filmes', 'Séries'];

  final List<Map<String, String>> itens = [
    {'t': 'SportyNet Brasil 24H', 'c': 'Esportes', 'b': 'AO VIVO', 'n': '9.9', 'u': 'https://pluto.tv/br/watch/live-tv/32559/'},
    {'t': 'Pluto TV Esportes', 'c': 'Esportes', 'b': '24H ESPORTE', 'n': '9.8', 'u': 'https://pluto.tv/br/watch/live-tv/31197/'},
    {'t': 'FIFA+ Futebol Mundial', 'c': 'Esportes', 'b': 'MUNDIAL', 'n': '9.8', 'u': 'https://pluto.tv/br/watch/live-tv/31368/'},
    {'t': 'TBC Goianão ao Vivo', 'c': 'Esportes', 'b': 'ESTADUAL GO', 'n': '9.7', 'u': 'https://www.tbcflix.com.br/ao-vivo'},
    {'t': 'Super FGF TV Goiás', 'c': 'Esportes', 'b': 'REGIONAL', 'n': '9.6', 'u': 'https://www.youtube.com/@fgftvgo/streams'},
    {'t': 'CazéTV ao Vivo', 'c': 'Esportes', 'b': 'NACIONAL', 'n': '10.0', 'u': 'https://youtube.com'},
    {'t': 'Canal GOAT ao Vivo', 'c': 'Esportes', 'b': 'JOGOS', 'n': '9.7', 'u': 'https://canalgoat.com.br/'},
    {'t': 'Grade Esportes & Lutas', 'c': 'Esportes', 'b': 'UFC • NFL', 'n': '9.6', 'u': 'https://pluto.tv/br/watch/live-tv/category/esportes-br/'},
    {'t': 'SBT ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.2', 'u': 'https://sbt.com.br'},
    {'t': 'Band ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.1', 'u': 'https://uol.com.br'},
    {'t': 'Pluto TV Cine Sucessos', 'c': 'Filmes', 'b': 'DUBLADO', 'n': '9.4', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Séries', 'c': 'Séries', 'b': '24H', 'n': '9.5', 'u': 'https://pluto.tv'},
  ];

  void abrir(Map<String, String> item) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    final c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36')
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) { if (mounted) setState(() => carregando = false); }))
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
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF141622),
      title: const Text('ADM — Novo Canal Esporte', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: t, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Nome')), TextField(controller: u, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Link'))]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: () { if (t.text.isNotEmpty && u.text.isNotEmpty) { setState(() => itens.insert(0, {'t': t.text.trim(), 'c': 'Esportes', 'b': 'AO VIVO', 'n': '9.9', 'u': u.text.trim()})); Navigator.pop(ctx); } }, child: const Text('Salvar', style: TextStyle(color: Colors.white))),
      ],
    ));
  }

  Widget card(Map<String, String> item) => GestureDetector(
    onTap: () => abrir(item),
    child: Container(
      width: 145, margin: const EdgeInsets.only(right: 12), padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(colors: [Color(0xFF1E293B), Color(0xFF0E1018)]), border: Border.all(color: Colors.white12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFE50914), borderRadius: BorderRadius.circular(4)), child: Text(item['b']!, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white))),
          Text('★ ${item['n']}', style: const TextStyle(fontSize: 11, color: Color(0xFFFFB800))),
        ]),
        const Spacer(),
        Center(child: Icon(item['c'] == 'Esportes' ? Icons.sports_soccer : Icons.live_tv, size: 40, color: Colors.white70)),
        const Spacer(),
        Text(item['t']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
      ]),
    ),
  );

  Widget fileira(String tit, String cat) {
    final l = itens.where((e) => e['c'] == cat).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Text(tit, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white))),
      SizedBox(height: 175, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: l.length, itemBuilder: (_, i) => card(l[i]))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    if (tocando != null && ctrl != null) {
      return Scaffold(backgroundColor: Colors.black, appBar: AppBar(backgroundColor: Colors.black, leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: fechar), title: Text(tocando!['t']!, style: const TextStyle(fontSize: 15, color: Colors.white))), body: Stack(children: [WebViewWidget(controller: ctrl!), if (carregando) const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)))]));
    }
    final top = itens.first;
    final cat = abas[aba];
    final filt = cat == 'Início' ? itens : itens.where((e) => e['c'] == cat).toList();
    return Scaffold(
      backgroundColor: const Color(0xFF08090E),
      appBar: AppBar(backgroundColor: const Color(0xFF08090E), title: const Row(children: [Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 26), SizedBox(width: 8), Text('SineGo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Colors.white))]), actions: [TextButton(onPressed: adm, child: const Text('+ ADM', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)))]),
      body: aba == 0
          ? SingleChildScrollView(padding: const EdgeInsets.only(bottom: 20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(margin: const EdgeInsets.all(16), padding: const EdgeInsets.all(18), decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: const LinearGradient(colors: [Color(0xFF7F1D1D), Color(0xFF141622)])), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(top['t']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 12),
                ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: () => abrir(top), icon: const Icon(Icons.play_arrow, color: Colors.white), label: const Text('ASSISTIR AO VIVO', style: TextStyle(color: Colors.white))),
              ])),
              fileira('⚽ Esportes ao Vivo', 'Esportes'),
              fileira('📺 TV Aberta', 'TV Aberta'),
              fileira('🎬 Filmes', 'Filmes'),
              fileira('🍿 Séries', 'Séries'),
            ]))
          : GridView.builder(padding: const EdgeInsets.all(16), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.85, crossAxisSpacing: 12, mainAxisSpacing: 12), itemCount: filt.length, itemBuilder: (_, i) => card(filt[i])),
      bottomNavigationBar: BottomNavigationBar(currentIndex: aba, onTap: (i) => setState(() => aba = i), backgroundColor: const Color(0xFF0E1018), selectedItemColor: const Color(0xFFE50914), unselectedItemColor: Colors.white54, type: BottomNavigationBarType.fixed, items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'),
        BottomNavigationBarItem(icon: Icon(Icons.sports_soccer), label: 'Esportes'),
        BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: 'TV Aberta'),
        BottomNavigationBarItem(icon: Icon(Icons.movie), label: 'Filmes'),
        BottomNavigationBarItem(icon: Icon(Icons.tv), label: 'Séries'),
      ]),
    );
  }
}
