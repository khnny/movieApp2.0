class ProfileModel {
  final String id;
  final String name;
  final bool isKid;

  const ProfileModel({
    required this.id,
    required this.name,
    this.isKid = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isKid': isKid,
      };

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      name: json['name'] as String,
      isKid: json['isKid'] as bool? ?? false,
    );
  }
}
