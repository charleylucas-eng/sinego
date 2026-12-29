import 'package:flutter/material.dart';

class TecladoVirtualTV extends StatelessWidget {
  final Function(String) onTecla;
  final VoidCallback onApagar;

  TecladoVirtualTV({required this.onTecla, required this.onApagar});

  final List<String> teclas = [
    '1','2','3','4','5','6','7','8','9','0',
    'q','w','e','r','t','y','u','i','o','p',
    'a','s','d','f','g','h','j','k','l','_',
    'z','x','c','v','b','n','m','@','.','-',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text('Use as setas e OK do controle remoto', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
      SizedBox(height: 10),
      GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 10, crossAxisSpacing: 4, mainAxisSpacing: 4, childAspectRatio: 1.1),
        itemCount: teclas.length,
        itemBuilder: (c, i) => ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1E2433), padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
          onPressed: () => onTecla(teclas[i]),
          child: Text(teclas[i], style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
      SizedBox(height: 8),
      Row(children: [
        Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1E2433)), onPressed: () => onTecla('@gmail.com'), child: Text('@gmail.com', style: TextStyle(fontSize: 11)))),
        SizedBox(width: 4),
        Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1E2433)), onPressed: () => onTecla('@hotmail.com'), child: Text('@hotmail.com', style: TextStyle(fontSize: 11)))),
        SizedBox(width: 4),
        ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade900), onPressed: onApagar, icon: Icon(Icons.backspace, size: 16), label: Text('Apagar', style: TextStyle(fontSize: 11))),
      ]),
    ]);
  }
}
