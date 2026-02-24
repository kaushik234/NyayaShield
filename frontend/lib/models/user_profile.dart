class UserProfile {
  final String uid;
  final String? displayName;
  final String? email;

  UserProfile({required this.uid, this.displayName, this.email});

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'],
      displayName: map['displayName'],
      email: map['email'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
    };
  }
}
