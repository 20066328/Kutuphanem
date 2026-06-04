class TableModel {
  final int id;
  final String libraryName;
  final String floor;
  final double x;
  final double y;
  final double w;
  final double h;
  final bool isAvailable;

  final String name;
  final bool hasPower;
  final bool hasWifi;
  final bool isWindowSide;
  final bool isQuietZone;

  final String type;
  final bool hasAC;

  // İŞTE YENİ KAPASİTE SİSTEMİMİZ
  final int capacity;
  final int occupiedSeats;

  TableModel({
    required this.id,
    required this.libraryName,
    required this.floor,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
    required this.isAvailable,
    this.name = '',
    this.hasPower = false,
    this.hasWifi = true,
    this.isWindowSide = false,
    this.isQuietZone = false,
    this.type = 'default',
    this.hasAC = false,
    this.capacity = 1,
    this.occupiedSeats = 0,
  });

  factory TableModel.fromMap(Map<String, dynamic> data) {
    return TableModel(
      id: data['id'] ?? 0,
      libraryName: data['libraryName'] ?? '',
      floor: data['floor'] ?? 'Zemin Kat',
      x: (data['x'] ?? 0).toDouble(),
      y: (data['y'] ?? 0).toDouble(),
      w: (data['w'] ?? 50).toDouble(),
      h: (data['h'] ?? 50).toDouble(),
      isAvailable: data['isAvailable'] ?? false,
      name: data['name'] ?? '',
      hasPower: data['hasPower'] ?? false,
      hasWifi: data['hasWifi'] ?? false,
      isWindowSide: data['isWindowSide'] ?? false,
      isQuietZone: data['isQuietZone'] ?? false,
      type: data['type'] ?? 'default',
      hasAC: data['hasAC'] ?? false,
      // Veritabanından kapasite verilerini çekiyoruz
      capacity: data['capacity'] ?? 1,
      occupiedSeats: data['occupiedSeats'] ?? 0,
    );
  }
}