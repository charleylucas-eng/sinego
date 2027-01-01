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
  final emailCtrl = TextEditingController();
  final senhaCtrl = TextEditingController();

  void entrar({bool testeGratis = false}) {
    if (!testeGratis && (emailCtrl.text.isEmpty || senhaCtrl.text.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha e-mail e senha ou clique em Teste Grátis.')));
      return;
    }
    final isAdm = emailCtrl.text.trim().toLowerCase() == 'charley_lucas@hotmail.com';
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SineGoHome(isAdmin: isAdm)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF08090E),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(children: [
              const Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 64),
              const SizedBox(height: 10),
              const Text('SineGo', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white)),
              const Text('Filmes, Séries, TV Mundo e Esportes ao Vivo', style: TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 28),
              TextField(controller: emailCtrl, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'E-mail', filled: true, fillColor: const Color(0xFF141622), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 12),
              TextField(controller: senhaCtrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Senha', filled: true, fillColor: const Color(0xFF141622), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 18),
              SizedBox(width: double.infinity, height: 48, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)), onPressed: () => entrar(), child: const Text('ENTRAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, height: 46, child: OutlinedButton(style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.greenAccent)), onPressed: () => entrar(testeGratis: true), child: const Text('TESTAR 5 DIAS GRÁTIS', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)))),
            ]),
          ),
        ),
      ),
    );
  }
}

class SineGoHome extends StatefulWidget {
  final bool isAdmin;
  const SineGoHome({super.key, this.isAdmin = false});
  @override
  State<SineGoHome> createState() => _SineGoHomeState();
}

class _SineGoHomeState extends State<SineGoHome> {
  int aba = 0;
  String busca = '';
  Map<String, String>? tocando;
  WebViewController? ctrl;
  bool carregando = false;

  final abas = ['Início', 'Esportes', 'Filmes', 'Séries', 'TV Aberta', 'TV Mundo'];

  final List<Map<String, String>> itens = [
    // Esportes ao Vivo
    {'t': 'SportyNet Brasil 24H', 'c': 'Esportes', 'b': 'AO VIVO', 'n': '9.9', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Esportes', 'c': 'Esportes', 'b': '24H ESPORTE', 'n': '9.8', 'u': 'https://pluto.tv'},
    {'t': 'FIFA+ Futebol Mundial', 'c': 'Esportes', 'b': 'MUNDIAL', 'n': '9.8', 'u': 'https://pluto.tv'},
    {'t': 'TBC Goianão ao Vivo', 'c': 'Esportes', 'b': 'ESTADUAL GO', 'n': '9.7', 'u': 'https://tbcflix.com.br'},
    {'t': 'Super FGF TV Goiás', 'c': 'Esportes', 'b': 'REGIONAL', 'n': '9.6', 'u': 'https://youtube.com'},
    {'t': 'CazéTV ao Vivo', 'c': 'Esportes', 'b': 'NACIONAL', 'n': '10.0', 'u': 'https://youtube.com'},
    {'t': 'Canal GOAT ao Vivo', 'c': 'Esportes', 'b': 'JOGOS', 'n': '9.7', 'u': 'https://canalgoat.com.br'},
    {'t': 'Grade Esportes & Lutas', 'c': 'Esportes', 'b': 'UFC • NFL', 'n': '9.6', 'u': 'https://pluto.tv'},
    // Filmes
    {'t': 'Pluto TV Cine Sucessos', 'c': 'Filmes', 'b': 'DUBLADO', 'n': '9.6', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Filmes Ação', 'c': 'Filmes', 'b': '24H AÇÃO', 'n': '9.5', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Cine Terror', 'c': 'Filmes', 'b': 'TERROR', 'n': '9.3', 'u': 'https://pluto.tv'},
    {'t': 'NetMovies Catálogo', 'c': 'Filmes', 'b': 'CATÁLOGO', 'n': '9.4', 'u': 'https://netmovies.com.br'},
    // Séries
    {'t': 'Pluto TV Séries Policiais', 'c': 'Séries', 'b': 'MARATONA', 'n': '9.7', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Séries Drama', 'c': 'Séries', 'b': 'DUBLADO', 'n': '9.5', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Ficção Sci-Fi', 'c': 'Séries', 'b': '24H', 'n': '9.4', 'u': 'https://pluto.tv'},
    // TV Aberta
    {'t': 'SBT ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.2', 'u': 'https://sbt.com.br'},
    {'t': 'Band ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.1', 'u': 'https://uol.com.br'},
    {'t': 'Record / R7 ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.0', 'u': 'https://r7.com'},
    // TV Mundo (TV Garden)
    {'t': 'TV Garden — Globo 3D Mundo', 'c': 'TV Mundo', 'b': 'MUNDO 3D', 'n': '9.9', 'u': 'https://tv.garden'},
    {'t': 'TV Garden — Brasil ao Vivo', 'c': 'TV Mundo', 'b': 'BRASIL', 'n': '9.8', 'u': 'https://tv.garden'},
    {'t': 'TV Garden — Estados Unidos', 'c': 'TV Mundo', 'b': 'EUA', 'n': '9.6', 'u': 'https://tv.garden'},
    {'t': 'TV Garden — Portugal & Europa', 'c': 'TV Mundo', 'b': 'EUROPA', 'n': '9.5', 'u': 'https://tv.garden'},
  ];

  void ativarSom(WebViewController c) {
    c.runJavaScript("document.querySelectorAll('video,audio').forEach(v=>{v.muted=false;v.volume=1.0;});");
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
        ativarSom(c);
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

  void abrirPix() {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF141622),
      title: const Text('Assinatura Mensal SineGo (Pix)', style: TextStyle(color: Colors.white)),
      content: const Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('• Plano Essencial: R\$ 19,90/mês (1 Tela)', style: TextStyle(color: Colors.white70)),
        Text('• Plano Completo VIP: R\$ 29,90/mês (3 Telas + Esportes)', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
        SizedBox(height: 12),
        Text('Chave Pix (E-mail): charley_lucas@hotmail.com', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
      ]),
      actions: [
        TextButton(onPressed: () { Clipboard.setData(const ClipboardData(text: 'charley_lucas@hotmail.com')); Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chave Pix copiada!'))); }, child: const Text('Copiar Chave Pix', style: TextStyle(color: Colors.greenAccent))),
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
      ],
    ));
  }

  void adm() {
    final t = TextEditingController(), u = TextEditingController();
    String cat = 'Esportes';
    showDialog(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx, setDlg) => AlertDialog(
      backgroundColor: const Color(0xFF141622),
      title: const Text('ADM — Adicionar Conteúdo', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: t, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Nome')),
        Wrap(spacing: 4, children: ['Esportes', 'Filmes', 'Séries', 'TV Aberta', 'TV Mundo'].map((op) => ChoiceChip(label: Text(op, style: const TextStyle(fontSize: 11)), selected: cat == op, selectedColor: const Color(0xFFE50914), onSelected: (_) => setDlg(() => cat = op))).toList()),
        TextField(controller: u, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Link (https://...)')),
      ]),
      actions: [
