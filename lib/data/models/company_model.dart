class CompanyModel {
  final String companyId;
  final String companyName;
  final String companyLogo;
  final String industryType;
  final String gstNumber;
  final String cinNumber;
  final String panNumber;
  final String companyAddress;
  final String officialEmail;
  final String contactNumber;

  final String gstCertificate;
  final String panCard;
  final String cinCertificate;
  final String? msmeCertificate;
  final String addressProof;
  final String directorIdProof;

  final DateTime? createdAt;

  const CompanyModel({
    required this.companyId,
    required this.companyName,
    required this.companyLogo,
    required this.industryType,
    required this.gstNumber,
    required this.cinNumber,
    required this.panNumber,
    required this.companyAddress,
    required this.officialEmail,
    required this.contactNumber,
    required this.gstCertificate,
    required this.panCard,
    required this.cinCertificate,
    this.msmeCertificate,
    required this.addressProof,
    required this.directorIdProof,
    this.createdAt,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is DateTime) return value;
    return null;
  }

  factory CompanyModel.fromMap(Map<String, dynamic> map, String id) {
    return CompanyModel(
      companyId: id,
      companyName: map['companyName'] ?? '',
      companyLogo: map['companyLogo'] ?? '',
      industryType: map['industryType'] ?? '',
      gstNumber: map['gstNumber'] ?? '',
      cinNumber: map['cinNumber'] ?? '',
      panNumber: map['panNumber'] ?? '',
      companyAddress: map['companyAddress'] ?? '',
      officialEmail: map['officialEmail'] ?? '',
      contactNumber: map['contactNumber'] ?? '',
      gstCertificate: map['gstCertificate'] ?? '',
      panCard: map['panCard'] ?? '',
      cinCertificate: map['cinCertificate'] ?? '',
      msmeCertificate: map['msmeCertificate'],
      addressProof: map['addressProof'] ?? '',
      directorIdProof: map['directorIdProof'] ?? '',
      createdAt: _parseDate(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'companyName': companyName,
        'companyLogo': companyLogo,
        'industryType': industryType,
        'gstNumber': gstNumber,
        'cinNumber': cinNumber,
        'panNumber': panNumber,
        'companyAddress': companyAddress,
        'officialEmail': officialEmail,
        'contactNumber': contactNumber,
        'gstCertificate': gstCertificate,
        'panCard': panCard,
        'cinCertificate': cinCertificate,
        'msmeCertificate': msmeCertificate,
        'addressProof': addressProof,
        'directorIdProof': directorIdProof,
        'createdAt':
            createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      };
}
