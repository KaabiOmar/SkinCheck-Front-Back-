import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'result_models.dart'; // assure-toi que ce chemin est correct

class ResultPage extends StatelessWidget {
  final String label;
  final double confidence;
  final String advice;
  final String? imagePath;

  const ResultPage({
    super.key,
    required this.label,
    required this.confidence,
    required this.advice,
    this.imagePath,
  });

  Color _riskColor(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.benign:
        return Colors.green;
      case RiskLevel.monitor:
        return Colors.orange;
      case RiskLevel.consult:
        return Colors.red;
    }
  }

  String _riskText(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.benign:
        return 'Risque faible';
      case RiskLevel.monitor:
        return 'À surveiller';
      case RiskLevel.consult:
        return 'Risque détecté';
    }
  }

  String _riskDescription(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.benign:
        return 'La probabilité que cette lésion soit bénigne est élevée selon le modèle.';
      case RiskLevel.monitor:
        return 'La lésion présente des caractéristiques qui méritent une surveillance.';
      case RiskLevel.consult:
        return 'Le modèle détecte un risque significatif. Un avis médical est fortement recommandé.';
    }
  }

  Future<void> _shareToCommunity(BuildContext context) async {
    if (imagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune image à partager.')),
      );
      return;
    }

    try {
      final supabase = Supabase.instance.client;
      final file = File(imagePath!);

      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = 'posts/$fileName';

      // ⚠️ Assure-toi que le nom du bucket correspond EXACTEMENT à celui créé dans Supabase
      final storage = supabase.storage.from('skincheck-posts');

      // Upload
      await storage.upload(filePath, file);

      // URL publique
      final publicUrl = storage.getPublicUrl(filePath);

      // Insertion en base
      await supabase.from('posts').insert({
        'image_url': publicUrl,
        'label': label,
        'confidence': confidence,
        'advice': advice,
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Publié dans la communauté ✅')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la publication : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final risk = parseLabel(label);
    final riskColor = _riskColor(risk);
    final riskLabel = _riskText(risk);
    final riskDesc = _riskDescription(risk);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Résultat de l’analyse'),
        leading: const BackButton(),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Image en haut
              if (imagePath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.file(
                      File(imagePath!),
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              else
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.grey.shade200,
                  ),
                  child: Center(
                    child: Text(
                      'Image non disponible',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // 🔹 Carte Diagnostic principal
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titre + badge de risque
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Résultat du modèle',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: riskColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 10,
                                  color: riskColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  riskLabel,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: riskColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Label brut
                      Text(
                        label.toUpperCase(),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: riskColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Confidence
                      Text(
                        'Confiance du modèle : ${(confidence * 100).toStringAsFixed(1)}%',
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),

                      Text(
                        riskDesc,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 🔹 Carte Conseil
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conseil',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        advice.isEmpty
                            ? 'Aucun conseil détaillé n’est disponible pour cette analyse.'
                            : advice,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 🔹 Avertissement médical
              Container(
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Cette application ne fournit pas de diagnostic médical. '
                            'Les résultats sont à but informatif uniquement. '
                            'En cas de doute ou de changement de la lésion, consulte un dermatologue.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🔹 Bouton de publication
              if (imagePath != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _shareToCommunity(context),
                    icon: const Icon(Icons.public),
                    label: const Text('Publier dans la communauté'),
                  ),
                )
              else
                const SizedBox.shrink(),

              const SizedBox(height: 8),

              // 🔹 Bouton retour
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Retour'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
