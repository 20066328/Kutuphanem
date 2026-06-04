import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedDatabase() async {
    final libCollection = _db.collection('kutuphaneler');
    var libSnapshots = await libCollection.get();

    // Veritabanı doluysa bir daha üstüne yazma
    if (libSnapshots.docs.isNotEmpty) {
      return;
    }

    // --- YENİ İSİMLER VE GERÇEK ADRESLER BURADA ---
    List<Map<String, dynamic>> allLibraries = [
      {
        'name': 'Alanya Üniversitesi',
        'address': 'Alanya Üniversitesi, Cikcilli Mah. Saraybeleni Cd. No:7, 07400 Alanya/Antalya',
        'imageUrl': 'https://images.unsplash.com/photo-1568667256549-094345857637?auto=format&fit=crop&w=800&q=80'
      },
      {
        'name': 'Alanya Gençlik Merkezi',
        'address': 'Saray Mah. Pelitlik Cd. No:19, 07400 Alanya/Antalya',
        'imageUrl': 'https://images.unsplash.com/photo-1541829070764-84a7d30dd3f3?auto=format&fit=crop&w=800&q=80'
      },
      {
        'name': 'Emine Hacıkura Kütüphanesi',
        'address': 'Şekerhane Mah. Eczacılar Sk. No:2, 07400 Alanya/Antalya',
        'imageUrl': 'https://images.unsplash.com/photo-1521587760476-6c12a4b040da?auto=format&fit=crop&w=800&q=80'
      }
    ];

    for (var lib in allLibraries) await libCollection.add(lib);

    List<Map<String, dynamic>> allDesks = [];

    // 1. Alanya Üniversitesi (Eski Merkez Kütüphanesi)
    int uniId = 1;
    List<String> uniFloors = ['Zemin Kat', '1. Kat', '2. Kat', '3. Kat'];
    for (var floor in uniFloors) {
      for (int i = 0; i < 4; i++) allDesks.add({'id': uniId++, 'libraryName': 'Alanya Üniversitesi', 'floor': floor, 'x': 20.0, 'y': 20.0 + (i * 75.0), 'type': 'rect_6_group', 'isAvailable': true, 'capacity': 6, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
      for (int i = 0; i < 3; i++) allDesks.add({'id': uniId++, 'libraryName': 'Alanya Üniversitesi', 'floor': floor, 'x': 145.0, 'y': 50.0 + (i * 85.0), 'type': 'circular_4', 'isAvailable': true, 'capacity': 4, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
      for (int i = 0; i < 4; i++) allDesks.add({'id': uniId++, 'libraryName': 'Alanya Üniversitesi', 'floor': floor, 'x': 250.0, 'y': 20.0 + (i * 75.0), 'type': 'rect_6_group', 'isAvailable': true, 'capacity': 6, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
    }

    // 2. Alanya Gençlik Merkezi (Eski Mimarlık Fakültesi)
    int genclikId = 1;
    List<String> genclikFloors = ['Zemin Kat', '1. Kat'];
    for (var floor in genclikFloors) {
      allDesks.add({'id': genclikId++, 'libraryName': 'Alanya Gençlik Merkezi', 'floor': floor, 'x': 50.0, 'y': 30.0, 'type': 'dev_12_group', 'isAvailable': true, 'capacity': 12, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
      allDesks.add({'id': genclikId++, 'libraryName': 'Alanya Gençlik Merkezi', 'floor': floor, 'x': 210.0, 'y': 30.0, 'type': 'dev_12_group', 'isAvailable': true, 'capacity': 12, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
      for (int i = 0; i < 3; i++) allDesks.add({'id': genclikId++, 'libraryName': 'Alanya Gençlik Merkezi', 'floor': floor, 'x': 20.0, 'y': 110.0 + (i * 70.0), 'type': 'rect_6_group', 'isAvailable': true, 'capacity': 6, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
      for (int i = 0; i < 3; i++) allDesks.add({'id': genclikId++, 'libraryName': 'Alanya Gençlik Merkezi', 'floor': floor, 'x': 250.0, 'y': 110.0 + (i * 70.0), 'type': 'rect_6_group', 'isAvailable': true, 'capacity': 6, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
      allDesks.add({'id': genclikId++, 'libraryName': 'Alanya Gençlik Merkezi', 'floor': floor, 'x': 145.0, 'y': 140.0, 'type': 'circular_5', 'isAvailable': true, 'capacity': 5, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
      allDesks.add({'id': genclikId++, 'libraryName': 'Alanya Gençlik Merkezi', 'floor': floor, 'x': 145.0, 'y': 240.0, 'type': 'circular_5', 'isAvailable': true, 'capacity': 5, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
    }

    // 3. Emine Hacıkura Kütüphanesi (Eski İlçe Halk Kütüphanesi)
    int emineId = 1;
    List<String> emineFloors = ['Zemin Kat', '1. Kat', '2. Kat'];
    for (var floor in emineFloors) {
      for (int i = 0; i < 5; i++) allDesks.add({'id': emineId++, 'libraryName': 'Emine Hacıkura Kütüphanesi', 'floor': floor, 'x': 60.0, 'y': 20.0 + (i * 65.0), 'type': 'rect_6_group', 'isAvailable': true, 'capacity': 6, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
      for (int i = 0; i < 5; i++) allDesks.add({'id': emineId++, 'libraryName': 'Emine Hacıkura Kütüphanesi', 'floor': floor, 'x': 210.0, 'y': 20.0 + (i * 65.0), 'type': 'rect_6_group', 'isAvailable': true, 'capacity': 6, 'hasPower': true, 'hasWifi': true, 'hasAC': true});
    }

    final collection = _db.collection('masalar');
    for (var desk in allDesks) await collection.add(desk);
  }

  Future<void> createReservation({
    required int deskId,
    required String libraryName,
    required String floor,
    required DateTime start,
    required DateTime end,
    required String timeSlot,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DocumentSnapshot userDoc = await _db.collection('users').doc(user.uid).get();
    String userGender = 'Diğer';
    if (userDoc.exists && userDoc.data() != null) {
      userGender = (userDoc.data() as Map<String, dynamic>)['gender'] ?? 'Diğer';
    }

    await _db.collection('rezervasyonlar').add({
      'masaId': deskId,
      'kutuphaneAd': libraryName,
      'floor': floor,
      'userId': user.uid,
      'baslangic': Timestamp.fromDate(start),
      'bitis': Timestamp.fromDate(end),
      'status': 'pending',
      'arrivalTimeSlot': timeSlot,
      'userGender': userGender,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> verifyCheckIn(String docId) async {
    await _db.collection('rezervasyonlar').doc(docId).update({
      'status': 'active',
      'checkInTime': FieldValue.serverTimestamp(),
    });
  }
}