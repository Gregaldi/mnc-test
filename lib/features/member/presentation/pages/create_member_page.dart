import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/member_model.dart';
import '../../data/repositories/member_repository.dart';
import '../bloc/member_bloc.dart';

class CreateMemberPage extends StatelessWidget {
  final MemberModel? initialData;

  const CreateMemberPage({super.key, this.initialData});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MemberBloc(
        context.read<MemberRepository>(),
      ),
      child: CreateMemberView(initialData: initialData),
    );
  }
}

class CreateMemberView extends StatefulWidget {
  final MemberModel? initialData;

  const CreateMemberView({super.key, this.initialData});

  @override
  State<CreateMemberView> createState() => _CreateMemberViewState();
}

class _CreateMemberViewState extends State<CreateMemberView> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _phoneController = TextEditingController();
  final _nikController = TextEditingController();

  // Info Lainnya
  final _nameController = TextEditingController();
  final _birthPlaceController = TextEditingController();
  final _birthDateController = TextEditingController();
  String? _selectedGender;
  String? _selectedStatus;
  String? _selectedOccupation;

  // Address
  final _addressController = TextEditingController();
  String? _selectedProvince;
  String? _selectedCity;
  String? _selectedDistrict;
  String? _selectedSubDistrict;
  final _postalCodeController = TextEditingController();

  // Domicile
  bool _isDomicileSame = false;
  final _domAddressController = TextEditingController();
  String? _selectedDomProvince;
  String? _selectedDomCity;
  String? _selectedDomDistrict;
  String? _selectedDomSubDistrict;
  final _domPostalCodeController = TextEditingController();

  XFile? _ktpFile;
  XFile? _ktpFileSecondary;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _initFormData(widget.initialData!);
    }
  }

  void _initFormData(MemberModel data) {
    _phoneController.text = data.phone ?? '';
    _nikController.text = data.nik;
    _nameController.text = data.name;
    _birthPlaceController.text = data.birthPlace ?? '';
    _birthDateController.text = data.birthDate ?? '';

    // Dropdowns: Set to null if empty string or not match items (basic empty check)
    _selectedGender = (data.gender?.isNotEmpty == true) ? data.gender : null;
    _selectedStatus = (data.status?.isNotEmpty == true) ? data.status : null;
    _selectedOccupation =
        (data.occupation?.isNotEmpty == true) ? data.occupation : null;

    _addressController.text = data.address ?? '';

    // Address Dropdowns (using dummy data matching items in UI)
    _selectedProvince =
        (data.province?.isNotEmpty == true) ? data.province : null;
    _selectedCity = (data.city?.isNotEmpty == true) ? data.city : null;
    _selectedDistrict =
        (data.district?.isNotEmpty == true) ? data.district : null;
    _selectedSubDistrict =
        (data.subDistrict?.isNotEmpty == true) ? data.subDistrict : null;

    _postalCodeController.text = data.postalCode ?? '';

    // Domicile logic
    if (data.domicileAddress != null && data.domicileAddress == data.address) {
      _isDomicileSame = true;
    }

    _domAddressController.text = data.domicileAddress ?? '';
    _selectedDomProvince = (data.domicileProvince?.isNotEmpty == true)
        ? data.domicileProvince
        : null;
    _selectedDomCity =
        (data.domicileCity?.isNotEmpty == true) ? data.domicileCity : null;
    _selectedDomDistrict = (data.domicileDistrict?.isNotEmpty == true)
        ? data.domicileDistrict
        : null;
    _selectedDomSubDistrict = (data.domicileSubDistrict?.isNotEmpty == true)
        ? data.domicileSubDistrict
        : null;
    _domPostalCodeController.text = data.domicilePostalCode ?? '';

    if (data.ktpUrl != null) {
      // Assuming ktpUrl is local path for drafts
      _ktpFile = XFile(data.ktpUrl!);
    }
    if (data.ktpUrlSecondary != null) {
      _ktpFileSecondary = XFile(data.ktpUrlSecondary!);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _nikController.dispose();
    _nameController.dispose();
    _birthPlaceController.dispose();
    _birthDateController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _domAddressController.dispose();
    _domPostalCodeController.dispose();
    super.dispose();
  }

  Future<void> _pickImage({bool isSecondary = false}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (image != null) {
        setState(() {
          if (isSecondary) {
            _ktpFileSecondary = image;
          } else {
            _ktpFile = image;
          }
        });
      }
    } catch (e) {
      // Handle simulator or permission error
      log('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Could not open camera. Please try again or check permissions.\nError: $e'),
            action: SnackBarAction(
              label: 'Use Gallery',
              onPressed: () async {
                final XFile? image =
                    await _picker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  setState(() {
                    if (isSecondary) {
                      _ktpFileSecondary = image;
                    } else {
                      _ktpFile = image;
                    }
                  });
                }
              },
            ),
          ),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _birthDateController.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  void _submit({bool isDraft = false}) {
    if (_formKey.currentState!.validate()) {
      if (_ktpFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please upload KTP photo')),
        );
        return;
      }

      final data = {
        'phone': _phoneController.text,
        'nik': _nikController.text,
        'name': _nameController.text,
        'birth_place': _birthPlaceController.text,
        'birth_date': _birthDateController.text,
        'gender': _selectedGender ?? '',
        'status': _selectedStatus ?? '',
        'occupation': _selectedOccupation ?? '',
        'address': _addressController.text,
        'provinsi':
            _selectedProvince ?? '', // In real app, this should be ID or Name
        'kota_kabupaten': _selectedCity ?? '',
        'kecamatan': _selectedDistrict ?? '',
        'kelurahan': _selectedSubDistrict ?? '',
        'kode_pos': _postalCodeController.text,
        'alamat_domisili': _isDomicileSame
            ? _addressController.text
            : _domAddressController.text,
        'provinsi_domisili': _isDomicileSame
            ? (_selectedProvince ?? '')
            : (_selectedDomProvince ?? ''),
        'kota_kabupaten_domisili':
            _isDomicileSame ? (_selectedCity ?? '') : (_selectedDomCity ?? ''),
        'kecamatan_domisili': _isDomicileSame
            ? (_selectedDistrict ?? '')
            : (_selectedDomDistrict ?? ''),
        'kelurahan_domisili': _isDomicileSame
            ? (_selectedSubDistrict ?? '')
            : (_selectedDomSubDistrict ?? ''),
        'kode_pos_domisili': _isDomicileSame
            ? _postalCodeController.text
            : _domPostalCodeController.text,
      };

      if (isDraft) {
        context.read<MemberBloc>().add(SaveMemberDraft(
            data: data, ktpFile: _ktpFile, secondaryFile: _ktpFileSecondary));
      } else {
        context.read<MemberBloc>().add(CreateMember(
            data: data, ktpFile: _ktpFile, secondaryFile: _ktpFileSecondary));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Data', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocListener<MemberBloc, MemberState>(
        listener: (context, state) {
          if (state is MemberOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            Navigator.pop(context, true);
          } else if (state is MemberError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionTitle('Data Utama'),
                _buildInfoBox(),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _phoneController,
                  label: 'Nomor Handphone',
                  hint: 'Masukkan nomor handphone',
                  isRequired: true,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: _nikController,
                  label: 'NIK',
                  hint: '16 digit no KTP',
                  isRequired: true,
                  keyboardType: TextInputType.number,
                  maxLength: 16,
                ),
                const SizedBox(height: 16),
                _buildKtpUploadSection(),

                const SizedBox(height: 24),
                _buildSectionTitle('Informasi Lainnya'),
                _buildTextField(
                    controller: _nameController,
                    label: 'Nama Lengkap',
                    hint: 'Masukkan nama sesuai KTP'),
                const SizedBox(height: 16),
                _buildTextField(
                    controller: _birthPlaceController,
                    label: 'Tempat Lahir',
                    hint: 'Masukkan tempat lahir sesuai KTP'),
                const SizedBox(height: 16),
                _buildDatePicker(),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Jenis Kelamin',
                  value: _selectedGender,
                  items: ['Laki-laki', 'Perempuan'],
                  onChanged: (v) => setState(() => _selectedGender = v),
                  hint: 'Pilih jenis kelamin',
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Status',
                  value: _selectedStatus,
                  items: ['Belum Menikah', 'Menikah', 'Cerai'],
                  onChanged: (v) => setState(() => _selectedStatus = v),
                  hint: 'Pilih status sesuai KTP',
                ),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Pekerjaan',
                  value: _selectedOccupation,
                  items: ['Karyawan', 'Wiraswasta', 'Pelajar', 'Lainnya'],
                  onChanged: (v) => setState(() => _selectedOccupation = v),
                  hint: 'Pilih pekerjaan sesuai KTP',
                ),

                const SizedBox(height: 24),
                _buildSectionTitle('Informasi Alamat KTP'),
                _buildTextField(
                    controller: _addressController,
                    label: 'Alamat Lengkap',
                    hint: 'Masukkan alamat sesuai KTP',
                    maxLines: 3),
                const SizedBox(height: 16),
                // Mocking Address Dropdowns with TextFields/Dropdowns for now as we don't have data
                _buildDropdown(
                    label: 'Provinsi',
                    value: _selectedProvince,
                    items: [
                      'DKI Jakarta',
                      'Jawa Barat',
                      'Jawa Tengah'
                    ], // Dummy data
                    onChanged: (v) => setState(() => _selectedProvince = v),
                    hint: 'Pilih Provinsi'),
                const SizedBox(height: 16),
                _buildDropdown(
                    label: 'Kota/Kabupaten',
                    value: _selectedCity,
                    items: [
                      'Jakarta Selatan',
                      'Jakarta Pusat',
                      'Bandung',
                      'Cimahi',
                      'Semarang'
                    ], // Dummy data
                    onChanged: (v) => setState(() => _selectedCity = v),
                    hint: 'Pilih Kota/Kabupaten'),
                const SizedBox(height: 16),
                _buildDropdown(
                    label: 'Kecamatan',
                    value: _selectedDistrict,
                    items: ['Tebet', 'Menteng', 'Cicendo'], // Dummy data
                    onChanged: (v) => setState(() => _selectedDistrict = v),
                    hint: 'Pilih Kecamatan'),
                const SizedBox(height: 16),
                _buildDropdown(
                    label: 'Kelurahan',
                    value: _selectedSubDistrict,
                    items: ['Tebet Barat', 'Menteng', 'Arjuna'], // Dummy data
                    onChanged: (v) => setState(() => _selectedSubDistrict = v),
                    hint: 'Pilih Kelurahan'),
                const SizedBox(height: 16),
                _buildTextField(
                    controller: _postalCodeController,
                    label: 'Kode Pos',
                    hint: 'Masukkan Kode Pos',
                    keyboardType: TextInputType.number),

                const SizedBox(height: 24),
                _buildSectionTitle('Alamat Domisili'),
                CheckboxListTile(
                  value: _isDomicileSame,
                  onChanged: (v) {
                    setState(() {
                      _isDomicileSame = v ?? false;
                    });
                  },
                  title:
                      const Text('Alamat domisili sama dengan alamat pada KTP'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                if (!_isDomicileSame) ...[
                  const SizedBox(height: 16),
                  _buildTextField(
                      controller: _domAddressController,
                      label: 'Alamat Lengkap',
                      hint: 'Masukkan alamat domisili',
                      maxLines: 3),
                  const SizedBox(height: 16),
                  _buildDropdown(
                      label: 'Provinsi',
                      value: _selectedDomProvince,
                      items: ['DKI Jakarta', 'Jawa Barat', 'Jawa Tengah'],
                      onChanged: (v) =>
                          setState(() => _selectedDomProvince = v),
                      hint: 'Pilih Provinsi'),
                  const SizedBox(height: 16),
                  _buildDropdown(
                      label: 'Kota/Kabupaten',
                      value: _selectedDomCity,
                      items: ['Jakarta Selatan', 'Jakarta Pusat', 'Bandung'],
                      onChanged: (v) => setState(() => _selectedDomCity = v),
                      hint: 'Pilih Kota/Kabupaten'),
                  const SizedBox(height: 16),
                  _buildDropdown(
                      label: 'Kecamatan',
                      value: _selectedDomDistrict,
                      items: ['Tebet', 'Menteng', 'Cicendo'],
                      onChanged: (v) =>
                          setState(() => _selectedDomDistrict = v),
                      hint: 'Pilih Kecamatan'),
                  const SizedBox(height: 16),
                  _buildDropdown(
                      label: 'Kelurahan',
                      value: _selectedDomSubDistrict,
                      items: ['Tebet Barat', 'Menteng', 'Arjuna'],
                      onChanged: (v) =>
                          setState(() => _selectedDomSubDistrict = v),
                      hint: 'Pilih Kelurahan'),
                  const SizedBox(height: 16),
                  _buildTextField(
                      controller: _domPostalCodeController,
                      label: 'Kode Pos',
                      hint: 'Masukkan Kode Pos',
                      keyboardType: TextInputType.number),
                ],

                const SizedBox(height: 32),
                BlocBuilder<MemberBloc, MemberState>(
                  builder: (context, state) {
                    if (state is MemberLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () => _submit(isDraft: false),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00529C),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Upload',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () => _submit(
                                isDraft:
                                    true), // For now, both do same action as offline repo handles it
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF00529C)),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('Simpan sebagai Draft',
                                style: TextStyle(
                                    color: Color(0xFF00529C),
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF00529C)),
    );
  }

  Widget _buildInfoBox() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Icon(Icons.info, color: Color(0xFF00529C), size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Nomor Handphone, NIK, Foto KTP, dan Foto Diri wajib diisi sebelum disimpan / di-upload',
              style: TextStyle(fontSize: 12, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
    int? maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
                color: Colors.black87, fontWeight: FontWeight.w500),
            children: [
              if (isRequired)
                const TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            counterText: "",
          ),
          validator: isRequired
              ? (v) => v?.isEmpty == true ? '$label wajib diisi' : null
              : null,
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: Colors.black87, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tanggal Lahir',
            style:
                TextStyle(color: Colors.black87, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _birthDateController,
          readOnly: true,
          onTap: () => _selectDate(context),
          decoration: InputDecoration(
            hintText: 'DD/MM/YY',
            hintStyle: const TextStyle(color: Colors.grey),
            suffixIcon: const Icon(Icons.calendar_today),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildKtpUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            text: 'Foto KTP',
            style:
                TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
            children: [
              TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Ambil 2 foto KTP untuk hasil yang lebih baik. Pastikan KTP terlihat jelas dan tidak blur.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _pickImage(isSecondary: false),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade50,
                  ),
                  child: _ktpFile != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(File(_ktpFile!.path),
                              fit: BoxFit.cover))
                      : const Center(
                          child:
                              Icon(Icons.camera_alt, color: Color(0xFF00529C))),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: () => _pickImage(isSecondary: true),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade50,
                  ),
                  child: _ktpFileSecondary != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(File(_ktpFileSecondary!.path),
                              fit: BoxFit.cover))
                      : const Center(
                          child:
                              Icon(Icons.camera_alt, color: Color(0xFF00529C))),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
