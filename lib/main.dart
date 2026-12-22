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

const String kAdminEmail = "admin@sinego.com.br";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const SineGoApp());
}

class SineGoApp extends StatelessWidget {
  const SineGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: <LogicalKeySet, Intent>{
        LogicalKeySet(LogicalKeyboardKey.select): const ActivateIntent(),
        LogicalKeySet(LogicalKeyboardKey.enter): const ActivateIntent(),
      },
      child: MaterialApp(
        title: 'SineGo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF0A0C10),
          primaryColor: const Color(0xFFE50914),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFE50914),
            secondary: Color(0xFF00E676),
          ),
        ),
        home: const VitrinePrincipalScreen(),
      ),
    );
  }
}

class VitrinePrincipalScreen extends StatefulWidget {
  const VitrinePrincipalScreen({super.key});

  @override
  State<VitrinePrincipalScreen> createState() => _VitrinePrincipalScreenState();
}

class _VitrinePrincipalScreenState extends State<VitrinePrincipalScreen> {
  int _indiceMenu = 0;

  final List<Map<String, dynamic>> _menus = [
    {'titulo': 'Início', 'icone': Icons.home, 'filtro': 'Todos'},
    {'titulo': 'Filmes', 'icone': Icons.movie, 'filtro': 'Filmes'},
    {'titulo': 'Séries', 'icone': Icons.video_library, 'filtro': 'Séries'},
    {'titulo': 'Lançamentos', 'icone': Icons.local_fire_department, 'filtro': 'Lançamentos'},
    {'titulo': 'TV Aberta', 'icone': Icons.tv, 'filtro': 'TV Aberta'},
    {'titulo': 'TV Fechada', 'icone': Icons.live_tv, 'filtro': 'TV Fechada'},
    {'titulo': 'Jogos & Lutas', 'icone': Icons.sports_soccer, 'filtro': 'Jogos & Lutas'},
  ];

  @override
  void initState() {
    super.initState();
    _garantirConfiguracaoInicial();
  }

  Future<void> _garantirConfiguracaoInicial() async {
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
        'custo_fornecedor_essencial': 5.00,
        'custo_fornecedor_completo': 15.00,
        'nome_titular': 'Seu Nome / Empresa',
        'pix_chave': 'sua-chave-pix@email.com',
        'mp_access_token': 'SEU_TOKEN_MERCADO_PAGO_AQUI',
        'suporte_whatsapp': '(62) 99999-9999',
      });
    }
  }

  bool _exigePlanoCompleto(String categoria) {
    return ['Lançamentos', 'TV Aberta', 'TV Fechada', 'Jogos & Lutas'].contains(categoria);
  }

  Future<void> _clicarNoConteudo(Map<String, dynamic> item) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginCodigoScreen()));
      return;
    }

    final userDoc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
    if (!userDoc.exists) return;

    final dados = userDoc.data()!;
    final String status = dados['status'] ?? 'expirado';
    final String nivelPlano = dados['nivel_plano'] ?? 'completo';
    final bool isAdmin = (user.email?.toLowerCase() == kAdminEmail.toLowerCase()) || (dados['role'] == 'admin');
    final Timestamp? expiraEm = dados['expira_em'];

    final String categoriaItem = item['categoria'] ?? 'Filmes';
    final bool precisaCompleto = _exigePlanoCompleto(categoriaItem);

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
          builder: (_) => PlayerScreen(
            titulo: item['titulo'] ?? 'SineGo',
            streamUrl: item['stream_url'] ?? '',
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlanosPixScreen(forcarCompleto: precisaUpgrade || precisaCompleto),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double largura = MediaQuery.of(context).size.width;
    final bool isWatch = largura < 300;
    final bool isTV = largura > 750;
    final String filtroAtual = _menus[_indiceMenu]['filtro'];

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
                const Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 28),
                const SizedBox(width: 8),
                Text('SineGo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: isWatch ? 14 : 22)),
              ],
            ),
            actions: [
              if (isAdmin)
                IconButton(
                  tooltip: 'Painel ADM e Financeiro',
                  icon: const Icon(Icons.admin_panel_settings, color: Colors.amber, size: 28),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
                  ),
                ),
              if (!isWatch)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: user == null ? const Color(0xFFE50914) : Colors.white12,
                    ),
                    onPressed: () {
                      if (user == null) {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginCodigoScreen()));
                      } else {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const PlanosPixScreen()));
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
                  backgroundColor: const Color(0xFF0E1117),
                  selectedIndex: _indiceMenu,
                  onDestinationSelected: (i) => setState(() => _indiceMenu = i),
                  labelType: NavigationRailLabelType.all,
                  selectedIconTheme: const IconThemeData(color: Color(0xFFE50914)),
                  selectedLabelTextStyle: const TextStyle(color: Color(0xFFE50914), fontWeight: FontWeight.bold),
                  destinations: _menus
                      .map((m) => NavigationRailDestination(icon: Icon(m['icone']), label: Text(m['titulo'])))
                      .toList(),
                ),
              Expanded(
                child: Column(
                  children: [
                    if (!isTV)
                      SizedBox(
                        height: isWatch ? 38 : 48,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          itemCount: _menus.length,
                          itemBuilder: (context, i) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(_menus[i]['titulo'], style: TextStyle(fontSize: isWatch ? 10 : 12)),
                                selected: _indiceMenu == i,
                                selectedColor: const Color(0xFFE50914),
                                onSelected: (_) => setState(() => _indiceMenu = i),
                              ),
                            );
                          },
                        ),
                      ),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: filtroAtual == 'Todos'
                            ? FirebaseFirestore.instance.collection('catalogo').snapshots()
                            : FirebaseFirestore.instance
                                .collection('catalogo')
                                .where('categoria', isEqualTo: filtroAtual)
                                .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
