import 'package:cloud_firestore/cloud_firestore.dart';

class ReservationModel {
  final String? id; // Firebase Document ID
  final int masaId;
  final String kutuphaneAd;
  final String floor;
  final String userId;
  final DateTime baslangic;
  final DateTime bitis;
  final String status; // 'pending' veya 'active'

  ReservationModel({
    this.id,
    required this.masaId,
    required this.kutuphaneAd,
    required this.floor,
    required this.userId,
    required this.baslangic,
    required this.bitis,
    required this.status,
  });

  factory ReservationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReservationModel(
      id: doc.id,
      masaId: data['masaId'] ?? 0,
      kutuphaneAd: data['kutuphaneAd'] ?? '',
      floor: data['floor'] ?? 'Zemin Kat',
      userId: data['userId'] ?? '',
      baslangic: (data['baslangic'] as Timestamp).toDate(),
      bitis: (data['bitis'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
    );
  }
}