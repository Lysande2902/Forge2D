import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late final Future<List<Map<String, dynamic>>> _futureProfiles;

  @override
  void initState() {
    super.initState();
    _futureProfiles = _fetchProfiles();
  }

  Future<List<Map<String, dynamic>>> _fetchProfiles() async {
    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('username, highest_score, best_time')
          .order('highest_score', ascending: false)
          .limit(100);
      return data;
    } catch (e) {
      // Si hay un error, muestra un mensaje en la consola y devuelve una lista vacía.
      debugPrint("Error fetching profiles: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tabla de Clasificación'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureProfiles,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No se pudieron cargar las estadísticas.'));
          }

          final profiles = snapshot.data!;

          return ListView.builder(
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              final profile = profiles[index];
              return ListTile(
                leading: Text('#${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                title: Text(profile['username'] as String? ?? 'N/A'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Score: ${profile['highest_score'] ?? 0}'),
                    Text('Time: ${profile['best_time']?.toStringAsFixed(2) ?? '-.--'}s'),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}