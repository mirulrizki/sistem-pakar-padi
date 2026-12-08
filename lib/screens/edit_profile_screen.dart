import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;

  const EditProfileScreen({super.key, this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _provinceController;
  late TextEditingController _cityController;
  late TextEditingController _districtController;
  late TextEditingController _villageController;
  late TextEditingController _landAddressController;
  late TextEditingController _landSizeController;

  late String _selectedLandUnit;
  final List<String> _landUnits = ['m²', 'tumbak/bata', 'are', 'hektar'];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with Firestore values or Indonesian agriculture defaults
    _nameController = TextEditingController(
      text: widget.profile?['name'] ?? '',
    );
    _provinceController = TextEditingController(
      text: widget.profile?['province'] ?? 'Jawa Barat',
    );
    _cityController = TextEditingController(
      text: widget.profile?['city'] ?? 'Tasikmalaya',
    );
    _districtController = TextEditingController(
      text: widget.profile?['district'] ?? 'Padakembang',
    );
    _villageController = TextEditingController(
      text: widget.profile?['village'] ?? 'Rancapaku',
    );
    _landAddressController = TextEditingController(
      text: widget.profile?['landAddress'] ?? '',
    );
    _landSizeController = TextEditingController(
      text: widget.profile?['landSize'] ?? '',
    );

    final String unit = widget.profile?['landUnit'] ?? 'hektar';
    _selectedLandUnit = _landUnits.contains(unit) ? unit : 'hektar';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _provinceController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _villageController.dispose();
    _landAddressController.dispose();
    _landSizeController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final name = _nameController.text.trim();
    final province = _provinceController.text.trim();
    final city = _cityController.text.trim();
    final district = _districtController.text.trim();
    final village = _villageController.text.trim();
    final landAddress = _landAddressController.text.trim();
    final landSize = _landSizeController.text.trim();
    final landUnit = _selectedLandUnit;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lengkap tidak boleh kosong.')),
      );
      return;
    }

    if (province.isEmpty ||
        city.isEmpty ||
        district.isEmpty ||
        village.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Provinsi, Kota/Kabupaten, Kecamatan, dan Desa tidak boleh kosong.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService().updateCurrentUserProfile(
        name: name,
        province: province,
        city: city,
        district: district,
        village: village,
        landAddress: landAddress,
        landSize: landSize,
        landUnit: landUnit,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profil berhasil diperbarui.'),
            backgroundColor: Color(0xFF0D631B),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan profil: $e'),
            backgroundColor: const Color(0xFFBA1A1A),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1A1C1C)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Edit Profil',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF0D631B),
                letterSpacing: -0.5,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Perbarui data diri dan lokasi lahan Anda.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                color: Color(0xFF40493D),
              ),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFE2E2E2)),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF0D631B)),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF1A1C1C,
                            ).withValues(alpha: 0.06),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInputField(
                            'Nama Lengkap',
                            Icons.person,
                            'Masukkan nama lengkap',
                            _nameController,
                          ),
                          const SizedBox(height: 20),
                          _buildInputField(
                            'Provinsi',
                            Icons.map,
                            'Jawa Barat',
                            _provinceController,
                          ),
                          const SizedBox(height: 20),
                          _buildInputField(
                            'Kabupaten / Kota',
                            Icons.location_city,
                            'Tasikmalaya',
                            _cityController,
                          ),
                          const SizedBox(height: 20),
                          _buildInputField(
                            'Kecamatan',
                            Icons.explore,
                            'Padakembang',
                            _districtController,
                          ),
                          const SizedBox(height: 20),
                          _buildInputField(
                            'Desa',
                            Icons.home_work,
                            'Rancapaku',
                            _villageController,
                          ),
                          const SizedBox(height: 20),
                          _buildInputField(
                            'Detail Lokasi Lahan',
                            Icons.location_on,
                            'Contoh: Blok Sawah Caringin',
                            _landAddressController,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                flex: 3,
                                child: _buildInputField(
                                  'Luas Lahan',
                                  Icons.square_foot,
                                  '0.0',
                                  _landSizeController,
                                  isNumber: true,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: _buildDropdownUnitField(),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Future UI Map integration hint
                          Row(
                            children: const [
                              Icon(
                                Icons.info_outline,
                                size: 16,
                                color: Color(0xFF0D631B),
                              ),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Integrasi peta dapat dikembangkan pada versi berikutnya.',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    color: Color(0xFF3C6842),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          // Save Button
                          InkWell(
                            onTap: _isLoading ? null : _handleSave,
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              width: double.infinity,
                              height: 54,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF0D631B),
                                    Color(0xFF2E7D32),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF0D631B,
                                    ).withValues(alpha: 0.2),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text(
                                  'Simpan Perubahan',
                                  style: TextStyle(
                                    fontFamily: 'Plus Jakarta Sans',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInputField(
    String label,
    IconData icon,
    String placeholder,
    TextEditingController controller, {
    bool isNumber = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 6.0),
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Color(0xFF40493D),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF3F3F3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 1),
          ),
          child: TextField(
            controller: controller,
            keyboardType: isNumber ? TextInputType.number : TextInputType.text,
            style: const TextStyle(color: Color(0xFF1A1C1C)),
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: TextStyle(
                color: const Color(0xFF1A1C1C).withValues(alpha: 0.4),
              ),
              prefixIcon: Icon(icon, color: const Color(0xFF3C6842)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownUnitField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4.0, bottom: 6.0),
          child: Text(
            'Satuan',
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Color(0xFF40493D),
            ),
          ),
        ),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F3F3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E2E2), width: 1),
          ),
          child: Center(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _selectedLandUnit,
                icon: const Icon(
                  Icons.arrow_drop_down,
                  color: Color(0xFF3C6842),
                ),
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: Color(0xFF1A1C1C),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(12),
                items: _landUnits.map((String unit) {
                  return DropdownMenuItem<String>(
                    value: unit,
                    child: Text(unit),
                  );
                }).toList(),
                onChanged: (String? val) {
                  if (val != null) {
                    setState(() {
                      _selectedLandUnit = val;
                    });
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
