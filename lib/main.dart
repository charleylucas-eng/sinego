import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:http/http.dart' as http;

const String kAdminEmail = "charley_lucas@hotmail.com";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
    garantirConfiguracaoInicial();
  }

  Future<void> garantirConfiguracaoInicial() async {
    final docRef = FirebaseFirestore.instance.collection('config_adm').doc('geral');
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'essencial_mensal': 12.99,
        'essencial_trimestral': 34.90,
        'essencial_anual': 119.90,
        'completo_mensal': 39.90,
        'completo_trimestral': 104.90,
        'completo_anual': 349.90,
        'custo_fornecedor_essencial': 0.00,
        'custo_fornecedor_completo': 0.00,
        'nome_titular': 'SineGo Oficial',
        'pix_chave': 'sua-chave-pix@email.com',
        'mp_access_token': 'SEU_TOKEN_MERCADO_PAGO_AQUI',
        'suporte_whatsapp': '(62) 99999-9999',
      });
    }
  }

  bool exigePlanoCompleto(String cat) => ['Lancamentos', 'TV Fechada', 'Jogos e Lutas'].contains(cat);

  Future<void> clicarNoConteudo(Map<String, dynamic> item) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.push(context, MaterialPageRoute(builder: (c) => LoginCodigoScreen()));
      return;
    }
    final userDoc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
    if (!userDoc.exists) return;

    final dados = userDoc.data()!;
    final status = dados['status'] ?? 'expirado';
    final nivelPlano = dados['nivel_plano'] ?? 'essencial';
    final isAdmin = (user.email?.toLowerCase() == kAdminEmail.toLowerCase()) || (dados['role'] == 'admin');
    final Timestamp? expiraEm = dados['expira_em'];
    final precisaCompleto = exigePlanoCompleto(item['categoria'] ?? 'Filmes');

    bool liberado = isAdmin || status == 'vitalicio';
    if (!liberado && expiraEm != null && expiraEm.toDate().isAfter(DateTime.now())) {
      if (status == 'teste' || nivelPlano == 'completo' || (nivelPlano == 'essencial' && !precisaCompleto)) {
        liberado = true;
      }
    }
    if (!mounted) return;
    if (liberado) {
      Navigator.push(context, MaterialPageRoute(builder: (c) => PlayerScreen(titulo: item['titulo'] ?? 'SineGo', streamUrl: item['stream_url'] ?? '')));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (c) => PlanosPixScreen(forcarCompleto: precisaCompleto)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final largura = MediaQuery.of(context).size.width;
    final isWatch = largura < 300;
    final isTV = largura > 750;
    final filtroAtual = menus[indiceMenu]['filtro'] as String;

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        final user = authSnap.data;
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
                Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: user == null ? Color(0xFFE50914) : Colors.white12),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => user == null ? LoginCodigoScreen() : PlanosPixScreen())),
                    icon: Icon(user == null ? Icons.card_giftcard : Icons.workspace_premium, size: 18),
                    label: Text(user == null ? '7 Dias Gratis / Entrar' : 'Planos VIP'),
                  ),
                ),
            ],
          ),
          body: Row(children: [
            if (isTV)
              NavigationRail(
                backgroundColor: Color(0xFF0E1117),
                selectedIndex: indiceMenu,
                onDestinationSelected: (i) => setState(() => indiceMenu = i),
                labelType: NavigationRailLabelType.all,
                selectedIconTheme: IconThemeData(color: Color(0xFFE50914)),
                destinations: menus.map((m) => NavigationRailDestination(icon: Icon(m['icone'] as IconData), label: Text(m['titulo'] as String))).toList(),
              ),
            Expanded(
              child: Column(children: [
                if (!isTV)
                  SizedBox(
                    height: isWatch ? 38 : 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      itemCount: menus.length,
                      itemBuilder: (c, i) => Padding(
                        padding: EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(menus[i]['titulo'] as String, style: TextStyle(fontSize: isWatch ? 10 : 12)),
                          selected: indiceMenu == i,
                          selectedColor: Color(0xFFE50914),
                          onSelected: (v) => setState(() => indiceMenu = i),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: filtroAtual == 'Todos'
                        ? FirebaseFirestore.instance.collection('catalogo').snapshots()
                        : FirebaseFirestore.instance.collection('catalogo').where('categoria', isEqualTo: filtroAtual).snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                      final docs = snapshot.data!.docs;
                      if (docs.isEmpty) return Center(child: Text('Nenhum titulo em $filtroAtual ainda.'));
                      return GridView.builder(
                        padding: EdgeInsets.all(12),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isWatch ? 2 : (isTV ? 5 : 3),
                          childAspectRatio: 0.70,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: docs.length,
                        itemBuilder: (c, idx) {
                          final item = docs[idx].data() as Map<String, dynamic>;
                          return CardMidiaSineGo(
                            item: item,
                            isVip: exigePlanoCompleto(item['categoria'] ?? ''),
                            isWatch: isWatch,
                            onTap: () => clicarNoConteudo(item),
                          );
                        },
                      );
                    },
                  ),
                ),
              ]),
            ),
          ]),
        );
      },
    );
  }
}

class CardMidiaSineGo extends StatefulWidget {
  final Map<String, dynamic> item;
  final bool isVip;
  final bool isWatch;
  final VoidCallback onTap;
  CardMidiaSineGo({required this.item, required this.isVip, required this.isWatch, required this.onTap});
  @override
  State<CardMidiaSineGo> createState() => _CardMidiaSineGoState();
}

class _CardMidiaSineGoState extends State<CardMidiaSineGo> {
  bool focado = false;
  @override
