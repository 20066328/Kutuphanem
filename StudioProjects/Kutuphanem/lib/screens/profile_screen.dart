import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../theme/theme.dart';
import '../theme/theme_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _isUploading = false;

  Future<void> _pickAndUploadImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 30,
        maxWidth: 400,
        maxHeight: 400,
      );
      if (pickedFile == null) return;

      setState(() => _isUploading = true);

      File file = File(pickedFile.path);
      List<int> imageBytes = await file.readAsBytes();
      String base64Image = base64Encode(imageBytes);

      await _db.collection('users').doc(user!.uid).update({'photoUrl': base64Image});

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil fotoğrafı güncellendi! 🎉'), backgroundColor: AppTheme.secondary));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppTheme.error));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Profil Fotoğrafı Seç', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSourceButton(Icons.camera_alt, 'Kamera', () {
                  Navigator.pop(context);
                  _pickAndUploadImage(ImageSource.camera);
                }),
                _buildSourceButton(Icons.photo_library, 'Galeri', () {
                  Navigator.pop(context);
                  _pickAndUploadImage(ImageSource.gallery);
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(radius: 30, backgroundColor: AppTheme.primary.withValues(alpha: 0.2), child: Icon(icon, color: AppTheme.primary, size: 30)),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: AppTheme.textPrimary)),
        ],
      ),
    );
  }

  void _showEditProfileDialog(Map<String, dynamic> currentData) {
    final TextEditingController nameController = TextEditingController(text: currentData['name'] ?? '');
    String selectedGender = currentData['gender'] ?? 'Belirtilmedi';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                backgroundColor: AppTheme.cardBg,
                title: const Text('Profili Düzenle', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                        controller: nameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Ad Soyad', labelStyle: TextStyle(color: AppTheme.textSecondary))
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedGender == 'Belirtilmedi' ? null : selectedGender,
                      dropdownColor: AppTheme.darkBg,
                      style: const TextStyle(color: Colors.white),
                      hint: const Text('Cinsiyet Seçin', style: TextStyle(color: AppTheme.textSecondary)),
                      items: ['Kadın', 'Erkek', 'Diğer'].map((String value) => DropdownMenuItem<String>(value: value, child: Text(value))).toList(),
                      onChanged: (newValue) => setStateDialog(() => selectedGender = newValue!),
                    ),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal', style: TextStyle(color: AppTheme.textSecondary))),
                  ElevatedButton(
                    onPressed: () async {
                      await _db.collection('users').doc(user!.uid).set({'name': nameController.text.trim(), 'gender': selectedGender}, SetOptions(merge: true));
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                    child: const Text('Kaydet'),
                  ),
                ],
              );
            }
        );
      },
    );
  }

  void _showChangePasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
            builder: (context, setStateDialog) {
              return AlertDialog(
                backgroundColor: AppTheme.cardBg,
                title: const Text('Şifre Değiştir', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: oldPasswordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Mevcut Şifreniz', labelStyle: TextStyle(color: AppTheme.textSecondary)),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: newPasswordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(labelText: 'Yeni Şifre', labelStyle: TextStyle(color: AppTheme.textSecondary)),
                    ),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal', style: TextStyle(color: AppTheme.textSecondary))),
                  ElevatedButton(
                    onPressed: isLoading ? null : () async {
                      setStateDialog(() => isLoading = true);
                      try {
                        AuthCredential credential = EmailAuthProvider.credential(email: user!.email!, password: oldPasswordController.text.trim());
                        await user!.reauthenticateWithCredential(credential);
                        await user!.updatePassword(newPasswordController.text.trim());

                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Şifreniz başarıyla güncellendi! 🎉'), backgroundColor: Colors.green));
                      } catch (e) {
                        setStateDialog(() => isLoading = false);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hata: Mevcut şifrenizi yanlış girdiniz!'), backgroundColor: AppTheme.error));
                      }
                    },
                    child: isLoading ? const CircularProgressIndicator() : const Text('Güncelle'),
                  ),
                ],
              );
            }
        );
      },
    );
  }

  void _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const LoginScreen()), (route) => false);
  }

  Color _getGenderColor(String gender) {
    if (gender == 'Kadın') return Colors.pinkAccent;
    if (gender == 'Erkek') return Colors.blueAccent;
    return AppTheme.primary;
  }

  ImageProvider? _getProfileImage(String urlOrBase64) {
    if (urlOrBase64.isEmpty) return null;
    if (urlOrBase64.startsWith('http')) return NetworkImage(urlOrBase64);
    try {
      return MemoryImage(base64Decode(urlOrBase64));
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Profilim', style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _db.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());

          Map<String, dynamic> userData = {};
          if (snapshot.hasData && snapshot.data!.exists) userData = snapshot.data!.data() as Map<String, dynamic>;

          final String name = userData['name'] ?? 'Kullanıcı Adı Yok';
          final String gender = userData['gender'] ?? 'Belirtilmedi';
          final String photoUrl = userData['photoUrl'] ?? '';
          final Color genderColor = _getGenderColor(gender);

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20), border: Border.all(color: genderColor.withValues(alpha: 0.5), width: 2)),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _showImageSourceDialog,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 100, height: 100,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: genderColor, width: 3),
                                  image: photoUrl.isNotEmpty && _getProfileImage(photoUrl) != null
                                      ? DecorationImage(image: _getProfileImage(photoUrl)!, fit: BoxFit.cover)
                                      : null
                              ),
                              child: _isUploading
                                  ? const CircularProgressIndicator()
                                  : (photoUrl.isEmpty ? Icon(Icons.person, size: 50, color: genderColor) : null),
                            ),
                            Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle), child: const Icon(Icons.camera_alt, color: Colors.white, size: 18)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
                      if (gender != 'Belirtilmedi') ...[
                        const SizedBox(height: 8),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: genderColor.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)), child: Text(gender, style: TextStyle(color: genderColor, fontWeight: FontWeight.bold, fontSize: 12))),
                      ]
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSettingsTile(icon: Icons.edit, title: 'Profili Düzenle', subtitle: 'Ad ve cinsiyetinizi güncelleyin', onTap: () => _showEditProfileDialog(userData), textColor: textColor),
                        const SizedBox(height: 12),
                        _buildSettingsTile(icon: Icons.lock_reset_rounded, title: 'Şifre Değiştir', subtitle: 'Şifrenizi uygulama içinden güncelleyin', onTap: _showChangePasswordDialog, textColor: textColor),
                        const SizedBox(height: 12),
                        _buildSwitchTile(icon: Icons.dark_mode, title: 'Karanlık Tema', subtitle: 'Göz yormayan arayüz', value: context.watch<ThemeProvider>().isDarkMode, onChanged: (val) => context.read<ThemeProvider>().toggleTheme(val), textColor: textColor),
                        const SizedBox(height: 24),

                        Text('Rezervasyon Geçmişim', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                        const SizedBox(height: 12),

                        // --- YENİLENMİŞ, HATASIZ REZERVASYON AKIŞI ---
                        StreamBuilder<QuerySnapshot>(
                          // DİKKAT: Firebase İndeks hatası vermesin diye orderBy'ı sildik!
                          stream: _db.collection('rezervasyonlar')
                              .where('userId', isEqualTo: user?.uid)
                              .snapshots(),
                          builder: (context, resSnapshot) {
                            if (resSnapshot.connectionState == ConnectionState.waiting) return const CircularProgressIndicator();
                            if (!resSnapshot.hasData || resSnapshot.data!.docs.isEmpty) {
                              return const Text('Henüz onaylanmış bir rezervasyon geçmişiniz yok.', style: TextStyle(color: AppTheme.textSecondary));
                            }

                            // 1. ADIM: Sadece QR okutulmuş (active) veya bitmiş olanları al (pending olanları gizle)
                            var allDocs = resSnapshot.data!.docs.where((doc) {
                              var data = doc.data() as Map<String, dynamic>;
                              return data['status'] != 'pending';
                            }).toList();

                            // 2. ADIM: Tarihe göre kendi içimizde sıralıyoruz (Firebase hatasını atlatmak için)
                            allDocs.sort((a, b) {
                              var dataA = a.data() as Map<String, dynamic>;
                              var dataB = b.data() as Map<String, dynamic>;
                              Timestamp? tA = dataA['createdAt'] as Timestamp?;
                              Timestamp? tB = dataB['createdAt'] as Timestamp?;
                              if (tA == null && tB == null) return 0;
                              if (tA == null) return 1;
                              if (tB == null) return -1;
                              return tB.compareTo(tA); // En yeniler en üstte
                            });

                            // 3. ADIM: Sadece en son 10 tanesini göster
                            var displayDocs = allDocs.take(10).toList();

                            if (displayDocs.isEmpty) {
                              return const Text('Henüz onaylanmış bir rezervasyon geçmişiniz yok.', style: TextStyle(color: AppTheme.textSecondary));
                            }

                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: displayDocs.length,
                              itemBuilder: (context, index) {
                                var res = displayDocs[index].data() as Map<String, dynamic>;

                                DateTime resDate = DateTime.now();
                                if (res['baslangic'] != null) {
                                  resDate = (res['baslangic'] as Timestamp).toDate();
                                }
                                String formattedDate = "${resDate.day.toString().padLeft(2,'0')}/${resDate.month.toString().padLeft(2,'0')}/${resDate.year} - ${resDate.hour.toString().padLeft(2,'0')}:${resDate.minute.toString().padLeft(2, '0')}";

                                String status = res['status'] ?? 'pending';
                                String statusText;
                                Color statusColor;

                                if (status == 'active') {
                                  statusText = 'Masada (Aktif)';
                                  statusColor = AppTheme.secondary;
                                } else {
                                  statusText = 'Tamamlandı';
                                  statusColor = Colors.grey;
                                }

                                return Card(
                                  color: Theme.of(context).cardColor,
                                  margin: const EdgeInsets.only(bottom: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isDarkMode ? AppTheme.borderCol : Colors.grey.shade300)),
                                  child: ListTile(
                                    leading: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                                      child: Icon(Icons.history, color: statusColor),
                                    ),
                                    title: Text('${res['kutuphaneAd']} - ${res['floor']}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: textColor)),
                                    subtitle: Text('Masa ID: ${res['masaId']} \n$formattedDate', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: statusColor.withValues(alpha: 0.5))),
                                      child: Text(statusText, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _signOut,
                    icon: const Icon(Icons.logout, color: AppTheme.error),
                    label: const Text('Çıkış Yap', style: TextStyle(color: AppTheme.error)),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), side: const BorderSide(color: AppTheme.error, width: 1.5), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsTile({required IconData icon, required String title, required String subtitle, required VoidCallback onTap, required Color textColor}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDarkMode ? AppTheme.borderCol : Colors.grey.shade300)),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppTheme.secondary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppTheme.secondary)),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12))])),
            const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({required IconData icon, required String title, required String subtitle, required bool value, required Function(bool) onChanged, required Color textColor}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDarkMode ? AppTheme.borderCol : Colors.grey.shade300)),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: AppTheme.secondary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AppTheme.secondary)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12))])),
          Switch(
              value: value,
              onChanged: onChanged,
              thumbColor: WidgetStatePropertyAll(AppTheme.primary),
              trackColor: WidgetStatePropertyAll(AppTheme.primary.withValues(alpha: 0.5))
          ),
        ],
      ),
    );
  }
}