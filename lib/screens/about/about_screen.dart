import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Screen for displaying the About / App Information tab.
///
/// Contains the app's description, developer information, and technical details.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Tentang Aplikasi'),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: AppColors.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildAppDescriptionCard(),
            const SizedBox(height: 32),
            _buildSectionTitle('Informasi Pengembang'),
            const SizedBox(height: 16),
            _buildDeveloperInfo(),
            const SizedBox(height: 32),
            _buildSectionTitle('Spesifikasi Teknis'),
            const SizedBox(height: 16),
            _buildTechnicalSpecs(),
            const SizedBox(height: 32), // Extra padding at the bottom
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildAppDescriptionCard() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: AppColors.viewfinderBg, // Solid dark grey
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ChiliVision',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Aplikasi pendeteksi penyakit tanaman cabai secara real-time dan offline. Ditenagai oleh model SSD-MobileNet V3 yang dioptimalkan untuk membantu petani dalam mengidentifikasi penyakit tanaman secara dini dan akurat.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFFE0E0E0), // Solid light gray
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeveloperInfo() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildListTile(
            icon: Icons.person_outline_rounded,
            title: 'Pengembang',
            subtitle: 'Armila Sakinah Hasibuan',
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildListTile(
            icon: Icons.school_outlined,
            title: 'Program Studi',
            subtitle: 'Teknologi Informasi',
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildListTile(
            icon: Icons.account_balance_outlined,
            title: 'Institusi',
            subtitle: 'Universitas Sumatera Utara',
          ),
        ],
      ),
    );
  }

  Widget _buildTechnicalSpecs() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildListTile(
            icon: Icons.memory_outlined,
            title: 'Machine Learning',
            subtitle: 'Powered by TensorFlow Lite',
          ),
          const Divider(height: 1, color: AppColors.divider),
          _buildListTile(
            icon: Icons.speed_outlined,
            title: 'Inference Mode',
            subtitle: 'Edge Computing / Offline Inference',
          ),
        ],
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.scaffoldBg, // Solid background
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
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
