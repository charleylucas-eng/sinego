import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'telas_admin.dart';
import 'grade_catalogo.dart';
import 'tv_garden_view.dart';

const FirebaseOptions kFirebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyCMZpIr9aZnP9UM3NnrP7m8gp_Fv71y29g",
  appId: "1:645005075385:android:a90507883da385ee3b8c68",
  messagingSenderId: "645005075385",
  projectId: "sinego-50c78",
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(AppLoader());
}

class AppLoader extends StatefulWidget {
  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> {
  bool pronto = false;

  @override
  void initState() {
    super.initState();
    iniciarSistema();
  }

  Future<void> iniciarSistema() async {
    try {
      await Firebase.initializeApp(options: kFirebaseOptions);
    } catch (_) {}
    if (mounted) setState(() => pronto = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SineGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Color(0xFF0A0C10), primaryColor: Color(0xFFE50914)),
      home: pronto
          ? Shortcuts(
              shortcuts: {LogicalKeySet(LogicalKeyboardKey.select): ActivateIntent(), LogicalKeySet(LogicalKeyboardKey.enter): ActivateIntent()},
              child: StreamBuilder<User?>(
                stream: FirebaseAuth.instance.authStateChanges(),
                builder: (context, snap) {
                  final user = snap.data;
                  final isAdmin = user != null && user.email?.toLowerCase() == kAdminEmail.toLowerCase();
                  if (user == null || (!user.emailVerified && !isAdmin)) {
                    return LoginCodigoScreen();
                  }
                  return VitrinePrincipalScreen();
                },
              ),
            )
          : Scaffold(backgroundColor: Color(0xFF0A0C10), body: Center(child: CircularProgressIndicator(color: Color(0xFFE50914)))),
    );
  }
}

class VitrinePrincipalScreen extends StatefulWidget {
  @override
  State<VitrinePrincipalScreen> createState() => _VitrinePrincipalScreenState();
}

class _VitrinePrincipalScreenState extends State<VitrinePrincipalScreen> {
  int indiceMenu = 0;
  String textoBusca = '';
  String filtroIdioma = 'Todos';
  final buscaCtrl = TextEditingController();

  final menus = [
    {'titulo': 'Inicio', 'filtro': 'Todos'},
    {'titulo': 'Esportes', 'filtro': 'Esportes'},
    {'titulo': 'Filmes', 'filtro': 'Filmes'},
    {'titulo': 'Series', 'filtro': 'Series'},
    {'titulo': 'TV Aberta', 'filtro': 'TV Aberta'},
    {'titulo': 'TV Mundo', 'filtro': 'TV Mundo'},
    {'titulo': 'Musicas 24h', 'filtro': 'Musicas 24h'},
    {'titulo': 'Lancamentos', 'filtro': 'Lancamentos'},
    {'titulo': 'TV Fechada', 'filtro': 'TV Fechada'},
  ];

  @override
  void initState() {
    super.initState();
    configurarPadraoAdm();
  }

  Future<void> configurarPadraoAdm() async {
    try {
      final docRef = FirebaseFirestore.instance.collection('config_adm').doc('geral');
      if (!(await docRef.get()).exists) {
        await docRef.set({
          'essencial_mensal': 12.99,
          'essencial_trimestral': 34.90,
          'essencial_anual': 119.90,
          'completo_mensal': 39.90,
          'completo_trimestral': 104.90,
          'completo_anual': 349.90,
          'custo_fornecedor_essencial': 0.0,
          'custo_fornecedor_completo': 0.0,
          'pix_chave': 'sua-chave-pix@email.com',
          'mp_access_token': 'SEU_TOKEN_MERCADO_PAGO_AQUI',
        });
      }
    } catch (_) {}
  }

  bool exigeCompleto(String cat) => ['Lancamentos', 'TV Fechada'].contains(cat);

  Future<void> clicarItem(Map<String, dynamic> item) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
    final dados = doc.data() ?? {};
    final isAdmin = (user.email?.toLowerCase() == kAdminEmail.toLowerCase()) || (dados['role'] == 'admin');
    final status = dados['status'] ?? 'teste';
    final nivel = dados['nivel_plano'] ?? 'essencial';
    final Timestamp? expira = dados['expira_em'];
    final precisaComp = exigeCompleto(item['categoria'] ?? 'Filmes');

    if (!isAdmin && nivel == 'essencial' && kSessaoAtualDispositivo.isNotEmpty && dados['session_id'] != null && dados['session_id'] != kSessaoAtualDispositivo) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Conta conectada em outro aparelho! Assine o VIP para multi-telas.')));
      Navigator.push(context, MaterialPageRoute(builder: (c) => PlanosPixScreen(forcarCompleto: true)));
      return;
    }

    bool liberado = isAdmin || status == 'vitalicio';
    if (!liberado && expira != null && expira.toDate().isAfter(DateTime.now())) {
      if (status == 'teste' || nivel == 'completo' || (nivel == 'essencial' && !precisaComp)) liberado = true;
    }

    if (!mounted) return;
    if (liberado) {
      Navigator.push(context, MaterialPageRoute(builder: (c) => PlayerScreen(titulo: item['titulo'] ?? 'SineGo', streamUrl: item['stream_url'] ?? '')));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (c) => PlanosPixScreen(forcarCompleto: precisaComp)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final larg = MediaQuery.of(context).size.width;
    final isWatch = larg < 300;
    final isTV = larg > 750;
    final filtroCat = menus[indiceMenu]['filtro'] as String;
    final user = FirebaseAuth.instance.currentUser;
    final isAdmin = user != null && user.email?.toLowerCase() == kAdminEmail.toLowerCase();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Row(children: [
          Image.asset('assets/logo.png', height: 32, errorBuilder: (c, e, s) => Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 28)),
          SizedBox(width: 8),
          Text('SineGo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: isWatch ? 14 : 22, letterSpacing: 1.1)),
        ]),
        actions: [
          if (isAdmin)
            IconButton(icon: Icon(Icons.admin_panel_settings, color: Colors.amber, size: 28), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => AdminDashboardScreen()))),
          if (!isWatch)
            TextButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => isAdmin ? AdminDashboardScreen() : PlanosPixScreen())),
              icon: Icon(isAdmin ? Icons.dashboard : Icons.workspace_premium, color: Colors.amber, size: 18),
              label: Text(isAdmin ? 'Painel ADM' : 'Assinar VIP', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          IconButton(icon: Icon(Icons.logout, size: 20, color: Colors.white54), onPressed: () => FirebaseAuth.instance.signOut()),
        ],
      ),
      body: Column(children: [
        if (!isWatch && filtroCat != 'TV Mundo')
          Padding(
            padding: EdgeInsets.fromLTRB(12, 6, 12, 4),
            child: Row(children: [
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: TextField(
                    controller: buscaCtrl,
                    onChanged: (v) => setState(() => textoBusca = v.toLowerCase()),
                    decoration: InputDecoration(hintText: 'Buscar jogo, filme, serie ou canal...', hintStyle: TextStyle(fontSize: 12), prefixIcon: Icon(Icons.search, size: 18), contentPadding: EdgeInsets.zero, filled: true, fillColor: Color(0xFF161A23), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none)),
                  ),
                ),
              ),
              SizedBox(width: 8),
              DropdownButton<String>(value: filtroIdioma, dropdownColor: Color(0xFF161A23), items: ['Todos', 'Dublado', 'Legendado'].map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(fontSize: 12)))).toList(), onChanged: (v) => setState(() => filtroIdioma = v!)),
            ]),
          ),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            itemCount: menus.length,
            itemBuilder: (c, i) => Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: indiceMenu == i ? Color(0xFFE50914) : Color(0xFF1E2433),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: () => setState(() => indiceMenu = i),
                child: Text(menus[i]['titulo'] as String, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ),
        Expanded(
          child: filtroCat == 'TV Mundo'
              ? TvGardenWidget()
              : GradeCatalogoWidget(filtroCat: filtroCat, filtroIdioma: filtroIdioma, textoBusca: textoBusca, isWatch: isWatch, isTV: isTV, onClicarItem: clicarItem),
        ),
      ]),
    );
  }
}
