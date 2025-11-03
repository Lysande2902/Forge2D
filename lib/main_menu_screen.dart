import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:forge2d_game/game.dart';

import 'package:forge2d_game/leaderboard_screen.dart';
import 'package:forge2d_game/how_to_play_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
          children: [
            const Text(
              'Alien Invasion',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Scaffold(
                      body: GameWidget(game: MyPhysicsGame()),
                    ),
                  ),
                );
              },
              child: const Text('Jugar'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LeaderboardScreen(),
                  ),
                );
              },
              child: const Text('Estadísticas'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HowToPlayScreen(),
                  ),
                );
              },
              child: const Text('Cómo Jugar'),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () async {
                await Supabase.instance.client.auth.signOut();
                // El StreamBuilder en main.dart se encargará de la navegación.
              },
              child: const Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}