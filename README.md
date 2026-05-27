# ChiliVision (Proof of Concept - PoC)

ChiliVision adalah proyek aplikasi mobile berbasis Flutter yang dirancang sebagai **Proof of Concept (PoC)** untuk mendeteksi penyakit pada tanaman cabai secara real-time dan offline. Aplikasi ini bertujuan membantu petani dalam melakukan identifikasi penyakit tanaman sejak dini secara langsung di lahan (edge inference).

## Fitur Utama (PoC State)
- **Beranda (Camera Viewfinder):** Menggunakan paket `camera` untuk menyediakan preview kamera real-time dengan tombol kendali (Mulai/Berhenti) guna menghemat daya baterai.
- **Debug Panel:** Memantau metrik performa sistem seperti Latensi Inferensi, Frame Per Second (FPS), Penggunaan RAM, serta informasi Baterai & Suhu perangkat.
- **Informasi:** Layar edukatif mengenai jenis penyakit tanaman cabai (dalam pengembangan).
- **Tentang Aplikasi:** Halaman yang memuat informasi pengembang (Anri Anugerah Marpaung, S.Kom) beserta spesifikasi teknis edge computing.

## Teknologi & Arsitektur
- **Framework:** Flutter (Dart)
- **State Management:** Lightweight state management (`ValueNotifier` & `ValueListenableBuilder`) untuk rendering debug panel berkecepatan tinggi tanpa membebani performa kamera.
- **Rencana Engine ML:** TensorFlow Lite (SSD-MobileNet V3) untuk proses deteksi offline sepenuhnya di perangkat (Edge Computing).

---
*Catatan: Proyek ini saat ini berada dalam tahap Proof of Concept (PoC) untuk validasi antarmuka dan manajemen lifecycle kamera sebelum integrasi model TFLite.*
