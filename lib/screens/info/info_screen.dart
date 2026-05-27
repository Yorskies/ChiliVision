import 'package:flutter/material.dart';

/// Placeholder screen for the Disease Information tab.
///
/// This screen will eventually hold a list of disease reference
/// cards with symptoms, causes, and treatment information.
class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Informasi Penyakit'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Placeholder icon representing the info/encyclopedia feature
              Icon(
                Icons.eco_outlined,
                size: 72,
                color: theme.colorScheme.primary.withAlpha(100),
              ),
              const SizedBox(height: 24),
              Text(
                'Informasi Penyakit',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Daftar referensi penyakit tanaman cabai beserta gejala dan penanganannya akan ditampilkan di sini.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodyMedium?.color?.withAlpha(153),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
