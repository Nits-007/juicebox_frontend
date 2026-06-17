class ProfileModel {
  final String name;
  final String linkedinUrl;
  final String location;
  final String jobTitle;
  final String company;

  ProfileModel({
    required this.name,
    required this.linkedinUrl,
    required this.location,
    required this.jobTitle,
    required this.company,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      name: json['name'] ?? '',
      linkedinUrl: json['linkedin_url'] ?? '',
      location: json['location'] ?? '',
      jobTitle: json['job_title'] ?? '',
      company: json['company'] ?? '',
    );
  }
}