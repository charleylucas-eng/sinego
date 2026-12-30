import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

void executarCliqueMouseWeb(WebViewController ctrl, double x, double y) {
  ctrl.runJavaScript("""
    (function() {
      var el = document.elementFromPoint($x, $y);
      if (!el) return;
      var opts = {bubbles: true, cancelable: true, view: window, clientX: $x, clientY: $y, button: 0, buttons: 1};
      el.dispatchEvent(new PointerEvent('pointerdown', opts));
      el.dispatchEvent(new MouseEvent('mousedown', opts));
      el.dispatchEvent(new PointerEvent('pointerup', opts));
      el.dispatchEvent(new MouseEvent('mouseup', opts));
      el.dispatchEvent(new MouseEvent('click', opts));
      if (el.click) el.click();
      var btn = el.closest('button, a, li, [role="button"]');
      if (btn && btn !== el) btn.click();
    })();
  """);
}

void rolarPaginaWeb(WebViewController ctrl, double x, double y, double deltaY) {
  ctrl.runJavaScript("""
    (function() {
      var el = document.elementFromPoint($x, $y);
      while (el && el !== document.body) {
        if (el.scrollHeight > el.clientHeight) { el.scrollBy({top: $deltaY}); return; }
        el = el.parentElement;
      }
      window.scrollBy({top: $deltaY});
    })();
  """);
}

Widget construirOverlayMouse(double x, double y, VoidCallback onVoltar) {
  return Stack(children: [
    Positioned(left: x, top: y, child: IgnorePointer(child: Icon(Icons.near_me, color: Colors.amber, size: 32))),
    Positioned(
      left: 16,
      bottom: 14,
      child: GestureDetector(
        onTap: onVoltar,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.amber)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.arrow_back, color: Colors.amber, size: 18),
            SizedBox(width: 6),
            Text('Voltar (Sair do Mouse)', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ]),
        ),
      ),
    ),
  ]);
}
