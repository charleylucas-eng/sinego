import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'tv_garden_view.dart';

class PlayerScreen extends StatefulWidget {
  final String titulo;
  final String streamUrl;
  PlayerScreen({required this.titulo, required this.streamUrl});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  VideoPlayerController? vCtrl;
  ChewieController? cCtrl;
  bool usarPortal = false;
  String urlPortal = '';

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    if (widget.streamUrl.startsWith('PORTAL:')) {
      usarPortal = true;
      urlPortal = widget.streamUrl.replaceFirst('PORTAL:', '');
    } else {
      vCtrl = VideoPlayerController.networkUrl(Uri.parse(widget.streamUrl))
        ..initialize().then((_) {
          if (mounted) {
            setState(() {
              cCtrl = ChewieController(
                videoPlayerController: vCtrl!,
                autoPlay: true,
                allowedScreenSleep: false,
              );
            });
          }
        }).catchError((e) {
          if (mounted) {
            setState(() {
              usarPortal = true;
              urlPortal = 'https://pluto' + '.tv/br/on-demand';
            });
          }
        });
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    vCtrl?.dispose();
    cCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.titulo), backgroundColor: Colors.black),
      body: usarPortal
          ? TvGardenWidget(urlInicial: urlPortal)
          : Center(
              child: cCtrl != null
                  ? Chewie(controller: cCtrl!)
                  : CircularProgressIndicator(color: Color(0xFFE50914)),
            ),
    );
  }
}
