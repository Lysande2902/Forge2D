import 'package:flutter/material.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cómo Jugar'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[900],
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionTitle('Objetivo del Juego'),
          _buildSectionText(
            'Lanza a los aliens para destruir todas las estructuras y eliminar a los enemigos del nivel.',
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Habilidades de los Aliens'),
          _buildAbilityInfo(
            'assets/images/alienBlue_round.png',
            'Alien Azul',
            'Tócalo en el aire para que se divida en tres proyectiles más pequeños. Ideal para causar daño en área.',
          ),
          _buildAbilityInfo(
            'assets/images/alienYellow_round.png',
            'Alien Amarillo',
            'Tócalo en el aire para darle un potente impulso de velocidad. Perfecto para romper bloques resistentes.',
          ),
          _buildAbilityInfo(
            'assets/images/alienGreen_round.png',
            'Alien Verde',
            'Tócalo en el aire para que se vuelva súper pesado. Útil para derrumbar estructuras desde la base.',
          ),
          _buildAbilityInfo(
            'assets/images/alienPink_round.png',
            'Alien Rosa',
            'Es el alien estándar, no tiene ninguna habilidad especial.',
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Durabilidad de los Bloques'),
          _buildSectionText(
            'Los bloques se dañan y se rompen con los impactos. Los materiales más duros como la piedra o el metal necesitarán golpes más fuertes o el uso de habilidades para ser destruidos.',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.orangeAccent,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSectionText(String text) {
    return Text(
      text,
      style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
    );
  }

  Widget _buildAbilityInfo(String imagePath, String name, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(imagePath, width: 50, height: 50),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}