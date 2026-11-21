import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/business_profile_options.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/language_service.dart';

/// Halaman Wajib Melengkapi Profil Pengelola & Usaha (Setelah Daftar Baru atau Login Google Pertama Kali)
class CompleteProfileScreen extends StatefulWidget {
  final AuthService authService;

  const CompleteProfileScreen({super.key, required this.authService});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _businessNameController;
  late final TextEditingController _customCategoryController;
  late final TextEditingController _locationController;
  late final TextEditingController _emergencyPhoneController;

  late String _selectedCategory;
  late String _selectedLpgType;
  late int _lpgCount;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.authService.userProfile;

    // Jangan langsung memakai nama akun Google kecuali user sudah mengisi atau memilih sendiri
    final initialFullName = (profile?.fullName ?? '').trim();
    _fullNameController = TextEditingController(text: initialFullName);
    _phoneController = TextEditingController(text: (profile?.phoneNumber ?? '').trim());

    final rawBusiness = (profile?.businessName ?? '').trim();
    final isPlaceholderBusiness = rawBusiness == 'Kios Kuliner' ||
        rawBusiness.startsWith('Kios Kuliner ') ||
        rawBusiness.startsWith('Warung Kuliner ');
    _businessNameController =
        TextEditingController(text: isPlaceholderBusiness ? '' : rawBusiness);

    final rawAddress = (profile?.locationAddress ?? '').trim();
    final isPlaceholderAddress =
        rawAddress == 'Pusat Kuliner UMKM' || rawAddress == 'Sentra Kuliner UMKM';
    _locationController = TextEditingController(text: isPlaceholderAddress ? '' : rawAddress);

    _emergencyPhoneController =
        TextEditingController(text: (profile?.emergencyPhone ?? '').trim());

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
    _fullNameController.dispose();
    _phoneController.dispose();
    _businessNameController.dispose();
    _customCategoryController.dispose();
    _locationController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  Future<void> _submitProfile() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);

    final resolvedCategory = _selectedCategory == 'Lainnya'
        ? _customCategoryController.text.trim()
        : _selectedCategory;

    final current = widget.authService.userProfile;
    final updated = (current ??
            UserProfile(
              uid: widget.authService.currentUser?.uid ?? 'user',
              fullName: _fullNameController.text.trim(),
              phoneNumber: _phoneController.text.trim(),
              email: widget.authService.email,
              updatedAt: DateTime.now(),
            ))
        .copyWith(
      fullName: _fullNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      email: (current?.email.isNotEmpty ?? false) ? current!.email : widget.authService.email,
      businessName: _businessNameController.text.trim(),
      businessCategory: resolvedCategory,
      locationAddress: _locationController.text.trim(),
      lpgType: _selectedLpgType,
      lpgCount: _lpgCount,
      emergencyPhone: _emergencyPhoneController.text.trim(),
      isProfileComplete: true,
      updatedAt: DateTime.now(),
    );

    try {
      await widget.authService.completeUserProfile(updated);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;
    final googleSuggestedName = (widget.authService.currentUser?.displayName ?? '').trim();
    final showGoogleSuggestion =
        googleSuggestedName.isNotEmpty && _fullNameController.text.trim() != googleSuggestedName;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          lang.t('Lengkapi Profil Usaha', 'Complete Business Profile'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: lang.t('Ganti Bahasa', 'Switch Language'),
            icon: const Icon(Icons.language_rounded, color: AppColors.primary),
            onPressed: () => setState(() => lang.toggle()),
          ),
          TextButton.icon(
            onPressed: _isSaving ? null : () => widget.authService.signOut(),
            icon: const Icon(Icons.logout_rounded, size: 17, color: AppColors.danger),
            label: Text(
              lang.t('Keluar', 'Sign Out'),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Banner Sambutan
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primarySubtle,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.primaryLight),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.badge_rounded, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lang.t(
                                    'Satu Langkah Sebelum Memulai!',
                                    'One Step Before Starting!',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  lang.t(
                                    'Atur nama pengelola dan data usaha Anda sendiri (tidak terikat nama akun Google) untuk laporan keselamatan dan kontak darurat.',
                                    'Set your own owner name and stall details (independent of your Google display name) for safety reports and emergency contacts.',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Kartu Formulir
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.surfaceSubtle),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel(lang.t('Nama Pemilik / Pengelola', 'Owner / Manager Name')),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _fullNameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: _inputDecoration(
                              hintText: lang.t('Misal: Budi Santoso', 'e.g. Budi Santoso'),
                              icon: Icons.person_outline_rounded,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? lang.t('Nama pemilik wajib diisi', 'Owner name is required')
                                : null,
                          ),
                          if (showGoogleSuggestion) ...[
                            const SizedBox(height: 6),
                            ActionChip(
                              avatar: const Icon(Icons.auto_fix_high_rounded,
                                  size: 14, color: AppColors.primary),
                              label: Text(
                                lang.t(
                                  'Pakai nama akun Google: $googleSuggestedName',
                                  'Use Google name: $googleSuggestedName',
                                ),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                              backgroundColor: AppColors.primarySubtle,
                              onPressed: () {
                                setState(() {
                                  _fullNameController.text = googleSuggestedName;
                                });
                              },
                            ),
                          ],
                          const SizedBox(height: 14),

                          _fieldLabel(lang.t('Nomor WhatsApp Aktif', 'Active WhatsApp Number')),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: _inputDecoration(
                              hintText: '0812-3456-7890',
                              icon: Icons.phone_outlined,
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return lang.t('Nomor WhatsApp wajib diisi', 'WhatsApp number is required');
                              }
                              if (v.trim().length < 9) {
                                return lang.t('Nomor HP minimal 9 digit', 'Phone number must be at least 9 digits');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),

                          _fieldLabel(lang.t('Nama Usaha / Warung', 'Business / Stall Name')),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _businessNameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: _inputDecoration(
                              hintText: lang.t('Contoh: Warung Rames Barokah', 'e.g. Barokah Eatery'),
                              icon: Icons.store_rounded,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? lang.t('Nama usaha wajib diisi', 'Business name is required')
                                : null,
                          ),
                          const SizedBox(height: 14),

                          _fieldLabel(lang.t('Kategori Usaha Kuliner', 'Business Category')),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCategory,
                            isExpanded: true,
                            decoration: _inputDecoration(icon: Icons.restaurant_menu_rounded),
                            items: BusinessProfileOptions.categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(
                                      BusinessProfileOptions.categoryLabel(c, lang),
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                )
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
                              decoration: _inputDecoration(
                                hintText: lang.t(
                                  'Ketik jenis usaha (mis. Toko Kue / Katering Harian)',
                                  'Enter business type (e.g. Bakery / Custom Kitchen)',
                                ),
                                icon: Icons.edit_note_rounded,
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

                          _fieldLabel(lang.t('Alamat / Lokasi Kios', 'Address / Stall Location')),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _locationController,
                            decoration: _inputDecoration(
                              hintText: lang.t(
                                'Contoh: Sentra Kuliner Blok B No. 04',
                                'e.g. Food Court Block B No. 04',
                              ),
                              icon: Icons.location_on_outlined,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? lang.t('Lokasi usaha wajib diisi', 'Stall location is required')
                                : null,
                          ),
                          const SizedBox(height: 14),

                          _fieldLabel(lang.t('Tipe Tabung Gas LPG', 'LPG Cylinder Type')),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedLpgType,
                            isExpanded: true,
                            decoration: _inputDecoration(icon: Icons.propane_tank_outlined),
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

                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(10),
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
                                        lang.t('Total unit tabung LPG aktif', 'Total active cylinder units'),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed:
                                          _lpgCount > 1 ? () => setState(() => _lpgCount--) : null,
                                      icon: const Icon(Icons.remove_rounded, size: 18),
                                      color: AppColors.primary,
                                    ),
                                    Text(
                                      '$_lpgCount',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: _lpgCount < 20
                                          ? () => setState(() => _lpgCount++)
                                          : null,
                                      icon: const Icon(Icons.add_rounded, size: 18),
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),

                          _fieldLabel(lang.t(
                            'Kontak Darurat Terdekat (Opsional)',
                            'Nearby Emergency Contact (Optional)',
                          )),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _emergencyPhoneController,
                            keyboardType: TextInputType.phone,
                            decoration: _inputDecoration(
                              hintText: lang.t('No. Keamanan Pasar / Pengurus', 'Market Security / Fire Dept No.'),
                              icon: Icons.emergency_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _isSaving ? null : _submitProfile,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline_rounded, size: 20),
                        label: Text(
                          lang.t('Simpan & Masuk ke Beranda', 'Save & Continue to Home'),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  InputDecoration _inputDecoration({String? hintText, required IconData icon}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
      prefixIcon: Icon(icon, size: 19),
      filled: true,
      fillColor: AppColors.surfaceSubtle,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }
}
