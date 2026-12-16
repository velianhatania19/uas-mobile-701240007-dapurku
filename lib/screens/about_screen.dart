import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  final bool isTab;

  const AboutScreen({super.key, this.isTab = false});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !isTab,
        title: const Text('Tentang DapurKu'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.soup_kitchen_rounded,
                      size: 52,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'DapurKu',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Versi 1.0.0 • Catatan Resep & Porsi Masakan'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Deskripsi Aplikasi',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'DapurKu membantu mencatat resep masakan sehari-hari secara lokal dengan SQLite, menyaring resep berdasarkan kategori atau favorit, serta menyesuaikan takaran bahan berdasarkan jumlah porsi.',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 20),
              const Card(
                elevation: 0,
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengembang',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4),
                      Text('Velia Nhatania Elvetta • NIM 701240007'),
                      Text(
                        'Sistem Informasi • UIN Sulthan Thaha Saifuddin Jambi',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
