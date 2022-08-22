class User {
  String image;
  String name;
  String email;
  String phone;
  String city;
  String district;
  String aboutMeDescription;

  // Constructor
  User({
    required this.image,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.district,
    required this.aboutMeDescription,
  });

  User copy(
          {String? imagePath,
          String? name,
          String? phone,
          String? email,
          String? about,
          String? city,
          String? district}) =>
      User(
        image: imagePath ?? this.image,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        city: city ?? this.city,
        district: district ?? this.district,
        aboutMeDescription: about ?? this.aboutMeDescription,
      );

  static User fromJson(Map<String, dynamic> json) => User(
        image: json['imagePath'],
        name: json['name'],
        email: json['email'],
        city: json['city'],
        district: json['district'],
        aboutMeDescription: json['about'],
        phone: json['phone'],
      );

  Map<String, dynamic> toJson() => {
        'imagePath': image,
        'name': name,
        'email': email,
        'city': city,
        'district': district,
        'about': aboutMeDescription,
        'phone': phone,
      };
}
