import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/database_service.dart';
import '../theme/theme.dart';

class QRScannerScreen extends StatefulWidget {
  final int deskId;
  final String docId;
  final String libraryName;

  const QRScannerScreen({super.key, required this.deskId, required this.docId, required this.libraryName});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final DatabaseService _dbService = DatabaseService();
  bool isProcessing = false;

  // YENİ İSİMLERE GÖRE KOD EŞLEŞTİRME
  String _getExpectedCode() {
    if (widget.libraryName.contains('Üniversite')) return 'AÜ-${widget.deskId}';
    if (widget.libraryName.contains('Gençlik')) return 'AGM-${widget.deskId}';
    if (widget.libraryName.contains('Emine')) return 'EHK-${widget.deskId}';
    return widget.deskId.toString();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String scannedCode = barcodes.first.rawValue ?? '';
      final String expectedCode = _getExpectedCode();

      setState(() => isProcessing = true);

      if (scannedCode.trim().toUpperCase() == expectedCode.toUpperCase()) {
        try {
          await _dbService.verifyCheckIn(widget.docId);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Harika! Masanız doğrulandı, iyi çalışmalar. 🎉'), backgroundColor: AppTheme.secondary),
            );
            Navigator.pop(context);
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppTheme.error));
            setState(() => isProcessing = false);
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Hata: Yanlış masa! Lütfen $expectedCode numaralı karekodu okutun.'), backgroundColor: AppTheme.error),
          );
        }
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => isProcessing = false);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Karekod Okut'), backgroundColor: AppTheme.darkBg),
      body: Column(
        children: [
          Expanded(child: MobileScanner(onDetect: _onDetect)),
          Container(
            padding: const EdgeInsets.all(24),
            child: Text(_getExpectedCode(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}