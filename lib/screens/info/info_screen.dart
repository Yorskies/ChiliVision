import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Data model representing a chili plant leaf condition/disease.
class LeafCondition {
  final String title;
  final String description;
  final String imageAsset;

  const LeafCondition({
    required this.title,
    required this.description,
    required this.imageAsset,
  });
}

/// The InfoScreen displays a list of detectable chili leaf conditions.
class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  /// The static data for the 5 detectable classes.
  static const List<LeafCondition> _conditions = [
    LeafCondition(
      title: 'Daun Sehat (Healthy)',
      description:
          'Permukaan daun bersih, halus, dan berwarna hijau seragam tanpa adanya kerutan, bercak, atau kelainan bentuk.',
      imageAsset: 'assets/images/healthy.jpeg',
    ),
    LeafCondition(
      title: 'Bercak Daun (Leaf Spot)',
      description:
          'Terdapat bercak melingkar dengan bagian tengah berwarna abu-abu/putih dan tepi cokelat tua (pola mata katak). Penyakit ini disebabkan oleh infeksi jamur patogen Cercospora capsici.',
      imageAsset: 'assets/images/leaf_spot.jpg',
    ),
    LeafCondition(
      title: 'Daun Keriting (Leaf Curl)',
      description:
          'Morfologi daun tampak berkerut, sangat terdistorsi, dan menggulung. Sering disebabkan oleh serangan hama Thrips parvispinus atau infeksi virus mosaik (Pepper leaf curl virus).',
      imageAsset: 'assets/images/leaf_curl.jpg',
    ),
    LeafCondition(
      title: 'Daun Menguning (Yellowish)',
      description:
          'Klorosis atau degradasi pigmen hijau yang masif, biasanya dimulai dari tulang daun (vein clearing) akibat infeksi Begomovirus (Pepper yellow leaf curl virus / PepYLCV).',
      imageAsset: 'assets/images/yellowish.jpg',
    ),
    LeafCondition(
      title: 'Kutu Kebul (Whitefly)',
      description:
          'Adanya hama serangga kecil bersayap putih (Bemisia tabaci), koloni serbuk lilin putih di bawah permukaan daun, dan kadang disertai jamur embun jelaga berwarna gelap.',
      imageAsset: 'assets/images/whitefly.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Informasi Penyakit Daun'),
        centerTitle: true,
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16.0),
        itemCount: _conditions.length,
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final condition = _conditions[index];
          return _ConditionCard(condition: condition);
        },
      ),
    );
  }
}

/// A custom card widget to display a single leaf condition.
class _ConditionCard extends StatelessWidget {
  final LeafCondition condition;

  const _ConditionCard({required this.condition});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.viewfinderBg, // Solid dark grey background
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Leading Image Container ──
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF424242), // Solid slightly lighter grey fallback
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: const Color(0xFF424242), width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              condition.imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Tampilan fallback jika gambar gagal dimuat
                return const Icon(
                  Icons.image_not_supported_rounded,
                  color: Colors.white54,
                  size: 32,
                );
              },
            ),
          ),
          const SizedBox(width: 16),

          // ── Text Content ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  condition.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  condition.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFFE0E0E0), // Solid light grey
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
