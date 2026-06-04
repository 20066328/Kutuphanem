import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // Tarih formatlamak için kanka
import '../theme/theme.dart';

class ReservationHistoryScreen extends StatelessWidget {
  const ReservationHistoryScreen({super.key});

  // Kütüphane adına göre MK-1, MFS-2 gibi kodları oluşturan yardımcı fonksiyon
  String _getDeskCode(String libraryName, int deskId) {
    if (libraryName.contains('Merkez')) return 'MK-$deskId';
    if (libraryName.contains('Mimarlık')) return 'MFS-$deskId';
    if (libraryName.contains('İlçe')) return 'İHK-$deskId';
    return '$deskId';
  }

  // Duruma göre şık renkler ve Türkçe metinler
  Map<String, dynamic> _getStatusDetails(String status) {
    switch (status) {
      case 'active':
        return {'text': 'Aktif Oturum', 'color': AppTheme.secondary}; // Teal
      case 'pending':
        return {'text': 'Onay Bekliyor', 'color': AppTheme.accent}; // Turuncu/Sarı
      default:
        return {'text': 'Tamamlandı', 'color': AppTheme.textSecondary}; // Gri
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.darkBg,
      appBar: AppBar(
        title: const Text('Rezervasyon Geçmişim', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
      ),
      body: user == null
          ? const Center(child: Text('Lütfen önce giriş yapın.', style: TextStyle(color: AppTheme.textPrimary)))
          : StreamBuilder<QuerySnapshot>(
        // Firebase'den kullanıcının tüm rezervasyonlarını çekiyoruz
        stream: FirebaseFirestore.instance
            .collection('rezervasyonlar')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off, size: 64, color: AppTheme.textSecondary),
                  SizedBox(height: 16),
                  Text('Henüz bir rezervasyon geçmişiniz yok.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                ],
              ),
            );
          }

          // Rezervasyonları tarihe göre en yeni en üstte olacak şekilde Dart tarafında sıralıyoruz kanka
          final docs = snapshot.data!.docs;
          docs.sort((a, b) {
            final aTime = (a['baslangic'] as Timestamp).toDate();
            final bTime = (b['baslangic'] as Timestamp).toDate();
            return bTime.compareTo(aTime); // En yeni en başta
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final int deskId = data['masaId'] ?? 0;
              final String libName = data['kutuphaneAd'] ?? '';
              final String floor = data['floor'] ?? '';
              final String status = data['status'] ?? 'completed';

              final DateTime startDateTime = (data['baslangic'] as Timestamp).toDate();
              final String formattedDate = DateFormat('dd.MM.yyyy - HH:mm').format(startDateTime);

              final statusDetails = _getStatusDetails(status);

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderCol),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Sol Taraf: Kütüphane ve Masa Bilgileri
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            libName,
                            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$floor • Masa ${_getDeskCode(libName, deskId)}',
                            style: const TextStyle(color: AppTheme.primary, fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 14, color: AppTheme.textSecondary),
                              const SizedBox(width: 4),
                              Text(formattedDate, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Sağ Taraf: Durum Etiketi (Badge)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: (statusDetails['color'] as Color).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusDetails['color'] as Color),
                      ),
                      child: Text(
                        statusDetails['text'],
                        style: TextStyle(color: statusDetails['color'] as Color, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}