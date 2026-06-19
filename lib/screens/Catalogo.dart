import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// 1. MODELO DE DATOS SENCILLO
class Pelicula {
  final String titulo;
  final String sinopsis; 
  final String portadaUrl;
  final String anio;

  Pelicula({
    required this.titulo,
    required this.sinopsis,
    required this.portadaUrl,
    required this.anio,
  });
}

class Catalogo extends StatefulWidget {
  const Catalogo({super.key});

  @override
  State<Catalogo> createState() => _CatalogoState();
}

class _CatalogoState extends State<Catalogo> {
  String categoriaSeleccionada = 'Populares';
  List<Pelicula> peliculasMostrar = [];
  bool cargando = true;
  final String apiKey = "6b87e35a"; 

  final Map<String, String> busquedaPorCategoria = {
    'Populares': 'Marvel',       
    'Tendencias': 'Star Wars',   
    'Nuevas Llegadas': '2026',   
  };

  @override
  void initState() {
    super.initState();
    cargarPeliculasDeApi();
  }

  // 2. ÚNICA PETICIÓN HTTP (Mapea todo de un solo golpe)
  Future<void> cargarPeliculasDeApi() async {
    setState(() => cargando = true);

    String terminoBusqueda = busquedaPorCategoria[categoriaSeleccionada] ?? 'Movie';
    final url = Uri.parse('http://www.omdbapi.com/?apikey=$apiKey&s=$terminoBusqueda&type=movie');
    
    try {
      final respuesta = await http.get(url);
      if (respuesta.statusCode == 200) {
        final datosJson = json.decode(respuesta.body);
        
        if (datosJson['Response'] == 'True' && datosJson['Search'] != null) {
          List resultados = datosJson['Search'];
          
          setState(() {
            peliculasMostrar = resultados.map((item) {
              return Pelicula(
                titulo: item['Title'] ?? 'Sin título',
                // Simplificación: Usamos el año como sinopsis temporal o un texto fijo descriptivo
                sinopsis: "Una increíble aventura del universo de $terminoBusqueda lanzada en el año ${item['Year']}.", 
                portadaUrl: (item['Poster'] != null && item['Poster'] != 'N/A') 
                    ? item['Poster'] 
                    : 'https://via.placeholder.com/400x600',
                anio: item['Year'] ?? 'N/A',
              );
            }).toList();
          });
        }
      }
    } catch (e) {
      debugPrint("Error: $e");
    }

    setState(() => cargando = false);
  }

  // 3. EL MODAL DIRECTO (Ya no necesita cargar nada de internet al hacer clic)
  void _mostrarSinopsisModal(BuildContext context, Pelicula pelicula) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1F1F1F),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pelicula.titulo.toUpperCase(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 5),
              Text(
                "Año: ${pelicula.anio} | Categoría: $categoriaSeleccionada",
                style: const TextStyle(color: Color(0xFF9d4edd), fontWeight: FontWeight.bold, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Text(
                pelicula.sinopsis, 
                style: const TextStyle(color: Colors.grey, fontSize: 14, height: 1.3),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9d4edd),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: () {
                  Navigator.pop(context); 
                  Navigator.pushNamed(
                    context,
                    '/reproductor',
                    arguments: {'nombre': pelicula.titulo},
                  );
                },
                child: const Text("REPRODUCIR AHORA", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("UPFLIX CATALOGO", style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF141414),
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FILA DE CATEGORIAS
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: Row(
              children: ['Populares', 'Tendencias', 'Nuevas Llegadas'].map((cat) {
                final esSeleccionado = categoriaSeleccionada == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: esSeleccionado ? const Color(0xFF9d4edd) : const Color(0xFF1F1F1F),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (categoriaSeleccionada != cat) {
                        setState(() => categoriaSeleccionada = cat);
                        cargarPeliculasDeApi();
                      }
                    },
                    child: Text(cat),
                  ),
                );
              }).toList(),
            ),
          ),
          
          // REJILLA DE PELÍCULAS
          Expanded(
            child: cargando
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF9d4edd)))
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 2 / 3,
                    ),
                    itemCount: peliculasMostrar.length,
                    itemBuilder: (context, index) {
                      final peli = peliculasMostrar[index];
                      return GestureDetector(
                        onTap: () => _mostrarSinopsisModal(context, peli), // Abre directo el modal sin esperar
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Image.network(peli.portadaUrl, fit: BoxFit.cover),
                              ),
                              Positioned.fill(
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [Colors.transparent, Colors.black87],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 12, left: 10, right: 10,
                                child: Text(
                                  peli.titulo,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  maxLines: 1, overflow: TextOverflow.ellipsis,
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}