import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/profile_model.dart';

class ProfileCard extends StatelessWidget {
  final ProfileModel profile;

  const ProfileCard({
    super.key,
    required this.profile,
  });

  Future<void> _openLinkedIn() async {
    final url = profile.linkedinUrl;
    if (url.isNotEmpty) {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              profile.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (profile.jobTitle.isNotEmpty || profile.company.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '${profile.jobTitle}${profile.jobTitle.isNotEmpty && profile.company.isNotEmpty ? ' at ' : ''}${profile.company}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (profile.location.isNotEmpty)
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey.shade400),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      profile.location,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                ],
              ),
            if (profile.linkedinUrl.isNotEmpty) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _openLinkedIn,
                child: Row(
                  children: [
                    Icon(Icons.link, size: 16, color: Colors.blue.shade300),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        profile.linkedinUrl,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue.shade300,
                          decoration: TextDecoration.underline,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}