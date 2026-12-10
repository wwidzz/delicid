import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:share_plus/share_plus.dart';
import '../data/favorite_recipe_data.dart';

class RecipeDetailPage extends StatelessWidget {
  final Map<String, dynamic> recipe;

  const RecipeDetailPage({
    super.key,
    required this.recipe,
  });

  @override
  Widget build(BuildContext context) {
    final List<dynamic> tools = recipe['tools'] ?? [];
    final List<dynamic> ingredients = recipe['ingredients'] ?? [];
    final List<dynamic> steps = recipe['steps'] ?? [];
    final String imagePath = recipe['image']?.toString() ?? '';

    // MENGELOMPOKKAN INSTRUKSI RESEP
    final List<String> formattedSteps = [];

    final bool hasStepMarkers = steps.any((step) {
      return RegExp(
        r'^(?:step\s*)?\d+[\s.:)]*$',
        caseSensitive: false,
      ).hasMatch(step.toString().trim());
    });

    if (hasStepMarkers) {
      String currentInstruction = '';

      for (final step in steps) {
        final line = step.toString().trim();

        if (line.isEmpty) continue;

        final isMarker = RegExp(
          r'^(?:step\s*)?\d+[\s.:)]*$',
          caseSensitive: false,
        ).hasMatch(line);

        if (isMarker) {
          if (currentInstruction.isNotEmpty) {
            formattedSteps.add(currentInstruction.trim());
          }
          currentInstruction = '';
        } else {
          currentInstruction +=
              '${currentInstruction.isEmpty ? '' : ' '}$line';
        }
      }

      if (currentInstruction.isNotEmpty) {
        formattedSteps.add(currentInstruction.trim());
      }
    } else {
      formattedSteps.addAll(
        steps
            .map((step) => step.toString().trim())
            .where((step) => step.isNotEmpty),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe['name'] ?? 'Detail Resep'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Bagikan Resep',
            onPressed: () {
              Share.share('Cek resep ${recipe['name']} yang lezat ini di aplikasi DelicId!');
            },
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF8F3EA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // NAVBAR
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 50,
                vertical: 18,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text(
                    'DelicId',
                    style: TextStyle(
                      fontFamily: 'Diplomata',
                      fontSize: 28,
                      color: Color(0xFF493B32),
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Color(0xFF493B32),
                    ),
                    label: const Text(
                      'Kembali',
                      style: TextStyle(
                        color: Color(0xFF493B32),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // GAMBAR RESEP
            Padding(
              padding: const EdgeInsets.fromLTRB(60, 40, 60, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: imagePath.startsWith('http')
                    ? Image.network(
                        imagePath,
                        width: double.infinity,
                        height: 350,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _imageFallback();
                        },
                      )
                    : Image.asset(
                        imagePath,
                        width: double.infinity,
                        height: 350,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _imageFallback();
                        },
                      ),
              ),
            ),

            // INFORMASI RESEP
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 60,
                vertical: 35,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NAMA RESEP
                  Text(
                    recipe['name']?.toString() ?? 'Nama Resep',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF493B32),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // RATING
                  ValueListenableBuilder<Map<String, double>>(
                    valueListenable: FavoriteRecipeData.recipeRatings,
                    builder: (context, ratings, child) {
                      final currentRating =
                          FavoriteRecipeData.displayRatingFor(recipe);

                      return KeyedSubtree(
                        key: ValueKey(
                          '${FavoriteRecipeData.recipeRatingKey(recipe)}:$currentRating',
                        ),
                        child: RatingBar.builder(
                          initialRating: currentRating,
                          minRating: 1,
                          direction: Axis.horizontal,
                          allowHalfRating: true,
                          itemCount: 5,
                          itemSize: 26,
                          itemBuilder: (context, _) =>
                              const Icon(Icons.star, color: Color(0xFFD69B2D)),
                          onRatingUpdate: (rating) {
                            FavoriteRecipeData.setRecipeRating(recipe, rating);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Rating diberikan: ${rating.toStringAsFixed(1)} bintang',
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // DESKRIPSI
                  Text(
                    recipe['description']?.toString() ??
                        'Belum ada deskripsi resep.',
                    style: const TextStyle(
                      fontSize: 17,
                      color: Color(0xFF66564C),
                      height: 1.6,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // ALAT
                  _sectionTitle(
                    icon: Icons.kitchen_outlined,
                    title: 'Alat',
                  ),
                  const SizedBox(height: 15),
                  _whiteBox(
                    child: _bulletList(tools),
                  ),

                  const SizedBox(height: 35),

                  // BAHAN
                  _sectionTitle(
                    icon: Icons.shopping_basket_outlined,
                    title: 'Bahan',
                  ),
                  const SizedBox(height: 15),
                  _whiteBox(
                    child: _bulletList(ingredients),
                  ),

                  const SizedBox(height: 35),

                  // CARA MEMBUAT
                  _sectionTitle(
                    icon: Icons.restaurant_menu,
                    title: 'Cara Membuat',
                  ),
                  const SizedBox(height: 15),

                  _whiteBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(
                        formattedSteps.length,
                        (index) {
                          return Padding(
                          padding: const EdgeInsets.only(bottom: 25),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // NOMOR LINGKARAN
                              Container(
                                width: 45,
                                height: 45,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF493B32),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 20),

                              // JUDUL DAN INSTRUKSI
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Langkah ${index + 1}',
                                      style: const TextStyle(
                                        fontSize: 17,
                                        color: Color(0xFF66564C),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    Text(
                                      formattedSteps[index],
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF66564C),
                                        height: 1.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 50),
                ],
              ),
            ),

            // FOOTER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              color: const Color(0xFF493B32),
              child: const Column(
                children: [
                  Text(
                    'DelicId',
                    style: TextStyle(
                      fontFamily: 'Diplomata',
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Cooking & Bakery',
                    style: TextStyle(
                      fontFamily: 'Palace',
                      fontSize: 20,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    '© 2026 DelicId',
                    style: TextStyle(
                      color: Colors.white60,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // GAMBAR CADANGAN JIKA GAMBAR GAGAL DIMUAT
  Widget _imageFallback() {
    return Container(
      width: double.infinity,
      height: 350,
      color: const Color(0xFFEFD5B8),
      child: const Center(
        child: Icon(
          Icons.restaurant,
          size: 80,
          color: Color(0xFF493B32),
        ),
      ),
    );
  }

  // DAFTAR ALAT DAN BAHAN
  Widget _bulletList(List<dynamic> items) {
    if (items.isEmpty) {
      return const Text(
        'Belum ada data.',
        style: TextStyle(
          fontSize: 16,
          color: Color(0xFF66564C),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '• ',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF493B32),
                ),
              ),
              Expanded(
                child: Text(
                  item.toString(),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF66564C),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // JUDUL BAGIAN
  Widget _sectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: const Color(0xFF493B32),
          size: 28,
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Color(0xFF493B32),
          ),
        ),
      ],
    );
  }

  // KOTAK PUTIH
  Widget _whiteBox({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
