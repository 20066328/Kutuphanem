import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/qr_scanner_screen.dart';
import '../theme/theme.dart';

class ReservationTimerCard extends StatefulWidget {
  final DateTime reservationStartTime;
  final int deskId;
  final String libraryName;
  final String floor;
  final String docId;
  final String arrivalTimeSlot; // YENİ PARAMETRE BURADA KANKA

  const ReservationTimerCard({
    super.key,
    required this.reservationStartTime,
    required this.deskId,
    required this.libraryName,
    required this.floor,
    required this.docId,
    required this.arrivalTimeSlot, // YENİ PARAMETRE BURADA
  });

  @override
  State<ReservationTimerCard> createState() => _ReservationTimerCardState();
}

class _ReservationTimerCardState extends State<ReservationTimerCard> {
  Timer? _timer;
  Duration _timeLeft = Duration.zero;
  bool _canCancel = true;

  @override
  void initState() {
    super.initState();
    _calculate();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) => _calculate());
  }

  void _calculate() {
    // KULLANICININ SEÇTİĞİ ZAMANA GÖRE DİNAMİK SÜRE HESABI
    int allowedMinutes = 15; // 'simdi' için varsayılan 15 dakika
    if (widget.arrivalTimeSlot == '10-30') allowedMinutes = 30;
    if (widget.arrivalTimeSlot == '1-2') allowedMinutes = 120; // 2 saat = 120 dakika

    final deadline = widget.reservationStartTime.add(Duration(minutes: allowedMinutes));
    final diff = deadline.difference(DateTime.now());

    if (mounted) {
      setState(() {
        if (diff.isNegative) {
          _timeLeft = Duration.zero;
          _canCancel = false;
          _timer?.cancel();
        } else {
          _timeLeft = diff;
        }
      });
    }
  }

  Future<void> _cancel() async {
    try {
      await FirebaseFirestore.instance.collection('rezervasyonlar').doc(widget.docId).delete();
      var query = await FirebaseFirestore.instance.collection('masalar').where('id', isEqualTo: widget.deskId).where('libraryName', isEqualTo: widget.libraryName).where('floor', isEqualTo: widget.floor).limit(1).get();
      if (query.docs.isNotEmpty) {
        var doc = query.docs.first;
        int currentOccupied = doc['occupiedSeats'] ?? 1;
        int newOccupied = currentOccupied > 0 ? currentOccupied - 1 : 0;
        await FirebaseFirestore.instance.collection('masalar').doc(doc.id).update({'occupiedSeats': newOccupied, 'isAvailable': true});
      }
    } catch (e) { debugPrint("İptal hatası: $e"); }
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  String _getDeskCode() {
    if (widget.libraryName.contains('Merkez')) return 'MK-${widget.deskId}';
    if (widget.libraryName.contains('Mimarlık')) return 'MFS-${widget.deskId}';
    if (widget.libraryName.contains('İlçe')) return 'İHK-${widget.deskId}';
    return widget.deskId.toString();
  }

  // SÜREYİ ŞIK GÖSTEREN YARDIMCI METOT (2 Saat olunca HH:MM:SS formatına geçer)
  String get _formattedTime {
    if (_timeLeft.inHours > 0) {
      return '${_timeLeft.inHours.toString().padLeft(2, '0')}:${(_timeLeft.inMinutes % 60).toString().padLeft(2, '0')}:${(_timeLeft.inSeconds % 60).toString().padLeft(2, '0')}';
    }
    return '${_timeLeft.inMinutes.toString().padLeft(2, '0')}:${(_timeLeft.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.cardBg, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.accent, width: 1.5), boxShadow: [BoxShadow(color: AppTheme.accent.withValues(alpha: 0.1), blurRadius: 10, spreadRadius: 1)]),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Masa ${_getDeskCode()} (${widget.floor})', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 16)),
                const SizedBox(height: 4),
                Text('QR Okutmak İçin Kalan: $_formattedTime', style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Row(
            children: [
              if (_canCancel) IconButton(onPressed: _cancel, icon: const Icon(Icons.cancel, color: AppTheme.error), tooltip: 'İptal Et'),
              Container(
                decoration: BoxDecoration(color: AppTheme.secondary.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: IconButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => QRScannerScreen(deskId: widget.deskId, docId: widget.docId, libraryName: widget.libraryName))),
                  icon: const Icon(Icons.qr_code_scanner, color: AppTheme.secondary, size: 28), tooltip: 'Karekod Okut',
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}