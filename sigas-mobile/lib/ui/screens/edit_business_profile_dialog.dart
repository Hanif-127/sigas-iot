import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';

/// Dialog Lengkapi / Edit Profil Usaha Kuliner
class EditBusinessProfileDialog extends StatefulWidget {
  final AuthService authService;

  const EditBusinessProfileDialog({super.key, required this.authService});

  static Future<void> show(BuildContext context, AuthService authService) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => EditBusinessProfileDialog(authService: authService),
    );
  }

  @override
  State<EditBusinessProfileDialog> createState() => _EditBusinessProfileDialogState();
}

class _EditBusinessProfileDialogState extends State<EditBusinessProfileDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _businessNameController;
  late TextEditingController _locationController;
  late TextEditingController _phoneController;
  late TextEditingController _emergencyPhoneController;

  late String _selectedCategory;
  late String _selectedLpgType;
  late int _lpgCount;

  final List<String> _categories = [
    'Warung Nasi / Warteg',
    'Kios Bakso / Mie Ayam',
    'Fast Food / Ayam Goreng',
    'Street Food / Kios Gerobak',
    'Katering / Dapur Sentral',
    'Kafe / Kedai Kopi',
    'Lainnya',
  ];

  final List<String> _lpgTypes = [
    'LPG 3 kg (Melon)',
    'Bright Gas 5.5 kg',
    'Bright Gas 12 kg',
    'LPG Komersial 50 kg',
  ];

  @override
  void initState() {
    super.initState();
    final profile = widget.authService.userProfile;

    _businessNameController =
        TextEditingController(text: profile?.businessName ?? 'Warung Makan Kuliner');
    _locationController =
        TextEditingController(text: profile?.locationAddress ?? 'Sentra Kuliner Blok A');
    _phoneController = TextEditingController(text: profile?.phoneNumber ?? '');
    _emergencyPhoneController = TextEditingController(text: profile?.emergencyPhone ?? '');

    _selectedCategory = profile?.businessCategory ?? _categories.first;
    if (!_categories.contains(_selectedCategory)) {
      _selectedCategory = _categories.first;
    }

    _selectedLpgType = profile?.lpgType ?? _lpgTypes.first;
    if (!_lpgTypes.contains(_selectedLpgType)) {
      _selectedLpgType = _lpgTypes.first;
    }

    _lpgCount = profile?.lpgCount ?? 2;
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!_formKey.currentState!.validate()) return;

    final current = widget.authService.userProfile;
    final updated = (current ??
            UserProfile(
              uid: widget.authService.currentUser?.uid ?? 'user',
              fullName: widget.authService.displayName,
              phoneNumber: _phoneController.text.trim(),
              email: widget.authService.email,
              updatedAt: DateTime.now(),
            ))
        .copyWith(
      phoneNumber: _phoneController.text.trim(),
      businessName: _businessNameController.text.trim(),
      businessCategory: _selectedCategory,
      locationAddress: _locationController.text.trim(),
      lpgType: _selectedLpgType,
      lpgCount: _lpgCount,
      emergencyPhone: _emergencyPhoneController.text.trim(),
      updatedAt: DateTime.now(),
    );

    widget.authService.updateUserProfile(updated);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil Usaha Berhasil Disimpan'),
        backgroundColor: AppColors.accentDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final availableHeight = mediaQuery.size.height - mediaQuery.viewInsets.bottom;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.surfaceElevated,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: availableHeight * 0.9,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.storefront_rounded,
                          color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Identitas Usaha Kuliner',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Lengkapi identitas dapur untuk pengawasan aset',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 14),

                // Form Fields (Scrollable)
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Nama Usaha
                        const Text('Nama Usaha / Kios',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _businessNameController,
                          decoration: InputDecoration(
                            hintText: 'Contoh: Warung Rames Barokah',
                            prefixIcon: const Icon(Icons.store_rounded, size: 18),
                            filled: true,
                            fillColor: AppColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Nama usaha wajib diisi' : null,
                        ),
                        const SizedBox(height: 14),

                        // Kategori Usaha
                        const Text('Kategori Usaha Kuliner',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          decoration: InputDecoration(
                            prefixIcon:
                                const Icon(Icons.restaurant_menu_rounded, size: 18),
                            filled: true,
                            fillColor: AppColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          items: _categories
                              .map((c) =>
                                  DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13))))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedCategory = v);
                          },
                        ),
                        const SizedBox(height: 14),

                        // Lokasi / Alamat Kios
                        const Text('Alamat / Lokasi Kios',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _locationController,
                          decoration: InputDecoration(
                            hintText: 'Contoh: Sentra Kuliner Blok B No. 04',
                            prefixIcon: const Icon(Icons.location_on_outlined, size: 18),
                            filled: true,
                            fillColor: AppColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Nomor WhatsApp Pemilik
                        const Text('Nomor WhatsApp Pemilik',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            hintText: '0812-3456-7890',
                            prefixIcon: const Icon(Icons.phone_outlined, size: 18),
                            filled: true,
                            fillColor: AppColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Spesifikasi Tabung Gas LPG
                        const Text(
                          'Tipe Tabung Gas LPG',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedLpgType,
                          isExpanded: true,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.propane_tank_outlined, size: 20),
                            filled: true,
                            fillColor: AppColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          items: _lpgTypes
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(
                                    t,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedLpgType = v);
                          },
                        ),
                        const SizedBox(height: 14),

                        // Jumlah Tabung Gas
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Jumlah Tabung Terpasang',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Total unit tabung aktif',
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      if (_lpgCount > 1) {
                                        setState(() => _lpgCount--);
                                      }
                                    },
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: AppColors.border),
                                      ),
                                      child: const Icon(Icons.remove, size: 18, color: AppColors.textPrimary),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 14),
                                    child: Text(
                                      '$_lpgCount',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      setState(() => _lpgCount++);
                                    },
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: AppColors.border),
                                      ),
                                      child: const Icon(Icons.add, size: 18, color: AppColors.textPrimary),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Kontak Darurat
                        const Text('Kontak Darurat Sekitar (Opsional)',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _emergencyPhoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            hintText: 'No. Pengelola Pasar / Pemadam',
                            prefixIcon: const Icon(Icons.emergency_outlined, size: 18),
                            filled: true,
                            fillColor: AppColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Tombol Simpan
                SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Simpan Profil Usaha',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
