import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class Reproductor extends StatefulWidget {
  const Reproductor({super.key});

  @override
  State<Reproductor> createState() => _ReproductorState();
}

class _ReproductorState extends State<Reproductor> {
  VideoPlayerController? _controller;
  bool _inicializado = false;
  String _tituloPelicula = 'Streaming';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Solo extraemos los argumentos y configuramos el video una única vez de forma segura
    if (!_inicializado) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        _tituloPelicula = args['nombre'] ?? 'Streaming';
      }

      _inicializarVideo();
      _inicializado = true;
    }
  }

  // Función aislada para evitar congelar el hilo principal de Flutter
  Future<void> _inicializarVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse('https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4'),
      );
      
      await _controller!.initialize();
      setState(() {}); // Notifica que ya cargó la estructura del video
      _controller!.play(); // Arranca de inmediato
    } catch (e) {
      debugPrint("Error nativo al reproducir video: $e");
    }
  }

  @override
  void dispose() {
    // CRUCIAL: Detener el video y destruir el controlador ANTES de liberar la pantalla
    // Esto evita que el hilo nativo siga corriendo de fondo y mande el Signal 3
    _controller?.pause();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(_tituloPelicula.toUpperCase()),
        backgroundColor: const Color(0xFF141414),
      ),
      body: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _controller != null && _controller!.value.isInitialized
                ? Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      VideoPlayer(_controller!),
                      VideoProgressIndicator(
                        _controller!,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: Color(0xFF9d4edd),
                          bufferedColor: Colors.white24,
                          backgroundColor: Colors.black,
                        ),
                      ),
                    ],
                  )
                : const Center(child: CircularProgressIndicator(color: Color(0xFF9d4edd))),
          ),
          Padding(
            padding: const EdgeInsets.all(30.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  iconSize: 80,
                  icon: Icon(
                    (_controller != null && _controller!.value.isPlaying) 
                        ? Icons.pause_circle 
                        : Icons.play_circle,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    if (_controller != null && _controller!.value.isInitialized) {
                      setState(() {
                        _controller!.value.isPlaying ? _controller!.pause() : _controller!.play();
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          const Text(
            "Estás viendo contenido en Full HD",
            style: TextStyle(color: Colors.grey),
          )
        ],
      ),
    );
  }
}