import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'tela_admin.dart';
import 'tela_pix.dart';
import 'tela_dashboard.dart';
import 'tv_garden_view.dart';
import 'grade_catalogo.dart';
import 'dados_instantaneos.dart';
import 'catalogo_inicial.dart';
import 'busca_catalogo.dart';
import 'detalhes_item.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  runApp(const SineGoApp());
}

class SineGoApp extends StatelessWidget {
  const SineGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SineGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0C12),
        primaryColor: const Color(0xFFE50914),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFFE50914))));
          }
          if (snapshot.hasData) {
            return const TelaPrincipal();
          }
          return const LoginCodigoScreen();
        },
      ),
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  String categoria = 'Início';
  String busca = '';
  bool isAdmin = false;
  bool bloqueado = false;
  List<Map<String, dynamic>> itens = [];
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    _inicializar();
  }

  Future<void> _inicializar() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      if (user.email == 'charley_lucas@hotmail.com') isAdmin = true;
      try {
        final doc = await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data()!;
          if (data['role'] == 'admin') isAdmin = true;
          final expira = data['expira_em'] as Timestamp?;
          if (!isAdmin && expira != null && expira.toDate().isBefore(DateTime.now())) {
            bloqueado = true;
          }
        }
      } catch (_) {}
    }

    final instantaneos = obterItensInstantaneos();
    setState(() {
      itens = instantaneos;
      carregando = false;
    });

    try {
      await carregarCatalogoCompletoInicial();
      final snap = await FirebaseFirestore.instance.collection('catalogo').get();
      if (snap.docs.isNotEmpty) {
        final remotos = snap.docs.map((d) => d.data()).toList();
        if (mounted) {
          setState(() => itens = [...instantaneos, ...remotos]);
        }
      }
    } catch (_) {}
  }

  void _abrirBuscaOnline() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
    );
    final extras = await buscarAcervoCompletoOnline();
    if (mounted) {
      Navigator.pop(context);
      setState(() => itens = [...itens, ...extras]);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (bloqueado && !isAdmin) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 64, color: Color(0xFFE50914)),
                const SizedBox(height: 16),
                const Text('Seu período de teste terminou', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Renove sua assinatura via Pix para continuar assistindo.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TelaPix())),
                  child: const Text('ASSINAR VIA PIX', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0C12),
        title: Row(
          children: [
            Image.asset('assets/logo.png', height: 28, errorBuilder: (_, __, ___) => const Icon(Icons.play_circle_fill, color: Color(0xFFE50914))),
            const SizedBox(width: 8),
            const Text('SineGo', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.public, color: Colors.cyanAccent),
            tooltip: 'TV Mundo',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TvGardenView())),
          ),
          IconButton(
            icon: const Icon(Icons.cloud_download, color: Colors.amber),
            tooltip: 'Carregar Catálogo Online',
            onPressed: _abrirBuscaOnline,
          ),
          IconButton(
            icon: const Icon(Icons.pix, color: Colors.greenAccent),
            tooltip: 'Assinatura Pix',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TelaPix())),
          ),
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.admin_panel_settings, color: Colors.amber),
              tooltip: 'Painel ADM',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TelaDashboard())),
            ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white70),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)))
          : GradeCatalogoWidget(
              itens: itens,
              categoriaSelecionada: categoria,
              termoBusca: busca,
              onCategoriaChanged: (c) => setState(() => categoria = c),
              onBuscaChanged: (b) => setState(() => busca = b),
              onItemTap: (item) => showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (_) => DetalhesItemModal(item: item, isAdmin: isAdmin),
              ),
            ),
    );
  }
}
