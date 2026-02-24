class UserModel {
  final String id;     
  final String firstName;
  final String lastName;
  final String email;
  final String gender;
  final String mpin;
  final String? contactNo;
  final String? dob;
  final String? address;
  final bool isDeleted;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.gender,
    required this.mpin,
    this.isDeleted = false,
    this.contactNo,
    this.dob,
    this.address,
  });

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? contactNo,
    String? address,
    String? mpin,
  }) {
    return UserModel(
      id: id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email,
      gender: gender,
      mpin: mpin ?? this.mpin,
      contactNo: contactNo ?? this.contactNo,
      dob: dob,
      address: address ?? this.address,
      isDeleted: isDeleted,
    );
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "gender": gender,
        "mpin": mpin,
        "contactNo": contactNo,
        "dob": dob,
        "address": address,
        "isDeleted": isDeleted,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map["id"],
        firstName: map["firstName"],
        lastName: map["lastName"],
        email: map["email"],
        gender: map["gender"],
        mpin: map["mpin"],
        contactNo: map["contactNo"],
        dob: map["dob"],
        address: map["address"],
        isDeleted: map["isDeleted"] ?? false,
      );
}