import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'telas_admin.dart';
import 'catalogo_inicial.dart';

const FirebaseOptions kFirebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyCMpIp9aZ9RKM9hmr7m6gv_Fv7yJyog",
  appId: "1:645005075385:android:a90507883da385ee3bbc58",
  messagingSenderId: "645005075385",
  projectId: "sinego-5b78c",
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: kFirebaseOptions);
  } catch (e) {
    debugPrint("Erro Firebase: $e");
  }
  runApp(SineGoApp());
}

class SineGoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: {
        LogicalKeySet(LogicalKeyboardKey.select): ActivateIntent(),
        LogicalKeySet(LogicalKeyboardKey.enter): ActivateIntent(),
      },
      child: MaterialApp(
        title: 'SineGo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: Color(0xFF0A0C10),
          primaryColor: Color(0xFFE50914),
        ),
        home: VitrinePrincipalScreen(),
      ),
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
    {'titulo': 'Filmes', 'filtro': 'Filmes'},
    {'titulo': 'Series', 'filtro': 'Series'},
    {'titulo': 'TV Aberta', 'filtro': 'TV Aberta'},
    {'titulo': 'TV Mundo', 'filtro': 'TV Mundo'},
    {'titulo': 'Lancamentos', 'filtro': 'Lancamentos'},
    {'titulo': 'TV Fechada', 'filtro': 'TV Fechada'},
  ];

  @override
  void initState() {
    super.initState();
    iniciarApp();
  }

  Future<void> iniciarApp() async {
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
      await carregarCatalogoCompletoInicial();
    } catch (e) {
      debugPrint("Aviso inicial: $e");
    }
  }

  bool exigeCompleto(String cat) => ['Lancamentos', 'TV Fechada'].contains(cat);

  Future<void> clicarItem(Map<String, dynamic> item) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.push(context, MaterialPageRoute(builder: (c) => LoginCodigoScreen()));
      return;
    }
    final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
    if (!doc.exists) return;
    final dados = doc.data()!;
    final isAdmin = (user.email?.toLowerCase() == kAdminEmail.toLowerCase()) || (dados['role'] == 'admin');
    final status = dados['status'] ?? 'expirado';
    final nivel = dados['nivel_plano'] ?? 'essencial';
    final Timestamp? expira = dados['expira_em'];
    final precisaComp = exigeCompleto(item['categoria'] ?? 'Filmes');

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

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        final user = snap.data;
        final isAdmin = user != null && user.email?.toLowerCase() == kAdminEmail.toLowerCase();
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black,
            title: Row(children: [
              Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 28),
              SizedBox(width: 8),
              Text('SineGo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: isWatch ? 14 : 22)),
            ]),
            actions: [
              if (isAdmin)
                IconButton(
                  icon: Icon(Icons.admin_panel_settings, color: Colors.amber, size: 28),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => AdminDashboardScreen())),
                ),
              if (!isWatch)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: user == null ? Color(0xFFE50914) : Colors.white12),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => user == null ? LoginCodigoScreen() : PlanosPixScreen())),
                  child: Text(user == null ? '7 Dias Gratis' : 'Planos VIP'),
                ),
            ],
          ),
          body: Column(children: [
            if (!isWatch)
              Container(
                height: isTV ? 150 : 115,
                width: double.infinity,
                margin: EdgeInsets.fromLTRB(8, 8, 8, 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Color(0xFF151922),
                  image: DecorationImage(image: AssetImage('assets/logo.png'), fit: BoxFit.cover),
                ),
              ),
            if (!isWatch)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(children: [
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: TextField(
                        controller: buscaCtrl,
                        onChanged: (v) => setState(() => textoBusca = v.toLowerCase()),
                        decoration: InputDecoration(
                          hintText: 'Buscar filme, serie ou cidade/estado (ex: Goias)...',
                          hintStyle: TextStyle(fontSize: 12),
                          prefixIcon: Icon(Icons.search, size: 18),
                          contentPadding: EdgeInsets.zero,
                          filled: true,
                          fillColor: Color(0xFF161A23),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 6),
                  DropdownButton<String>(
                    value: filtroIdioma,
                    dropdownColor: Color(0xFF161A23),
                    items: ['Todos', 'Dublado', 'Legendado'].map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(fontSize: 12)))).toList(),
                    onChanged: (v) => setState(() => filtroIdioma = v!),
                  ),
                ]),
              ),
            SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: menus.length,
                itemBuilder: (c, i) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(menus[i]['titulo'] as String, style: TextStyle(fontSize: 12)),
                    selected: indiceMenu == i,
                    selectedColor: Color(0xFFE50914),
                    onSelected: (v) => setState(() => indiceMenu = i),
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('catalogo').snapshots(),
                builder: (context, s) {
                  if (s.hasError) return Center(child: Text('Verifique as regras do Firestore no Firebase.'));
                  if (!s.hasData) return Center(child: CircularProgressIndicator());

                  final filtrados = s.data!.docs.where((doc) {
                    final m = doc.data() as Map<String, dynamic>;
                    final titulo = (m['titulo'] ?? '').toString().toLowerCase();
                    final local = (m['local'] ?? '').toString().toLowerCase();
                    final cat = (m['categoria'] ?? '').toString();
                    final idioma = (m['idioma'] ?? 'Dublado').toString();

                    final bateCat = filtroCat == 'Todos' || cat == filtroCat;
                    final bateIdioma = filtroIdioma == 'Todos' || idioma == filtroIdioma;
                    final bateBusca = textoBusca.isEmpty || titulo.contains(textoBusca) || local.contains(textoBusca);
                    return bateCat && bateIdioma && bateBusca;
                  }).toList();

                  if (filtrados.isEmpty) return Center(child: Text('Carregando catalogo...'));

                  return GridView.builder(
