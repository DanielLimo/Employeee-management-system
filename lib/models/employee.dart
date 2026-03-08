class Employee {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String department;
  final String position;
  final double salary;
  final DateTime hireDate;
  final String phoneNumber ;
  final String? address;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Employee({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.department,
    required this.position,
    required this.salary,
    required this.hireDate,
    required this.phoneNumber,
    this.address,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });


  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      department: json['department'] ?? '',
      position: json['position'] ?? '',
      salary: (json['salary'] as num?)?.toDouble() ?? 0.0,
      hireDate: json['hireDate'] != null
          ? DateTime.parse(json['hireDate'])
          : DateTime.now(),
      phoneNumber: json['phoneNumber'] ?? '',
      address: json['address'],
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'department': department,
      'position': position,
      'salary': salary,
      'hireDate': hireDate.toIso8601String().split('T')[0], // YYYY-MM-DD format
      'phoneNumber': phoneNumber,
      'address': address,
      'isActive': isActive,
    };
  }


  Employee copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? email,
    String? department,
    String? position,
    double? salary,
    DateTime? hireDate,
    String? phoneNumber,
    String? address,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Employee(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      department: department ?? this.department,
      position: position ?? this.position,
      salary: salary ?? this.salary,
      hireDate: hireDate ?? this.hireDate,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get fullName => '$firstName $lastName';
}