import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets.dart';

/// Full-screen story; tap anywhere or press close to dismiss.
class StoryPage extends StatelessWidget {
  const StoryPage({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: user.color,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              Positioned(
                top: 12,
                left: 16,
                right: 8,
                child: Row(
                  children: <Widget>[
                    Avatar(user: user, radius: 18),
                    const SizedBox(width: 10),
                    Text(user.name,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    '${user.name.split(' ').first}\'s story',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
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
