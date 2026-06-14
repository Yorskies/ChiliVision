import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Menampilkan *bottom sheet* untuk pengaturan model ML dan hardware delegate.
void showInferenceSettingsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true, // Memungkinkan ukuran menyesuaikan isi
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => const _InferenceSettingsSheet(),
  );
}

class _InferenceSettingsSheet extends StatefulWidget {
  const _InferenceSettingsSheet();

  @override
  State<_InferenceSettingsSheet> createState() =>
      _InferenceSettingsSheetState();
}

class _InferenceSettingsSheetState extends State<_InferenceSettingsSheet> {
  // ── State Sementara (Mock State) ──
  // Nantinya state ini bisa diambil dari SharedPreferences / state manager global
  String _selectedModel = 'Int8';
  String _selectedDelegate = 'CPU';

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Pengaturan Inferensi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(), // Mengurangi padding bawaan icon
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Tipe Model ──
            const Text(
              'Tipe Model (Arsitektur & Kuantisasi)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            _buildSegmentedControl(
              options: ['Float32', 'Int8'],
              selectedValue: _selectedModel,
              onChanged: (val) => setState(() => _selectedModel = val),
            ),
            const SizedBox(height: 24),

            // ── Hardware Delegate ──
            const Text(
              'Hardware Delegate (Akselerator)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            _buildSegmentedControl(
              options: ['CPU', 'GPU', 'NNAPI'],
              selectedValue: _selectedDelegate,
              onChanged: (val) => setState(() => _selectedDelegate = val),
            ),
            const SizedBox(height: 32),

            // ── Tombol Terapkan ──
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  // TODO: Di masa depan, trigger reload Interpreter TFLite di sini
                  // menggunakan widget.onSettingsChanged(model, delegate)
                  Navigator.pop(context);
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Menyiapkan model $_selectedModel dengan $_selectedDelegate...'),
                      backgroundColor: const Color(0xFF333333),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: const Text(
                  'Simpan & Terapkan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Membuat custom segmented control yang aman dari metode `.withOpacity()`
  /// dan sepenuhnya menggunakan warna solid sesuai aturan UI.
  Widget _buildSegmentedControl({
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onChanged,
  }) {
    return Row(
      children: options.map((option) {
        final isSelected = option == selectedValue;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(option),
            child: Container(
              margin: EdgeInsets.only(
                right: option != options.last ? 8.0 : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : const Color(0xFFF5F5F5), // scaffoldBg
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.divider,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                option,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
