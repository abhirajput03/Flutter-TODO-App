class UserModel {
  final String firstName;
  final String lastName;
  final String email;
  final String gender;
  final String mpin;

  // Recommended additional fields
  final String? contactNo;
  final String? dob;       // Date of Birth
  final String? address;   // Full address as a single string

  UserModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.gender,
    required this.mpin,
    this.contactNo,
    this.dob,
    this.address,
  });

  Map<String, dynamic> toMap() => {
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "gender": gender,
        "mpin": mpin,
        "contactNo": contactNo,
        "dob": dob,
        "address": address,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        firstName: map["firstName"],
        lastName: map["lastName"],
        email: map["email"],
        gender: map["gender"],
        mpin: map["mpin"],
        contactNo: map["contactNo"],
        dob: map["dob"],
        address: map["address"],
      );
}
