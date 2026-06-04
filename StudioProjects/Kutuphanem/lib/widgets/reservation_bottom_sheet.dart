import 'package:flutter/material.dart';
import '../models/table_model.dart';
import '../services/database_service.dart';
import '../theme/theme.dart';

class ReservationBottomSheet extends StatefulWidget {
  final TableModel table;
  const ReservationBottomSheet({super.key, required this.table});

  @override
  State<ReservationBottomSheet> createState() => _ReservationBottomSheetState();
}

class _ReservationBottomSheetState extends State<ReservationBottomSheet> {
  final DatabaseService _dbService = DatabaseService();
  String? selectedTimeSlot;
  bool hasError = false;
  bool isSubmitting = false; // YENİ: Çoklu tıklamayı (aynı anda 2 kere rezerve etmeyi) önlemek için eklendi

  bool reqPower = false;
  bool reqWifi = false;
  bool reqAC = false;

  void _submitReservation() async {
    if (selectedTimeSlot == null) {
      setState(() => hasError = true);
      return;
    }

    // Eğer zaten butona basıldıysa ve işlem sürüyorsa tekrar basılmasını engelle
    if (isSubmitting) return;

    setState(() {
      hasError = false;
      isSubmitting = true;
    });

    DateTime now = DateTime.now();
    DateTime endTime = now.add(const Duration(minutes: 45));

    try {
      await _dbService.createReservation(
        deskId: widget.table.id,
        libraryName: widget.table.libraryName,
        floor: widget.table.floor,
        start: now,
        end: endTime,
        timeSlot: selectedTimeSlot!,
      );

      if (mounted) {
        Navigator.pop(context); // Sayfayı kapat
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rezervasyon oluşturuldu! Koltuğunuz ayrıldı. 🎉'),
            backgroundColor: AppTheme.secondary,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppTheme.darkBg,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- ÜST KISIM: BİLGİLER VE FİLTRELER ---
            Padding(
              padding: const EdgeInsets.only(top: 24, left: 20, right: 20, bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Masa Rezervasyonu',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.primary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${widget.table.libraryName} - ${widget.table.floor} (${widget.table.id} Numaralı Alan)',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 24),

                  const Text('İstediğiniz Donanımlar', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary, fontSize: 15)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildFeatureChip('Priz', Icons.power, reqPower, (val) => setState(() => reqPower = val)),
                      const SizedBox(width: 8),
                      _buildFeatureChip('Wi-Fi', Icons.wifi, reqWifi, (val) => setState(() => reqWifi = val)),
                      const SizedBox(width: 8),
                      _buildFeatureChip('Klima', Icons.ac_unit, reqAC, (val) => setState(() => reqAC = val)),
                    ],
                  ),
                ],
              ),
            ),

            const Divider(color: AppTheme.borderCol, height: 1, thickness: 1),

            // --- ALT KISIM: ONAY VE ZAMAN SEÇİMİ ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppTheme.cardBg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: hasError ? AppTheme.error.withValues(alpha: 0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: hasError ? AppTheme.error : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ne Zaman Geleceksiniz?',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: hasError ? AppTheme.error : AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildTimeButton('Şimdi', 'simdi'),
                            _buildTimeButton('10-30 Dk', '10-30'),
                            _buildTimeButton('1-2 Saat', '1-2'),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: isSubmitting ? null : _submitReservation,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 54),
                      backgroundColor: AppTheme.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 4,
                      shadowColor: AppTheme.primary.withValues(alpha: 0.4),
                    ),
                    child: isSubmitting
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                        : const Text('Rezerve Et', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureChip(String label, IconData icon, bool isSelected, Function(bool) onSelected) {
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

  Widget _buildTimeButton(String label, String slotValue) {
    final isSelected = selectedTimeSlot == slotValue;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: InkWell(
          onTap: () {
            setState(() {
              selectedTimeSlot = slotValue;
              hasError = false;
            });
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.secondary : AppTheme.darkBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isSelected ? AppTheme.secondary : AppTheme.borderCol),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}