class ProfileModel {
  final String name;
  final String city;
  final String state;
  final String fullLocation;

  ProfileModel({
    required this.name,
    required this.city,
    required this.state,
    required this.fullLocation,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      name: json['name'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      fullLocation: json['full_location'] ?? '',
    );
  }
}