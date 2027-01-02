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
    return Scaffold(backgroundColor: const Color(0xFF08090E), body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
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
    ]))));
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
    {'t': 'SportyNet & Esportes', 'c': 'Esportes', 'b': 'AO VIVO', 'n': '9.9', 'i': 'https://unsplash.com', 'u': 'https://pluto.tv'},
    {'t': 'FIFA+ Futebol Mundial', 'c': 'Esportes', 'b': 'MUNDIAL', 'n': '9.8', 'i': 'https://unsplash.com', 'u': 'https://pluto.tv'},
    {'t': 'TBC Goianão ao Vivo', 'c': 'Esportes', 'b': 'GOIÁS', 'n': '9.7', 'i': 'https://unsplash.com', 'u': 'https://tbcflix.com.br'},
    {'t': 'Canal GOAT Jogos', 'c': 'Esportes', 'b': 'JOGOS', 'n': '9.8', 'i': 'https://unsplash.com', 'u': 'https://canalgoat.com.br'},
    {'t': 'Red Bull TV Esportes', 'c': 'Esportes', 'b': 'RADICAL', 'n': '9.5', 'i': 'https://unsplash.com', 'u': 'https://redbull.com'},
    {'t': 'Cine Sucessos & Ação', 'c': 'Filmes', 'b': 'DUBLADO', 'n': '9.7', 'i': 'https://unsplash.com', 'u': 'https://pluto.tv'},
    {'t': 'NetMovies Cinema Grátis', 'c': 'Filmes', 'b': 'CATÁLOGO', 'n': '9.5', 'i': 'https://unsplash.com', 'u': 'https://netmovies.com.br'},
    {'t': 'Runtime Filmes Brasil', 'c': 'Filmes', 'b': 'FULL HD', 'n': '9.6', 'i': 'https://unsplash.com', 'u': 'https://runtime.tv'},
    {'t': 'Pluto TV Séries 24H', 'c': 'Séries', 'b': 'MARATONA', 'n': '9.7', 'i': 'https://unsplash.com', 'u': 'https://pluto.tv'},
    {'t': 'Runtime Séries & Drama', 'c': 'Séries', 'b': 'DUBLADO', 'n': '9.5', 'i': 'https://unsplash.com', 'u': 'https://runtime.tv'},
    {'t': 'Viki Doramas & Séries', 'c': 'Séries', 'b': 'DORAMAS', 'n': '9.8', 'i': 'https://unsplash.com', 'u': 'https://viki.com'},
    {'t': 'SBT ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.4', 'i': 'https://unsplash.com', 'u': 'https://sbt.com.br'},
    {'t': 'Band ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.3', 'i': 'https://unsplash.com', 'u': 'https://uol.com.br'},
    {'t': 'Record News / R7 Live', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.2', 'i': 'https://unsplash.com', 'u': 'https://r7.com'},
    {'t': 'TV Brasil ao Vivo', 'c': 'TV Aberta', 'b': 'NACIONAL', 'n': '9.1', 'i': 'https://unsplash.com', 'u': 'https://ebc.com.br'},
    {'t': 'TV Garden Globo 3D', 'c': 'TV Mundo', 'b': 'MUNDO 3D', 'n': '9.9', 'i': 'https://unsplash.com', 'u': 'https://tv.garden'},
  ];

  void rodarScripts(WebViewController c, String cat) {
    c.runJavaScript("document.querySelectorAll('video,audio').forEach(v=>{v.muted=false;v.volume=1.0;});");
    if (cat == 'Esportes') c.runJavaScript("setTimeout(()=>{document.querySelectorAll('a,button,span').forEach(el=>{if(el.innerText&&el.innerText.trim()==='Esportes')el.click();});},2500);");
  }

  void abrir(Map<String, String> item) {
    SystemChrome.setPreferredOrientations(item['c'] == 'TV Mundo' ? [DeviceOrientation.portraitUp] : [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    late final WebViewController c;
    c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36')
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) => rodarScripts(c, item['c']!)))
      ..loadRequest(Uri.parse(item['u']!));
    setState(() { tocando = item; ctrl = c; });
  }

  void fechar() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    setState(() { tocando = null; ctrl = null; });
  }

  void pix() => showDialog(context: context, builder: (ctx) => AlertDialog(backgroundColor: const Color(0xFF141622), title: const Text('Assinatura Pix SineGo', style: TextStyle(color: Colors.white)), content: const Text('Plano VIP: R\$ 29,90/mês\nPix: charley_lucas@hotmail.com', style: TextStyle(color: Colors.greenAccent)), actions: [TextButton(onPressed: () { Clipboard.setData(const ClipboardData(text: 'charley_lucas@hotmail.com')); Navigator.pop(ctx); }, child: const Text('Copiar Pix'))]));

  void adm() {
    final t = TextEditingController(), u = TextEditingController(), iCtrl = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(backgroundColor: const Color(0xFF141622), title: const Text('ADM — Novo Cartaz', style: TextStyle(color: Colors.white)), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: t, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Nome')), TextField(controller: u, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Link')), TextField(controller: iCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Capa (URL)'))]), actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: () { if (t.text.isNotEmpty && u.text.isNotEmpty) { setState(() => itens.insert(0, {'t': t.text.trim(), 'c': 'Esportes', 'b': 'NOVO', 'n': '9.9', 'i': iCtrl.text.trim().isNotEmpty ? iCtrl.text.trim() : 'https://unsplash.com', 'u': u.text.trim()})); Navigator.pop(ctx); } }, child: const Text('Salvar', style: TextStyle(color: Colors.white)))]));
  }

  Widget card(Map<String, String> item) => GestureDetector(onTap: () => abrir(item), child: Container(width: 145, margin: const EdgeInsets.only(right: 12), decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: const Color(0xFF141622), border: Border.all(color: Colors.white12)), clipBehavior: Clip.antiAlias, child: Stack(fit: StackFit.expand, children: [
    Image.network(item['i'] ?? '', fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF1E293B))),
    Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black45, Colors.black87]))),
    Padding(padding: const EdgeInsets.all(8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), color: const Color(0xFFE50914), child: Text(item['b']!, style: const TextStyle(fontSize: 8, color: Colors.white))), Text('★ ${item['n']}', style: const TextStyle(fontSize: 11, color: Colors.amber))]),
      const Spacer(),
      Text(item['t']!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white)),
    ])),
  ])));

  Widget row(String tit, String cat) {
    final l = itens.where((e) => e['c'] == cat).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 8), child: Text(tit, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white))), SizedBox(height: 175, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: l.length, itemBuilder: (ctx, i) => card(l[i])))]);
  }
      if (tocando != null && ctrl != null) return Scaffold(backgroundColor: Colors.black, appBar: AppBar(backgroundColor: Colors.black, leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: fechar), title: Text(tocando!['t']!, style: const TextStyle(fontSize: 14, color: Colors.white)), actions: [IconButton(icon: const Icon(Icons.volume_up, color: Colors.greenAccent), onPressed: () => rodarScripts(ctrl!, tocando!['c']!))]), body: WebViewWidget(controller: ctrl!));
    final top = itens.first, cat = abas[aba], filt = cat == 'Início' ? itens : itens.where((e) => e['c'] == cat).toList();
    return Scaffold(backgroundColor: const Color(0xFF08090E), appBar: AppBar(backgroundColor: const Color(0xFF08090E), title: const Text('SineGo', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFE50914))), actions: [IconButton(icon: const Icon(Icons.pix, color: Colors.greenAccent), onPressed: pix), TextButton(onPressed: adm, child: const Text('+ ADM', style: TextStyle(color: Colors.amber)))]), body: Column(children: [
      SizedBox(height: 38, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), itemCount: abas.length, itemBuilder: (ctx, i) => GestureDetector(onTap: () => setState(() => aba = i), child: Container(margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3), padding: const EdgeInsets.symmetric(horizontal: 12), alignment: Alignment.center, decoration: BoxDecoration(color: aba == i ? const Color(0xFFE50914) : const Color(0xFF141622), borderRadius: BorderRadius.circular(16)), child: Text(abas[i], style: const TextStyle(color: Colors.white, fontSize: 12)))))),
      Expanded(child: aba == 0 ? ListView(children: [
        Container(margin: const EdgeInsets.all(16), height: 140, decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), image: DecorationImage(image: NetworkImage(top['i']!), fit: BoxFit.cover)), child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: const LinearGradient(colors: [Colors.black87, Colors.transparent])), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: Text(top['t']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: () => abrir(top), child: const Text('ASSISTIR', style: TextStyle(color: Colors.white)))]))),
        row('⚽ Esportes ao Vivo', 'Esportes'), row('🎬 Filmes & Cartazes', 'Filmes'), row('🍿 Séries & Doramas', 'Séries'), row('📺 TV Aberta', 'TV Aberta'), row('🌍 TV Mundo (Globo 3D)', 'TV Mundo'),
      ]) : GridView.builder(padding: const EdgeInsets.all(16), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.78, crossAxisSpacing: 12, mainAxisSpacing: 12), itemCount: filt.length, itemBuilder: (ctx, i) => card(filt[i]))),
    ]), bottomNavigationBar: BottomNavigationBar(currentIndex: aba > 4 ? 0 : aba, onTap: (i) => setState(() => aba = i), backgroundColor: const Color(0xFF0E1018), selectedItemColor: const Color(0xFFE50914), unselectedItemColor: Colors.white54, type: BottomNavigationBarType.fixed, items: const [BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'), BottomNavigationBarItem(icon: Icon(Icons.sports_soccer), label: 'Esportes'), BottomNavigationBarItem(icon: Icon(Icons.movie), label: 'Filmes'), BottomNavigationBarItem(icon: Icon(Icons.tv), label: 'Séries'), BottomNavigationBarItem(icon: Icon(Icons.live_tv), label: 'TV Aberta')]));
  }
}

