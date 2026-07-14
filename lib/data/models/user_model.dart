class BankAccountModel {
  final String accountHolderName;
  final String accountNumber;
  final String ifscCode;
  final String bankName;
  final String? accountType;

  const BankAccountModel({
    required this.accountHolderName,
    required this.accountNumber,
    required this.ifscCode,
    required this.bankName,
    this.accountType,
  });

  factory BankAccountModel.empty() => const BankAccountModel(
        accountHolderName: '',
        accountNumber: '',
        ifscCode: '',
        bankName: '',
        accountType: null,
      );

  bool get isEmpty =>
      accountHolderName.isEmpty &&
      accountNumber.isEmpty &&
      ifscCode.isEmpty &&
      bankName.isEmpty;

  factory BankAccountModel.fromMap(Map<String, dynamic> map) {
    return BankAccountModel(
      accountHolderName:
          map['accountHolderName'] ?? map['account_holder_name'] ?? '',
      accountNumber: map['accountNumber'] ?? map['account_number'] ?? '',
      ifscCode: map['ifscCode'] ?? map['ifsc_code'] ?? '',
      bankName: map['bankName'] ?? map['bank_name'] ?? '',
      accountType: map['accountType'] ?? map['account_type'],
    );
  }

  Map<String, dynamic> toMap() => {
        'accountHolderName': accountHolderName,
        'accountNumber': accountNumber,
        'ifscCode': ifscCode,
        'bankName': bankName,
        'accountType': accountType,
      };

  Map<String, dynamic> toApiMap() => {
        'accountHolderName': accountHolderName,
        'account_holder_name': accountHolderName,
        'accountNumber': accountNumber,
        'account_number': accountNumber,
        'ifscCode': ifscCode,
        'ifsc_code': ifscCode,
        'bankName': bankName,
        'bank_name': bankName,
        'accountType': accountType,
        'account_type': accountType,
      };

  BankAccountModel copyWith({
    String? accountHolderName,
    String? accountNumber,
    String? ifscCode,
    String? bankName,
    String? accountType,
  }) {
    return BankAccountModel(
      accountHolderName: accountHolderName ?? this.accountHolderName,
      accountNumber: accountNumber ?? this.accountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      bankName: bankName ?? this.bankName,
      accountType: accountType ?? this.accountType,
    );
  }
}

class UserModel {
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String employeeType;
  final double currentCTC;
  final BankAccountModel bankAccount;
  final String panCard;
  final String aadhaarCard;
  final String cvUrl;
  final String cvVerificationStatus;
  final bool profileCompleted;
  final String documentVerificationStatus;
  final String status;
  final String profileImage;
  final List<String> documents;
  final String adminId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? lastLogin;
  final bool isFirstLogin;
  final String? fcmToken;
  final int sickAllowance;
  final int casualAllowance;
  final int earnedAllowance;
  final String department;
  final String designation;
  final String shiftStart;
  final String shiftEnd;
  final String? employeeId;

  const UserModel({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.employeeType,
    required this.currentCTC,
    required this.bankAccount,
    required this.panCard,
    this.aadhaarCard = '',
    this.cvUrl = '',
    this.cvVerificationStatus = 'unverified',
    this.profileCompleted = false,
    this.documentVerificationStatus = 'unverified',
    required this.status,
    this.profileImage = '',
    this.documents = const [],
    this.adminId = '',
    this.createdAt,
    this.updatedAt,
    this.lastLogin,
    this.isFirstLogin = true,
    this.fcmToken,
    this.sickAllowance = 10,
    this.casualAllowance = 12,
    this.earnedAllowance = 15,
    this.department = '',
    this.designation = '',
    this.shiftStart = '09:00',
    this.shiftEnd = '18:00',
    this.employeeId,
  });

  factory UserModel.empty() => UserModel(
        userId: '',
        fullName: '',
        email: '',
        phone: '',
        role: 'employee',
        employeeType: 'employee',
        currentCTC: 0,
        bankAccount: BankAccountModel.empty(),
        panCard: '',
        status: 'pending',
        sickAllowance: 10,
        casualAllowance: 12,
        earnedAllowance: 15,
        department: '',
        designation: '',
        shiftStart: '09:00',
        shiftEnd: '18:00',
      );

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String) return DateTime.tryParse(value);
    if (value is DateTime) return value;
    return null;
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      userId: id,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'employee',
      employeeType: map['employeeType'] ?? 'employee',
      currentCTC: (map['currentCTC'] ?? 0).toDouble(),
      bankAccount: map['bankAccount'] != null
          ? BankAccountModel.fromMap(
              Map<String, dynamic>.from(map['bankAccount']),
            )
          : BankAccountModel.empty(),
      panCard: map['panCard'] ?? '',
      aadhaarCard: map['aadhaarCard'] ?? '',
      cvUrl: map['cvUrl'] ?? '',
      cvVerificationStatus: map['cvVerificationStatus'] ??
          map['cv_verification_status'] ??
          'unverified',
      profileCompleted: map['profileCompleted'] ?? false,
      documentVerificationStatus:
          map['documentVerificationStatus'] ?? 'unverified',
      status: map['status'] ?? 'pending',
      profileImage: map['profileImage'] ?? '',
      documents: List<String>.from(map['documents'] ?? []),
      adminId: (map['adminId'] ?? map['createdBy'] ?? '').toString(),
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
      lastLogin: _parseDate(map['lastLogin']),
      isFirstLogin: map['isFirstLogin'] ?? true,
      fcmToken: map['fcmToken'],
      sickAllowance: map['sickAllowance'] ?? 10,
      casualAllowance: map['casualAllowance'] ?? 12,
      earnedAllowance: map['earnedAllowance'] ?? 15,
      department: map['department'] ?? '',
      designation: map['designation'] ?? '',
      shiftStart: map['shiftStart'] ?? '09:00',
      shiftEnd: map['shiftEnd'] ?? '18:00',
    );
  }

  factory UserModel.fromApiMap(Map<String, dynamic> map) {
    return UserModel(
      userId: (map['id'] ?? map['userId'] ?? map['_id'] ?? '').toString(),
      fullName: map['fullName'] ?? map['full_name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'employee',
      employeeType: map['employeeType'] ?? map['employee_type'] ?? 'employee',
      currentCTC: (map['currentCTC'] ?? map['current_ctc'] ?? 0).toDouble(),
      bankAccount: map['bankAccount'] != null
          ? BankAccountModel.fromMap(
              Map<String, dynamic>.from(map['bankAccount']),
            )
          : (map['bank_account'] != null
              ? BankAccountModel.fromMap(
                  Map<String, dynamic>.from(map['bank_account']),
                )
              : BankAccountModel.empty()),
      panCard: map['panCard'] ?? map['pan_card'] ?? '',
      aadhaarCard: map['aadhaarCard'] ?? map['aadhaar_card'] ?? '',
      cvUrl: map['cvUrl'] ?? map['cv_url'] ?? '',
      cvVerificationStatus: map['cvVerificationStatus'] ??
          map['cv_verification_status'] ??
          'unverified',
      profileCompleted:
          map['profileCompleted'] ?? map['profile_completed'] ?? false,
      documentVerificationStatus: map['documentVerificationStatus'] ??
          map['doc_verification_status'] ??
          'unverified',
      status: map['status'] ?? 'pending',
      profileImage: map['profileImage'] ?? map['profile_image'] ?? '',
      documents: List<String>.from(map['documents'] ?? []),
      adminId: (map['adminId'] ?? map['companyId'] ?? map['company_id'] ?? '')
          .toString(),
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
      updatedAt: _parseDate(map['updatedAt'] ?? map['updated_at']),
      lastLogin: _parseDate(map['lastLogin'] ?? map['last_login']),
      isFirstLogin: map['isFirstLogin'] ?? map['is_first_login'] ?? true,
      fcmToken: map['fcmToken'],
      sickAllowance: map['sickAllowance'] ?? map['sick_allowance'] ?? 10,
      casualAllowance: map['casualAllowance'] ?? map['casual_allowance'] ?? 12,
      earnedAllowance: map['earnedAllowance'] ?? map['earned_allowance'] ?? 15,
      department: map['department'] ?? '',
      designation: map['designation'] ?? '',
      shiftStart: map['shiftStart'] ?? map['shift_start'] ?? '09:00',
      shiftEnd: map['shiftEnd'] ?? map['shift_end'] ?? '18:00',
      employeeId: map['employeeId'] ?? map['employee_id'],
    );
  }

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': role,
        'employeeType': employeeType,
        'currentCTC': currentCTC,
        'bankAccount': bankAccount.toMap(),
        'panCard': panCard,
        'aadhaarCard': aadhaarCard,
        'cvUrl': cvUrl,
        'cvVerificationStatus': cvVerificationStatus,
        'profileCompleted': profileCompleted,
        'documentVerificationStatus': documentVerificationStatus,
        'status': status,
        'profileImage': profileImage,
        'documents': documents,
        'adminId': adminId,
        'createdAt':
            createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
        'lastLogin': lastLogin?.toIso8601String(),
        'isFirstLogin': isFirstLogin,
        'fcmToken': fcmToken,
        'sickAllowance': sickAllowance,
        'casualAllowance': casualAllowance,
        'earnedAllowance': earnedAllowance,
        'department': department,
        'designation': designation,
        'shiftStart': shiftStart,
        'shiftEnd': shiftEnd,
      };

  Map<String, dynamic> toApiMap() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'role': role,
        'employeeType': employeeType,
        'currentCTC': currentCTC,
        'bankAccount': bankAccount.toMap(),
        'panCard': panCard,
        'aadhaarCard': aadhaarCard,
        'cvUrl': cvUrl,
        'cvVerificationStatus': cvVerificationStatus,
        'profileCompleted': profileCompleted,
        'status': status,
        'profileImage': profileImage,
        'adminId': adminId,
        'isFirstLogin': isFirstLogin,
        'sickAllowance': sickAllowance,
        'casualAllowance': casualAllowance,
        'earnedAllowance': earnedAllowance,
        'department': department,
        'designation': designation,
        'shiftStart': shiftStart,
        'shiftEnd': shiftEnd,
      };

  UserModel copyWith({
    String? userId,
    String? fullName,
    String? email,
    String? phone,
    String? role,
    String? employeeType,
    double? currentCTC,
    BankAccountModel? bankAccount,
    String? panCard,
    String? aadhaarCard,
    String? cvUrl,
    String? cvVerificationStatus,
    bool? profileCompleted,
    String? documentVerificationStatus,
    String? status,
    String? profileImage,
    List<String>? documents,
    String? adminId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
    bool? isFirstLogin,
    String? fcmToken,
    int? sickAllowance,
    int? casualAllowance,
    int? earnedAllowance,
    String? department,
    String? designation,
    String? shiftStart,
    String? shiftEnd,
    String? employeeId,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      employeeType: employeeType ?? this.employeeType,
      currentCTC: currentCTC ?? this.currentCTC,
      bankAccount: bankAccount ?? this.bankAccount,
      panCard: panCard ?? this.panCard,
      aadhaarCard: aadhaarCard ?? this.aadhaarCard,
      cvUrl: cvUrl ?? this.cvUrl,
      cvVerificationStatus: cvVerificationStatus ?? this.cvVerificationStatus,
      profileCompleted: profileCompleted ?? this.profileCompleted,
      documentVerificationStatus:
          documentVerificationStatus ?? this.documentVerificationStatus,
      status: status ?? this.status,
      profileImage: profileImage ?? this.profileImage,
      documents: documents ?? this.documents,
      adminId: adminId ?? this.adminId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isFirstLogin: isFirstLogin ?? this.isFirstLogin,
      fcmToken: fcmToken ?? this.fcmToken,
      sickAllowance: sickAllowance ?? this.sickAllowance,
      casualAllowance: casualAllowance ?? this.casualAllowance,
      earnedAllowance: earnedAllowance ?? this.earnedAllowance,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      shiftStart: shiftStart ?? this.shiftStart,
      shiftEnd: shiftEnd ?? this.shiftEnd,
      employeeId: employeeId ?? this.employeeId,
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isEmployee => role == 'employee';
  bool get isContractor => role == 'contractor';
  bool get isActive => status == 'active';
  bool get isPending => status == 'pending';
  bool get isProbation => status == 'probation';
  bool get isInactive =>
      status == 'inactive' || status == 'deactivated' || status == 'deactive';
  bool get hasCompletedProfile => profileCompleted;
  bool get hasBankDetails => !bankAccount.isEmpty;
  bool get hasCv => cvUrl.isNotEmpty;
  String? get profileImageUrl => profileImage.isNotEmpty ? profileImage : null;
}
