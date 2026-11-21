import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/business_profile_options.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/language_service.dart';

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

  late TextEditingController _ownerNameController;
  late TextEditingController _businessNameController;
  late TextEditingController _locationController;
  late TextEditingController _phoneController;
  late TextEditingController _emergencyPhoneController;
  late TextEditingController _customCategoryController;

  late String _selectedCategory;
  late String _selectedLpgType;
  late int _lpgCount;

  @override
  void initState() {
    super.initState();
    final profile = widget.authService.userProfile;

    _ownerNameController = TextEditingController(
      text: (profile?.fullName.trim().isNotEmpty ?? false)
          ? profile!.fullName
          : widget.authService.displayName,
    );
    _businessNameController =
        TextEditingController(text: profile?.businessName ?? 'Warung Makan Kuliner');
    _locationController =
        TextEditingController(text: profile?.locationAddress ?? 'Sentra Kuliner Blok A');
    _phoneController = TextEditingController(text: profile?.phoneNumber ?? '');
    _emergencyPhoneController = TextEditingController(text: profile?.emergencyPhone ?? '');

    final rawCategory = BusinessProfileOptions.normalizeCategoryKey(
      profile?.businessCategory ?? '',
    );
    if (rawCategory.isEmpty) {
      _selectedCategory = BusinessProfileOptions.categories.first;
      _customCategoryController = TextEditingController();
    } else if (BusinessProfileOptions.categories.contains(rawCategory)) {
      _selectedCategory = rawCategory;
      _customCategoryController = TextEditingController();
    } else {
      // Nilai kategori kustom sebelumnya dibuka kembali sebagai 'Lainnya' + isian teksnya
      _selectedCategory = 'Lainnya';
      _customCategoryController = TextEditingController(text: rawCategory);
    }

    _selectedLpgType = BusinessProfileOptions.normalizeLpgTypeKey(
      profile?.lpgType ?? BusinessProfileOptions.lpgTypes.first,
    );
    if (!BusinessProfileOptions.lpgTypes.contains(_selectedLpgType)) {
      _selectedLpgType = BusinessProfileOptions.lpgTypes.first;
    }

    _lpgCount = profile?.lpgCount ?? 2;
  }

  @override
  void dispose() {
    _ownerNameController.dispose();
    _businessNameController.dispose();
    _locationController.dispose();
    _phoneController.dispose();
    _emergencyPhoneController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final lang = LanguageService.instance;
    if (!_formKey.currentState!.validate()) return;

    final resolvedCategory = _selectedCategory == 'Lainnya'
        ? _customCategoryController.text.trim()
        : _selectedCategory;

    final current = widget.authService.userProfile;
    final resolvedOwnerName = _ownerNameController.text.trim().isNotEmpty
        ? _ownerNameController.text.trim()
        : widget.authService.displayName;
    final updated = (current ??
            UserProfile(
              uid: widget.authService.currentUser?.uid ?? 'user',
              fullName: resolvedOwnerName,
              phoneNumber: _phoneController.text.trim(),
              email: widget.authService.email,
              updatedAt: DateTime.now(),
            ))
        .copyWith(
      fullName: resolvedOwnerName,
      phoneNumber: _phoneController.text.trim(),
      businessName: _businessNameController.text.trim(),
      businessCategory: resolvedCategory,
      locationAddress: _locationController.text.trim(),
      lpgType: _selectedLpgType,
      lpgCount: _lpgCount,
      emergencyPhone: _emergencyPhoneController.text.trim(),
      isProfileComplete: true,
      updatedAt: DateTime.now(),
    );

    widget.authService.updateUserProfile(updated);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(lang.t('Profil Usaha Berhasil Disimpan', 'Business Profile Saved Successfully')),
        backgroundColor: AppColors.accentDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;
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
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lang.t('Identitas Usaha Kuliner', 'Culinary Business Identity'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            lang.t('Lengkapi identitas dapur untuk pengawasan aset', 'Complete kitchen profile for asset tracking'),
                            style: const TextStyle(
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
                        // Nama Pemilik / Pengelola
                        Text(lang.t('Nama Pemilik / Pengelola', 'Owner / Manager Name'),
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _ownerNameController,
                          textCapitalization: TextCapitalization.words,
                          decoration: InputDecoration(
                            hintText: lang.t('Contoh: Budi Santoso', 'e.g. Budi Santoso'),
                            prefixIcon: const Icon(Icons.person_outline_rounded, size: 18),
                            filled: true,
                            fillColor: AppColors.surfaceSubtle,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? lang.t('Nama pemilik wajib diisi', 'Owner name is required')
                              : null,
                        ),
                        const SizedBox(height: 14),

                        // Nama Usaha
                        Text(lang.t('Nama Usaha / Kios', 'Business / Stall Name'),
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _businessNameController,
                          decoration: InputDecoration(
                            hintText: lang.t('Contoh: Warung Rames Barokah', 'e.g. Barokah Eatery'),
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
                              (v == null || v.isEmpty) ? lang.t('Nama usaha wajib diisi', 'Business name is required') : null,
                        ),
                        const SizedBox(height: 14),

                        // Kategori Usaha
                        Text(lang.t('Kategori Usaha Kuliner', 'Business Category'),
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedCategory,
                          isExpanded: true,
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
                          items: BusinessProfileOptions.categories
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      BusinessProfileOptions.categoryLabel(c, lang),
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _selectedCategory = v);
                          },
                        ),
                        if (_selectedCategory == 'Lainnya') ...[
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _customCategoryController,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              hintText: lang.t(
                                'Ketik jenis usaha (mis. Toko Kue / Katering Harian)',
                                'Enter business type (e.g. Bakery / Custom Kitchen)',
                              ),
                              hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                              prefixIcon: const Icon(Icons.edit_note_rounded, size: 20),
                              filled: true,
                              fillColor: AppColors.surfaceSubtle,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: AppColors.primaryLight),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                            validator: (v) {
                              if (_selectedCategory == 'Lainnya' &&
                                  (v == null || v.trim().isEmpty)) {
                                return lang.t(
                                  'Jenis usaha harus diisi jika memilih Lainnya',
                                  'Please specify business type when Other is selected',
                                );
                              }
                              return null;
                            },
                          ),
                        ],
                        const SizedBox(height: 14),

                        // Lokasi / Alamat Kios
                        Text(lang.t('Alamat / Lokasi Kios', 'Address / Stall Location'),
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _locationController,
                          decoration: InputDecoration(
                            hintText: lang.t('Contoh: Sentra Kuliner Blok B No. 04', 'e.g. Food Court Block B No. 04'),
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
                        Text(lang.t('Nomor WhatsApp Pemilik', 'Owner WhatsApp Number'),
                            style: const TextStyle(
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
                        Text(
                          lang.t('Tipe Tabung Gas LPG', 'LPG Cylinder Type'),
                          style: const TextStyle(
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
                          items: BusinessProfileOptions.lpgTypes
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t,
                                  child: Text(
                                    BusinessProfileOptions.lpgTypeLabel(t, lang),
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang.t('Jumlah Tabung Terpasang', 'Installed Cylinders Count'),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      lang.t('Total unit tabung aktif', 'Total active cylinder units'),
                                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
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
                        Text(lang.t('Kontak Darurat Sekitar (Opsional)', 'Nearby Emergency Contact (Optional)'),
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _emergencyPhoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            hintText: lang.t('No. Pengelola Pasar / Pemadam', 'Market Security / Fire Dept No.'),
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
                    child: Text(lang.t('Simpan Profil Usaha', 'Save Business Profile'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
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
