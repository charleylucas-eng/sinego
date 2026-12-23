import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'telas_admin.dart';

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
  final menus = [
    {'titulo': 'Inicio', 'icone': Icons.home, 'filtro': 'Todos'},
    {'titulo': 'Filmes', 'icone': Icons.movie, 'filtro': 'Filmes'},
    {'titulo': 'Series', 'icone': Icons.video_library, 'filtro': 'Series'},
    {'titulo': 'TV Aberta', 'icone': Icons.tv, 'filtro': 'TV Aberta'},
    {'titulo': 'Lancamentos', 'icone': Icons.local_fire_department, 'filtro': 'Lancamentos'},
    {'titulo': 'TV Fechada', 'icone': Icons.live_tv, 'filtro': 'TV Fechada'},
    {'titulo': 'Jogos e Lutas', 'icone': Icons.sports_soccer, 'filtro': 'Jogos e Lutas'},
  ];

  @override
  void initState() {
    super.initState();
    garantirConfig();
  }

  Future<void> garantirConfig() async {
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
    } catch (e) {
      debugPrint("Aviso config: $e");
    }
  }

  bool exigeCompleto(String cat) => ['Lancamentos', 'TV Fechada', 'Jogos e Lutas'].contains(cat);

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
    final filtro = menus[indiceMenu]['filtro'] as String;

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
            SizedBox(
              height: 46,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: menus.length,
                itemBuilder: (c, i) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(menus[i]['titulo'] as String),
                    selected: indiceMenu == i,
                    selectedColor: Color(0xFFE50914),
                    onSelected: (v) => setState(() => indiceMenu = i),
                  ),
                ),
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: filtro == 'Todos'
                    ? FirebaseFirestore.instance.collection('catalogo').snapshots()
                    : FirebaseFirestore.instance.collection('catalogo').where('categoria', isEqualTo: filtro).snapshots(),
                builder: (context, s) {
                  if (s.hasError) return Center(child: Text('Verifique as regras do Firestore no Firebase.'));
                  if (!s.hasData) return Center(child: CircularProgressIndicator());
                  final docs = s.data!.docs;
                  if (docs.isEmpty) return Center(child: Text('Nenhum titulo em $filtro ainda.'));
                  return GridView.builder(
                    padding: EdgeInsets.all(10),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isWatch ? 2 : (isTV ? 5 : 3),
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: docs.length,
                    itemBuilder: (c, i) {
                      final item = docs[i].data() as Map<String, dynamic>;
                      return InkWell(
                        onTap: () => clicarItem(item),
                        child: Container(
                          decoration: BoxDecoration(color: Color(0xFF151922), borderRadius: BorderRadius.circular(8)),
                          child: Column(children: [
                            Expanded(
                              child: (item['capa_url'] ?? '').toString().isNotEmpty
                                  ? Image.network(item['capa_url'], fit: BoxFit.cover)
                                  : Icon(Icons.play_arrow, size: 40),
                            ),
                            Padding(padding: EdgeInsets.all(6), child: Text(item['titulo'] ?? '', maxLines: 1)),
                          ]),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ]),
        );
      },
    );
  }
}
