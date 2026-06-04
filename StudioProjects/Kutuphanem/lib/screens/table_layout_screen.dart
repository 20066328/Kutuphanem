import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/theme.dart';
import '../models/table_model.dart';
import '../widgets/reservation_bottom_sheet.dart';
import '../widgets/reservation_timer_card.dart';

class TableLayoutScreen extends StatefulWidget {
  final String libraryName;
  final bool initialPower;
  final bool initialWifi;
  final bool initialAC;

  const TableLayoutScreen({
    super.key,
    required this.libraryName,
    this.initialPower = false,
    this.initialWifi = false,
    this.initialAC = false,
  });

  @override
  State<TableLayoutScreen> createState() => _TableLayoutScreenState();
}

class _TableLayoutScreenState extends State<TableLayoutScreen> {
  int? selectedDeskId;
  TableModel? selectedTable;
  String selectedFloor = 'Zemin Kat';
  final double canvasWidth = 360;
  final double canvasHeight = 400;

  // --- YENİ İSİMLERE GÖRE KAT BİLGİSİ ---
  List<String> getFloors() {
    if (widget.libraryName.contains('Üniversite')) return ['Zemin Kat', '1. Kat', '2. Kat', '3. Kat'];
    if (widget.libraryName.contains('Emine')) return ['Zemin Kat', '1. Kat', '2. Kat'];
    if (widget.libraryName.contains('Gençlik')) return ['Zemin Kat', '1. Kat'];
    return ['Zemin Kat'];
  }

  void _showReservationDialog(TableModel table) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ReservationBottomSheet(table: table),
    );
  }

  // --- YENİ İSİMLERE GÖRE CAM KENARI KONUMLANDIRMA ---
  Widget _buildWindow() {
    if (widget.libraryName.contains('Üniversite')) {
      return Positioned(bottom: 0, left: 0, right: 0, child: Container(height: 25, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.lightBlueAccent.withValues(alpha: 0.0), Colors.lightBlueAccent.withValues(alpha: 0.2)]), border: Border(bottom: BorderSide(color: Colors.lightBlueAccent.withValues(alpha: 0.6), width: 3))), child: const Center(child: Text('CAM KENARI', style: TextStyle(color: Colors.lightBlueAccent, fontSize: 10, letterSpacing: 4, fontWeight: FontWeight.bold)))));
    } else if (widget.libraryName.contains('Gençlik')) {
      return Positioned(top: 0, left: 0, right: 0, child: Container(height: 25, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Colors.lightBlueAccent.withValues(alpha: 0.0), Colors.lightBlueAccent.withValues(alpha: 0.2)]), border: Border(top: BorderSide(color: Colors.lightBlueAccent.withValues(alpha: 0.6), width: 3))), child: const Center(child: Text('CAM KENARI', style: TextStyle(color: Colors.lightBlueAccent, fontSize: 10, letterSpacing: 4, fontWeight: FontWeight.bold)))));
    } else if (widget.libraryName.contains('Emine')) {
      return Positioned(top: 0, bottom: 0, left: 0, child: Container(width: 25, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerRight, end: Alignment.centerLeft, colors: [Colors.lightBlueAccent.withValues(alpha: 0.0), Colors.lightBlueAccent.withValues(alpha: 0.2)]), border: Border(left: BorderSide(color: Colors.lightBlueAccent.withValues(alpha: 0.6), width: 3))), child: const Center(child: RotatedBox(quarterTurns: 3, child: Text('CAM KENARI', style: TextStyle(color: Colors.lightBlueAccent, fontSize: 10, letterSpacing: 4, fontWeight: FontWeight.bold))))));
    }
    return const SizedBox.shrink();
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final floors = getFloors();
    final user = FirebaseAuth.instance.currentUser;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final Color topBarBgColor = isDarkMode ? AppTheme.darkBg : Colors.grey.shade200;
    final Color chipBgColor = isDarkMode ? AppTheme.cardBg : Colors.white;
    final Color chipBorderColor = isDarkMode ? AppTheme.borderCol : Colors.grey.shade300;
    final Color canvasBgColor = isDarkMode ? AppTheme.cardBg : Colors.grey.shade300;

    return Scaffold(
      appBar: AppBar(title: Text(widget.libraryName)),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            color: topBarBgColor,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: floors.map((floorName) {
                  final isCurrent = selectedFloor == floorName;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ChoiceChip(
                        label: Text(
                            floorName,
                            style: TextStyle(
                                color: isCurrent ? Colors.white : (isDarkMode ? AppTheme.textSecondary : Colors.black87),
                                fontWeight: FontWeight.bold
                            )
                        ),
                        selected: isCurrent,
                        selectedColor: AppTheme.primary,
                        backgroundColor: chipBgColor,
                        side: BorderSide(color: isCurrent ? AppTheme.primary : chipBorderColor),
                        onSelected: (bool selected) {
                          if (selected) setState(() { selectedFloor = floorName; selectedDeskId = null; selectedTable = null; });
                        }
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          if (user != null)
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('rezervasyonlar').where('userId', isEqualTo: user.uid).where('kutuphaneAd', isEqualTo: widget.libraryName).where('floor', isEqualTo: selectedFloor).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                  final pendingDocs = snapshot.data!.docs.where((doc) => doc['status'] == 'pending').toList();
                  final activeDocs = snapshot.data!.docs.where((doc) => doc['status'] == 'active').toList();

                  if (pendingDocs.isNotEmpty) {
                    final data = pendingDocs.first;
                    return ReservationTimerCard(reservationStartTime: (data['baslangic'] as Timestamp).toDate(), deskId: data['masaId'], libraryName: data['kutuphaneAd'], floor: data['floor'], docId: data.id, arrivalTimeSlot: data['arrivalTimeSlot'] ?? 'simdi');
                  } else if (activeDocs.isNotEmpty) {
                    final res = activeDocs.first;
                    return Container(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppTheme.secondary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.secondary)), child: Row(children: [const Icon(Icons.check_circle, color: AppTheme.secondary, size: 32), const SizedBox(width: 12), Expanded(child: Text('Masa ${res['masaId']} (${res['floor']}) oturumunuz aktif! İyi çalışmalar.', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.secondary)))],));
                  }
                }
                return const SizedBox.shrink();
              },
            ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(Colors.red, 'Kadın'),
                const SizedBox(width: 16),
                _buildLegendItem(Colors.blue, 'Erkek'),
                const SizedBox(width: 16),
                _buildLegendItem(Colors.grey, 'Diğer'),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('masalar').where('libraryName', isEqualTo: widget.libraryName).where('floor', isEqualTo: selectedFloor).snapshots(),
              builder: (context, tableSnapshot) {
                if (!tableSnapshot.hasData) return const Center(child: CircularProgressIndicator());

                return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('rezervasyonlar')
                        .where('kutuphaneAd', isEqualTo: widget.libraryName)
                        .where('floor', isEqualTo: selectedFloor)
                        .snapshots(),
                    builder: (context, resSnapshot) {
                      if (!resSnapshot.hasData) return const Center(child: CircularProgressIndicator());

                      var resDocs = resSnapshot.data!.docs.toList();
                      resDocs.sort((a, b) {
                        final dataA = a.data() as Map<String, dynamic>;
                        final dataB = b.data() as Map<String, dynamic>;
                        Timestamp? tA = dataA['createdAt'] as Timestamp?;
                        Timestamp? tB = dataB['createdAt'] as Timestamp?;

                        if (tA == null && tB == null) return 0;
                        if (tA == null) return 1;
                        if (tB == null) return -1;
                        return tA.compareTo(tB);
                      });

                      Map<int, List<String>> activeOccupants = {};
                      for (var doc in resDocs) {
                        final data = doc.data() as Map<String, dynamic>;
                        if (data['status'] == 'pending' || data['status'] == 'active') {
                          int mId = data['masaId'];
                          String gender = data['userGender'] ?? 'Diğer';
                          activeOccupants.putIfAbsent(mId, () => []).add(gender);
                        }
                      }

                      final Map<int, DocumentSnapshot> uniqueDesks = {};
                      for (var doc in tableSnapshot.data!.docs) {
                        final data = doc.data() as Map<String, dynamic>;
                        uniqueDesks[data['id']] = doc;
                      }

                      List desks = uniqueDesks.values.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        if (widget.initialPower && (data['hasPower'] ?? false) == false) return false;
                        if (widget.initialWifi && (data['hasWifi'] ?? false) == false) return false;
                        if (widget.initialAC && (data['hasAC'] ?? false) == false) return false;
                        return true;
                      }).toList();

                      return Center(
                        child: Container(
                          width: canvasWidth,
                          height: canvasHeight,
                          decoration: BoxDecoration(color: canvasBgColor, border: Border.all(color: AppTheme.borderCol, width: 2), borderRadius: BorderRadius.circular(16), image: const DecorationImage(image: NetworkImage('https://www.toptal.com/designers/subtlepatterns/patterns/grid_dot.png'), repeat: ImageRepeat.repeat, opacity: 0.05)),
                          child: Stack(
                            children: [
                              _buildWindow(),
                              ...desks.map((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                final table = TableModel.fromMap(data);
                                final isSelected = selectedDeskId == table.id;

                                final List<dynamic> occupants = activeOccupants[table.id] ?? [];
                                final bool realIsAvailable = occupants.length < table.capacity;

                                return Positioned(
                                  left: table.x,
                                  top: table.y,
                                  child: GestureDetector(
                                    onTap: () {
                                      if (realIsAvailable) setState(() { selectedDeskId = isSelected ? null : table.id; selectedTable = isSelected ? null : table; });
                                    },
                                    child: TableWidget(table: table, isSelected: isSelected, occupants: occupants),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      );
                    }
                );
              },
            ),
          ),

          if (selectedTable != null)
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: () => _showReservationDialog(selectedTable!),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: AppTheme.primary),
                child: Text('Masa ${selectedTable!.id} Rezerve Et', style: const TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
        ],
      ),
    );
  }
}

class TableWidget extends StatelessWidget {
  final TableModel table;
  final bool isSelected;
  final List<dynamic> occupants;

  const TableWidget({super.key, required this.table, required this.isSelected, required this.occupants});

  @override
  Widget build(BuildContext context) {
    if (table.type == 'circular_5') return _buildCircularTable(table.capacity);
    if (table.type == 'circular_4') return _buildCircularTable(table.capacity);
    if (table.type == 'rect_6_group') return _buildRectTable(width: 90, height: 45, capacity: table.capacity);
    if (table.type == 'dev_12_group') return _buildRectTable(width: 100, height: 50, capacity: table.capacity);
    if (table.type == 'carrel_1') return _buildCarrelTable();
    return Container(width: 40, height: 40, color: Colors.grey);
  }

  // --- YENİ İSİMLERE GÖRE KISALTMALAR (Masa Kodları) ---
  String _getDeskCode() {
    if (table.libraryName.contains('Üniversite')) return 'AÜ-${table.id}';
    if (table.libraryName.contains('Gençlik')) return 'AGM-${table.id}';
    if (table.libraryName.contains('Emine')) return 'EHK-${table.id}';
    return '${table.id}';
  }

  Color _getSeatColor(int seatIndex) {
    if (seatIndex < occupants.length) {
      String gender = occupants[seatIndex];
      if (gender == 'Kadın') return Colors.red;
      if (gender == 'Erkek') return Colors.blue;
      return Colors.grey;
    }
    return Colors.white;
  }

  Color _getStatusColor() {
    if (isSelected) return AppTheme.accent;
    return Colors.white;
  }

  Widget _buildCircularTable(int capacity) {
    Color bgColor = _getStatusColor();
    return SizedBox(
      width: 70, height: 70,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(width: 45, height: 45, decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle, border: Border.all(color: isSelected ? Colors.green : Colors.grey, width: isSelected ? 3 : 1)), child: Center(child: Text(_getDeskCode(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 12)))),
          ...List.generate(capacity, (index) {
            double angle = (360 / capacity) * index;
            return Transform.translate(offset: Offset.fromDirection(angle * (3.14 / 180), 30), child: Container(width: 10, height: 10, decoration: BoxDecoration(color: _getSeatColor(index), shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade400))));
          }),
        ],
      ),
    );
  }

  Widget _buildRectTable({required double width, required double height, required int capacity}) {
    int topSeats = capacity ~/ 2;
    int bottomSeats = capacity - topSeats;
    Color bgColor = _getStatusColor();
    return Column(
      children: [
        SizedBox(width: width, child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(topSeats, (index) => Container(width: 12, height: 8, decoration: BoxDecoration(color: _getSeatColor(index), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey.shade400)))))),
        const SizedBox(height: 4),
        Container(width: width, height: height, decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: isSelected ? Colors.green : Colors.grey, width: isSelected ? 3 : 1)), child: Center(child: Text(_getDeskCode(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 12)))),
        const SizedBox(height: 4),
        SizedBox(width: width, child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(bottomSeats, (index) => Container(width: 12, height: 8, decoration: BoxDecoration(color: _getSeatColor(index + topSeats), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey.shade400)))))),
      ],
    );
  }

  Widget _buildCarrelTable() {
    Color bgColor = _getStatusColor();
    return Container(
      width: 45, height: 45,
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(12), border: Border.all(color: isSelected ? Colors.green : Colors.grey, width: isSelected ? 3 : 1)),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(width: 15, height: 15, decoration: BoxDecoration(color: _getSeatColor(0), borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.grey.shade400))),
          Center(child: Text(_getDeskCode(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 12))),
        ],
      ),
    );
  }
}