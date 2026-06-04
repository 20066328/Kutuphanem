import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'table_layout_screen.dart';
import '../theme/theme.dart';

class LibraryListScreen extends StatefulWidget {
  const LibraryListScreen({super.key});

  @override
  State<LibraryListScreen> createState() => _LibraryListScreenState();
}

class _LibraryListScreenState extends State<LibraryListScreen> {
  String searchKey = '';
  final DatabaseService _dbService = DatabaseService();

  // Ana sayfadaki filtre durumları
  bool hasPower = false;
  bool hasWifi = false;
  bool hasAC = false;

  final List<Map<String, String>> libraries = [
    {'name': 'Merkez Kütüphanesi', 'loc': 'Kampüs İçi Çalışma Alanı'},
    {'name': 'Mimarlık Fakültesi Salonu', 'loc': 'Kuzey Kampüs - Çizim Alanı'},
    {'name': 'İlçe Halk Kütüphanesi', 'loc': 'Şehir Merkezi - Sessiz Alan'},
  ];

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.user;

    List filteredLib = libraries.where((lib) {
      return lib['name']!.toLowerCase().contains(searchKey.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kütüphaneler'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload_rounded, color: AppTheme.secondary),
            tooltip: 'Masaları Yükle',
            onPressed: () async {
              try {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kat planları yükleniyor...'), backgroundColor: AppTheme.accent),
                );
                await _dbService.seedDatabase();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tüm katlar başarıyla yüklendi! 🎉'), backgroundColor: AppTheme.secondary),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Yükleme hatası: $e'), backgroundColor: AppTheme.error),
                  );
                }
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.error),
            onPressed: () => authService.signOut(),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Merhaba, ${user?.displayName ?? "Kullanıcı"} 👋', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Bugün nerede çalışmak istersin?', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),

            // ARAMA BARBARI
            Container(
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderCol),
              ),
              child: TextField(
                style: const TextStyle(color: AppTheme.textPrimary),
                onChanged: (val) => setState(() => searchKey = val),
                decoration: const InputDecoration(
                  hintText: 'Kütüphane ara...',
                  prefixIcon: Icon(Icons.search, color: AppTheme.primary),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ANA SAYFA FİLTRELERİ
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Priz', Icons.power, hasPower, (val) => setState(() => hasPower = val)),
                  const SizedBox(width: 8),
                  _buildFilterChip('Wi-Fi', Icons.wifi, hasWifi, (val) => setState(() => hasWifi = val)),
                  const SizedBox(width: 8),
                  _buildFilterChip('Klima', Icons.ac_unit, hasAC, (val) => setState(() => hasAC = val)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: filteredLib.isEmpty
                  ? const Center(child: Text('Aradığınız kütüphane bulunamadı.'))
                  : ListView.builder(
                itemCount: filteredLib.length,
                itemBuilder: (context, index) {
                  return _buildLibCard(context, filteredLib[index]['name']!, filteredLib[index]['loc']!);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon, bool isSelected, Function(bool) onSelected) {
    return FilterChip(
      label: Text(label, style: TextStyle(color: isSelected ? Colors.white : AppTheme.textSecondary, fontSize: 13)),
      avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : AppTheme.primary),
      selected: isSelected,
      selectedColor: AppTheme.primary,
      backgroundColor: AppTheme.darkBg,
      showCheckmark: false,
      side: BorderSide(color: isSelected ? AppTheme.primary : AppTheme.borderCol),
      onSelected: onSelected,
    );
  }

  Widget _buildLibCard(BuildContext context, String name, String loc) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: const CircleAvatar(backgroundColor: AppTheme.borderCol, child: Icon(Icons.account_balance, color: AppTheme.primary)),
        title: Text(name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
        subtitle: Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(loc, style: Theme.of(context).textTheme.bodyMedium)),
        trailing: ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TableLayoutScreen(
                libraryName: name,
                // Ana sayfadaki filtreleri kroki ekranına gönderiyoruz
                initialPower: hasPower,
                initialWifi: hasWifi,
                initialAC: hasAC,
              ),
            ),
          ),
          child: const Text('Seç'),
        ),
      ),
    );
  }
}