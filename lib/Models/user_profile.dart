class UserProfile {
  String uid;
  String name;


  UserProfile({
    required this.uid,
    required this.name,
  
  });

  // JSON se object bananay ke liye
  UserProfile.fromJson(Map<String, dynamic> json)
      : uid = json['uid'],
        name = json['name'];
      

  // Object ko JSON mei convert karne ke liye
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
    };
  }
}
