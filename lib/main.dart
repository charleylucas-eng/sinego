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
      shortcuts: <LogicalKeySet, Intent>{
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

  final List<Map<String, dynamic>> menus = [
    {'titulo': 'Início', 'icone': Icons.home, 'filtro': 'Todos'},
    {'titulo': 'Filmes', 'icone': Icons.movie, 'filtro': 'Filmes'},
    {'titulo': 'Séries', 'icone': Icons.video_library, 'filtro': 'Séries'},
    {'titulo': 'TV Aberta', 'icone': Icons.tv, 'filtro': 'TV Aberta'},
    {'titulo': 'Lançamentos', 'icone': Icons.local_fire_department, 'filtro': 'Lançamentos'},
    {'titulo': 'TV Fechada', 'icone': Icons.live_tv, 'filtro': 'TV Fechada'},
    {'titulo': 'Jogos & Lutas', 'icone': Icons.sports_soccer, 'filtro': 'Jogos & Lutas'},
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

  bool exigePlanoCompleto(String categoria) {
    return ['Lançamentos', 'TV Fechada', 'Jogos & Lutas'].contains(categoria);
  }

  Future<void> clicarNoConteudo(Map<String, dynamic> item) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.push(context, MaterialPageRoute(builder: (c) => LoginCodigoScreen()));
      return;
    }

    final userDoc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
    if (!userDoc.exists) return;

    final dados = userDoc.data()!;
    final String status = dados['status'] ?? 'expirado';
    final String nivelPlano = dados['nivel_plano'] ?? 'essencial';
    final bool isAdmin = (user.email?.toLowerCase() == kAdminEmail.toLowerCase()) || (dados['role'] == 'admin');
    final Timestamp? expiraEm = dados['expira_em'];

    final String categoriaItem = item['categoria'] ?? 'Filmes';
    final bool precisaCompleto = exigePlanoCompleto(categoriaItem);

    bool liberado = false;
    bool precisaUpgrade = false;

    if (isAdmin || status == 'vitalicio') {
      liberado = true;
    } else if (expiraEm != null && expiraEm.toDate().isAfter(DateTime.now())) {
      if (status == 'teste' || nivelPlano == 'completo') {
        liberado = true;
      } else if (nivelPlano == 'essencial' && !precisaCompleto) {
        liberado = true;
      } else {
        precisaUpgrade = true;
      }
    }

    if (!mounted) return;

    if (liberado) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (c) => PlayerScreen(
            titulo: item['titulo'] ?? 'SineGo',
            streamUrl: item['stream_url'] ?? '',
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (c) => PlanosPixScreen(forcarCompleto: precisaUpgrade || precisaCompleto),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double largura = MediaQuery.of(context).size.width;
    final bool isWatch = largura < 300;
    final bool isTV = largura > 750;
    final String filtroAtual = menus[indiceMenu]['filtro'];

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        final user = authSnap.data;
        final bool isAdmin = user != null && user.email?.toLowerCase() == kAdminEmail.toLowerCase();

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black,
            title: Row(
              children: [
                Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 28),
                SizedBox(width: 8),
                Text('SineGo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: isWatch ? 14 : 22)),
              ],
            ),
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: user == null ? Color(0xFFE50914) : Colors.white12,
                    ),
                    onPressed: () {
                      if (user == null) {
                        Navigator.push(context, MaterialPageRoute(builder: (c) => LoginCodigoScreen()));
                      } else {
                        Navigator.push(context, MaterialPageRoute(builder: (c) => PlanosPixScreen()));
                      }
                    },
                    icon: Icon(user == null ? Icons.card_giftcard : Icons.workspace_premium, size: 18),
                    label: Text(user == null ? '7 Dias Grátis / Entrar' : 'Planos VIP'),
                  ),
                ),
            ],
          ),
          body: Row(
            children: [
              if (isTV)
                NavigationRail(
                  backgroundColor: Color(0xFF0E1117),
                  selectedIndex: indiceMenu,
                  onDestinationSelected: (i) => setState(() => indiceMenu = i),
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: IconThemeData(color: Color(0xFFE50914)),
                  selectedLabelTextStyle: TextStyle(color: Color(0xFFE50914), fontWeight: FontWeight.bold),
                  destinations: menus.map((m) => NavigationRailDestination(icon: Icon(m['icone']), label: Text(m['titulo']))).toList(),
                ),
              Expanded(
                child: Column(
                  children: [
                    if (!isTV)
                      SizedBox(
                        height: isWatch ? 38 : 48,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          itemCount: menus.length,
                          itemBuilder: (context, i) {
                            return Padding(
                              padding: EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(menus[i]['titulo'], style: TextStyle(fontSize: isWatch ? 10 : 12)),
                                selected: indiceMenu == i,
                                selectedColor: Color(0xFFE50914),
                                onSelected: (v) => setState(() => indiceMenu = i),
                              ),
                            );
                          },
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
                          if (docs.isEmpty) {
                            return Center(child: Text('Nenhum título em "$filtroAtual" ainda.'));
                          }
                          int colunas = isWatch ? 2 : (isTV ? 5 : 3);
                          return GridView.builder(
                            padding: EdgeInsets.all(12),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: colunas,
                              childAspectRatio: 0.70,
                              crossAxisSpacing: 10,
