import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  final Color primaryDark = Color(0xFF1A237E);
  final Color accentColor = Color(0xFFE65100);
  final Color secondaryAccent = Color(0xFFFFE0B2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFBFBFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: Icon(Icons.menu_open_rounded, color: primaryDark),
        title: Text(
          'The Digital Artaller',
          style: TextStyle(
              color: primaryDark,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.0
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: primaryDark, width: 2),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey[200],
                child: Icon(Icons.person, color: primaryDark),
              ),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: primaryDark.withOpacity(0.1),
                          blurRadius: 15,
                          offset: Offset(0, 8),
                        )
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Image.network(
                        'https://images.unsplash.com/photo-1552058544-f2b08422138a?q=80&w=699&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D',
                        width: 160,
                        height: 160,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -10,
                    right: -10,
                    child: Container(
                      padding : EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,

                      ),
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: accentColor,
                        child: Icon(Icons.verified_user, size: 20, color: Colors.white), // Icon diubah
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: 30),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: secondaryAccent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'CHIEF CREATIVE OFFICER',
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              SizedBox(height: 15),

              Text(
                'Samantha Reed',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: primaryDark, // Navy
                  height: 1.1,
                ),
              ),
              SizedBox(height: 20),

              Container(
                padding: EdgeInsets.only(left: 18),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(color: accentColor, width: 4), // Garis oranye tebal
                  ),
                ),
                child: Text(
                  'Driving brand evolution through bold visual storytelling and cohesive cross-platform strategies. Specializing in high-impact, minimalist design systems.',
                  style: TextStyle(
                    fontSize: 16,
                    color: primaryDark.withOpacity(0.7),
                    height: 1.6,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
