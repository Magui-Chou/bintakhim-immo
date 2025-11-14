class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String address;
  final String idType;
  final String idNumber;
  final String idExpirationDate;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.address,
    required this.idType,
    required this.idNumber,
    required this.idExpirationDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'email': email,
      'address': address,
      'idType': idType,
      'idNumber': idNumber,
      'idExpirationDate': idExpirationDate,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      fullName: map['fullName'],
      email: map['email'],
      address: map['address'],
      idType: map['idType'],
      idNumber: map['idNumber'],
      idExpirationDate: map['idExpirationDate'],
    );
  }
}
