import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      // ignore: avoid_print
      print('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Compte',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Mode invité'),
                  subtitle: const Text('Vous utilisez l’application sans compte.'),
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Confidentialité & données',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Politique de confidentialité'),
                  subtitle: const Text(
                    'Comment les images et les résultats sont utilisés et stockés.',
                  ),
                  onTap: () {
                    // Tu peux mettre un lien vers un PDF ou une page web plus tard
                    // _openUrl('https://ton-site.com/privacy');
                  },
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: const Text('Utilisation des images'),
                  subtitle: const Text(
                    'Les images envoyées sont utilisées uniquement pour l’analyse et la communauté.',
                  ),
                  onTap: () {},
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Suppression des données'),
                  subtitle: const Text(
                    'Demander la suppression de vos images et analyses.',
                  ),
                  onTap: () {
                    // plus tard : ouvrir un formulaire ou envoyer un email
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Section "À propos"
          Text(
            'À propos',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('À propos de SkinCheck'),
                  subtitle: const Text(
                    'Application d’analyse d’images de peau basée sur un modèle IA.',
                  ),
                  onTap: () {},
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.medical_information_outlined),
                  title: const Text('Limites de l’application'),
                  subtitle: const Text(
                    'SkinCheck ne remplace pas un avis médical professionnel.',
                  ),
                  onTap: () {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Section "Support"
          Text(
            'Support',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Nous contacter'),
                  subtitle: const Text('Signaler un problème ou proposer une amélioration.'),
                  onTap: () {
                    // Tu peux mettre ton email ici
                    // _openUrl('mailto:contact@skincheck.app?subject=Support');
                  },
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Mentions légales'),
                  onTap: () {
                    // _openUrl('https://ton-site.com/legal');
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: Text(
              'SkinCheck • Version 1.0.0',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Projet étudiant – non destiné à un usage clinique.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
