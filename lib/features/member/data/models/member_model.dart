class MemberModel {
  final int? id;
  final String name;
  final String nik;
  final String? phone;
  final String? birthPlace;
  final String? birthDate;
  final String? gender;
  final String? status;
  final String? occupation;
  final String? address;
  final String? province;
  final String? city;
  final String? district;
  final String? subDistrict;
  final String? postalCode;
  final String? domicileAddress;
  final String? domicileProvince;
  final String? domicileCity;
  final String? domicileDistrict;
  final String? domicileSubDistrict;
  final String? domicilePostalCode;
  final String? ktpUrl;
  final String? ktpUrlSecondary;

  MemberModel({
    this.id,
    required this.name,
    required this.nik,
    this.phone,
    this.birthPlace,
    this.birthDate,
    this.gender,
    this.status,
    this.occupation,
    this.address,
    this.province,
    this.city,
    this.district,
    this.subDistrict,
    this.postalCode,
    this.domicileAddress,
    this.domicileProvince,
    this.domicileCity,
    this.domicileDistrict,
    this.domicileSubDistrict,
    this.domicilePostalCode,
    this.ktpUrl,
    this.ktpUrlSecondary,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    return MemberModel(
      id: json['id'] as int?,
      name: json['name'] as String,
      nik: json['nik'] as String,
      phone: json['phone'] as String?,
      ktpUrl: json['ktp_url'] as String?,
      ktpUrlSecondary: json['ktp_url_secondary'] as String?,
      birthPlace: json['birth_place'] as String?,
      birthDate: json['birth_date'] as String?,
      gender: json['gender'] as String?,
      status: json['status'] as String?,
      occupation: json['occupation'] as String?,
      address: json['address'] as String?,
      province: json['provinsi'] as String?,
      city: json['kota_kabupaten'] as String?,
      district: json['kecamatan'] as String?,
      subDistrict: json['kelurahan'] as String?,
      postalCode: json['kode_pos'] as String?,
      domicileAddress: json['alamat_domisili'] as String?,
      domicileProvince: json['provinsi_domisili'] as String?,
      domicileCity: json['kota_kabupaten_domisili'] as String?,
      domicileDistrict: json['kecamatan_domisili'] as String?,
      domicileSubDistrict: json['kelurahan_domisili'] as String?,
      domicilePostalCode: json['kode_pos_domisili'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nik': nik,
      'phone': phone,
      'ktp_url': ktpUrl,
      'ktp_url_secondary': ktpUrlSecondary,
      'birth_place': birthPlace,
      'birth_date': birthDate,
      'gender': gender,
      'status': status,
      'occupation': occupation,
      'address': address,
      'provinsi': province,
      'kota_kabupaten': city,
      'kecamatan': district,
      'kelurahan': subDistrict,
      'kode_pos': postalCode,
      'alamat_domisili': domicileAddress,
      'provinsi_domisili': domicileProvince,
      'kota_kabupaten_domisili': domicileCity,
      'kecamatan_domisili': domicileDistrict,
      'kelurahan_domisili': domicileSubDistrict,
      'kode_pos_domisili': domicilePostalCode,
    };
  }
}
