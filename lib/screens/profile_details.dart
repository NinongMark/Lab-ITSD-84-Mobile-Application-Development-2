import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../widgets/info_tile.dart';


class ProfileDetails extends StatelessWidget {
  final UserModel user;

  const ProfileDetails({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Details'),
        backgroundColor: const Color.fromARGB(255, 88, 88, 88),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 49, 49, 49),
              ),
            ),
            //details
            const SizedBox(height: 20),
            InfoTile(icon: Icons.person, text: 'Full Name: ${user.name}'),
            InfoTile(icon: Icons.work, text: 'Role: ${user.role}'),
            InfoTile(icon: Icons.email, text: 'Email: ${user.email}'),
            InfoTile(icon: Icons.location_on, text: 'Location: ${user.location}'),
            const SizedBox(height: 36),
            const Text(
              'Bio',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color.fromARGB(255, 63, 63, 63),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  user.bio,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}