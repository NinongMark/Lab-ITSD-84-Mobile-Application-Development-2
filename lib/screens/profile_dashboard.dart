import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../widgets/stat_card.dart';
import 'profile_details.dart';

class ProfileDashboard extends StatefulWidget {
  const ProfileDashboard({super.key});

  @override
  ProfileDashboardState createState() => ProfileDashboardState();
}

class ProfileDashboardState extends State<ProfileDashboard> {
  UserModel user = const UserModel(
    name: 'Kian Mark D. Gonzales',
    role: 'Developer',
    email: 's.gonzales.kianmark@cmu.edu.ph',
    location: 'P-1 Delapa, Quezon',
    bio: 'BIO-derm',
    profileImagePath: 'assets/profile.jpeg',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            height: 250,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color.fromARGB(255, 30, 30, 30), Color.fromARGB(255, 10, 10, 10)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  //Profile
                  CircleAvatar(
                    radius: 70,
                    backgroundColor: Colors.grey[800],
                    backgroundImage: user.profileImagePath != null
                        ? AssetImage(user.profileImagePath!)
                        : null,
                    child: user.profileImagePath == null
                        ? Icon(Icons.person, size: 80, color: Colors.white70)
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    user.role,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      StatCard(
                        icon: Icons.folder,
                        count: '3',
                        label: 'Project(s)',
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                      StatCard(
                        icon: Icons.people,
                        count: '20',
                        label: 'Followers',
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                      StatCard(
                        icon: Icons.person_add,
                        count: '12',
                        label: 'Following',
                        color: Color.fromARGB(255, 0, 0, 0),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProfileDetails(user: user),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 31, 31, 31),
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    child: const Text('More Details'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}