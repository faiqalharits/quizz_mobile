import 'package:flutter/material.dart';

class PortfolioPage extends StatelessWidget {
  const PortfolioPage({super.key});

  // Warna Tema Urban Creative (Navy & Oranye)
  final Color primaryDark = const Color(0xFF1A237E); // Deep Navy
  final Color accentColor = const Color(0xFFE65100); // Burnt Orange
  final Color bgLight = const Color(0xFFFBFBFB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: Icon(Icons.menu_open_rounded, color: primaryDark),
        title: Text(
          'URBAN CREATIVE', // Judul konsisten
          style: TextStyle(color: primaryDark, fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CircleAvatar(
              backgroundColor: primaryDark,
              radius: 15,
              child: const Icon(Icons.person, size: 16, color: Colors.white),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul Halaman
            Text(
              'Portfolio',
              style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: primaryDark, height: 1.1),
            ),
            const SizedBox(height: 15),

            // Deskripsi dengan Bar Kiri (Oranye)
            Container(
              padding: const EdgeInsets.only(left: 15),
              decoration: BoxDecoration(border: Border(left: BorderSide(color: accentColor, width: 4))),
              child: Text(
                'A curated selection of architectural digital experiences and bespoke technical solutions crafted at the Atelier.',
                style: TextStyle(color: primaryDark.withOpacity(0.7), fontSize: 15, height: 1.5),
              ),
            ),
            const SizedBox(height: 35),

            // --- KARTU PROYEK 1: LUMINA ANALYTICS (Featured) - DESAIN KHUSUS ---
            _buildFeaturedCard(
              context,
              imageUrl: 'https://via.placeholder.com/600x400.png?text=Lumina+Dashboard',
              title: 'Lumina Analytics',
              description: 'Real-time data orchestration platform...',
            ),
            const SizedBox(height: 25),

            // --- KARTU PROYEK 2: AEON MOBILE - DESAIN STANDAR ---
            _buildStandardCard(
              context,
              imageUrl: 'https://via.placeholder.com/600x400.png?text=Aeon+Mobile',
              title: 'Aeon Mobile',
              description: 'A minimalist wellness tracker focusing on cognitive load management.',
            ),
            const SizedBox(height: 25),

            // --- KARTU PROYEK 3: TACTILE HUB - DESAIN STANDAR ---
            _buildStandardCard(
              context,
              imageUrl: 'https://via.placeholder.com/600x400.png?text=Tactile+Hub',
              title: 'Tactile Hub',
              description: 'IoT bridge connecting heritage analog devices to modern smart home ecosystems.',
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // --- WIDGET HELPER 1: KARTU FEATURED (Tombol Sejajar Teks) ---
  // =========================================================================
  Widget _buildFeaturedCard(
      BuildContext context, {
        required String imageUrl,
        required String title,
        required String description,
      }) {
    return Container(
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardImage(imageUrl: imageUrl, isFeatured: true),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _titleStyle()),
                const SizedBox(height: 10),

                // --- PERBAIKAN DI SINI: MENGGUNAKAN ROW AGAR TEKS & TOMBOL SEJAJAR ---
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center, // Sejajar vertikal tengah
                  children: [
                    // Bagian Teks (Flexible agar teks membungkus jika panjang)
                    Flexible(
                      flex: 3,
                      child: Text(
                        description,
                        style: _descriptionStyle(),
                        maxLines: 2, // Batasi 2 baris agar rapi
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 15),

                    // Bagian Tombol (Warna Navy sesuai tema)
                    Flexible(
                      flex: 2,
                      child: SizedBox(
                        height: 45,
                        width: double.infinity, // Penuhi ruang flexible
                        child: ElevatedButton(
                          onPressed: () => print("Detail $title"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryDark,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 2,
                          ),
                          child: const Text(
                            'View Details',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // --- WIDGET HELPER 2: KARTU STANDAR (Tombol di Bawah) ---
  // =========================================================================
  Widget _buildStandardCard(
      BuildContext context, {
        required String imageUrl,
        required String title,
        required String description,
      }) {
    return Container(
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardImage(imageUrl: imageUrl, isFeatured: false),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _titleStyle()),
                const SizedBox(height: 8),
                Text(description, style: _descriptionStyle()),
                const SizedBox(height: 20),

                // Link "View Details" (Warna Oranye)
                InkWell(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('View Details', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_right_alt, color: accentColor, size: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // --- WIDGET REUSABLE (Sub-komponen) ---
  // =========================================================================

  // Dekorasi Kartu (Bayangan & Border)
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(color: primaryDark.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 8))],
    );
  }

  // Gambar Kartu (Network)
  Widget _buildCardImage({required String imageUrl, required bool isFeatured}) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          child: Image.network(
            imageUrl, height: 200, width: double.infinity, fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) => progress == null ? child : Container(height: 200, color: Colors.grey[100], child: const Center(child: CircularProgressIndicator())),
          ),
        ),
        if (isFeatured)
          Positioned(
            top: 15, left: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(8)),
              child: const Text('FEATURED', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.5)),
            ),
          ),
      ],
    );
  }

  // Gaya Teks
  TextStyle _titleStyle() => TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryDark);
  TextStyle _descriptionStyle() => TextStyle(fontSize: 14, color: primaryDark.withOpacity(0.6), height: 1.4);
}