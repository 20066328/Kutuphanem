import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/theme.dart';
import '../services/database_service.dart';
import 'table_layout_screen.dart';
import 'profile_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseService _dbService = DatabaseService();

  bool _reqPower = false;
  bool _reqWifi = false;
  bool _reqWindow = false;
  bool _reqQuiet = false;

  @override
  void initState() {
    super.initState();
    _initDatabase();
  }

  void _initDatabase() async {
    try {
      await _dbService.seedDatabase();
    } catch (e) {
      debugPrint("KÜTÜPHANEM FİREBASE HATASI: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final secondaryColor = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Çalışma Alanları', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, size: 26),
            onPressed: () {
              showSearch(context: context, delegate: LibrarySearchDelegate());
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline_rounded, size: 26),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
            },
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser?.uid)
                  .snapshots(),
              builder: (context, userSnapshot) {
                String displayName = 'Kullanıcı';

                if (userSnapshot.hasData && userSnapshot.data!.exists) {
                  final userData = userSnapshot.data!.data() as Map<String, dynamic>;
                  displayName = userData['name'] ?? 'Kullanıcı';
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Merhaba, $displayName 👋',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: secondaryColor),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Bugün nerede çalışmak istersin?',
                      style: TextStyle(fontSize: 16, color: secondaryColor.withValues(alpha: 0.5)),
                    ),
                  ],
                );
              },
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                _buildFilterChip('Priz', Icons.power_rounded, primaryColor, _reqPower, (val) => setState(() => _reqPower = val)),
                _buildFilterChip('Wi-Fi', Icons.wifi_rounded, secondaryColor, _reqWifi, (val) => setState(() => _reqWifi = val)),
                _buildFilterChip('Pencere', Icons.window_rounded, secondaryColor, _reqWindow, (val) => setState(() => _reqWindow = val)),
                _buildFilterChip('Sessiz', Icons.volume_off_rounded, secondaryColor, _reqQuiet, (val) => setState(() => _reqQuiet = val)),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('kutuphaneler').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Kütüphane verisi yükleniyor...', style: TextStyle(color: Colors.grey)));
                }

                final docs = snapshot.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final String name = data['name'] ?? 'İsimsiz Kütüphane';
                    final String address = data['address'] ?? 'Adres Belirtilmemiş';
                    final String imageUrl = data['imageUrl'] ?? 'https://images.unsplash.com/photo-1568667256549-094345857637?auto=format&fit=crop&w=800&q=80';

                    return _buildLibraryCard(name, address, imageUrl, () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => TableLayoutScreen(libraryName: name)
                          )
                      );
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon, Color color, bool isSelected, Function(bool) onSelected) {
    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: FilterChip(
        avatar: Icon(icon, color: isSelected ? Colors.white : color, size: 18),
        label: Text(label, style: TextStyle(color: isSelected ? Colors.white : color, fontWeight: FontWeight.w600)),
        selected: isSelected,
        onSelected: onSelected,
        selectedColor: color,
        backgroundColor: Colors.transparent,
        checkmarkColor: Colors.white,
        side: BorderSide(color: color.withValues(alpha: 0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Widget _buildLibraryCard(String name, String address, String imageUrl, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5))],
          image: DecorationImage(
            image: NetworkImage(imageUrl),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.5), BlendMode.darken),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on, color: AppTheme.secondary, size: 16),
                  const SizedBox(width: 4),
                  Expanded(child: Text(address, style: const TextStyle(color: Colors.white70, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LibrarySearchDelegate extends SearchDelegate {
  @override
  String get searchFieldLabel => 'Kütüphane Ara...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(backgroundColor: AppTheme.darkBg, elevation: 0),
      inputDecorationTheme: const InputDecorationTheme(border: InputBorder.none, hintStyle: TextStyle(color: AppTheme.textSecondary)),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(icon: const Icon(Icons.clear, color: AppTheme.primary), onPressed: () => query = ''),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(icon: const Icon(Icons.arrow_back, color: AppTheme.primary), onPressed: () => close(context, null));
  }

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults();

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults();

  Widget _buildSearchResults() {
    if (query.isEmpty) {
      return Container(
          color: AppTheme.darkBg,
          child: const Center(child: Text('Aramak istediğiniz kütüphaneyi yazın.', style: TextStyle(color: AppTheme.textSecondary)))
      );
    }

    return Container(
      color: AppTheme.darkBg,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('kutuphaneler').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final results = snapshot.data!.docs.where((doc) {
            final name = doc['name'].toString().toLowerCase();
            return name.contains(query.toLowerCase());
          }).toList();

          if (results.isEmpty) return const Center(child: Text('Sonuç bulunamadı.', style: TextStyle(color: AppTheme.textSecondary)));

          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              final data = results[index].data() as Map<String, dynamic>;
              return ListTile(
                leading: const Icon(Icons.account_balance, color: AppTheme.secondary),
                title: Text(data['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: Text(data['address'], style: const TextStyle(color: AppTheme.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => TableLayoutScreen(libraryName: data['name'])));
                },
              );
            },
          );
        },
      ),
    );
  }
}