import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class PostDetailPage extends StatelessWidget {
  final String imageUrl;
  final String label;
  final double confidence;
  final String advice;
  final String? createdAt;

  PostDetailPage({
    super.key,
    required this.imageUrl,
    required this.label,
    required this.confidence,
    required this.advice,
    this.createdAt,
  });

  final _dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  Color _labelColor(String label) {
    final lower = label.toLowerCase();
    if (lower.contains('consult')) return Colors.red;
    if (lower.contains('monitor')) return Colors.orange;
    if (lower.contains('benign')) return Colors.green;
    return Colors.blueGrey;
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    try {
      final dt = DateTime.parse(raw);
      return _dateFormat.format(dt);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _labelColor(label);
    final createdStr = _formatDate(createdAt);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du post'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) =>
                  const Center(child: Icon(Icons.broken_image, size: 48)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Confiance : ${(confidence * 100).toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            if (createdStr.isNotEmpty)
              Text(
                'Posté le : $createdStr',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.grey),
              ),
            const SizedBox(height: 16),
            Text(
              'Conseil :',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              advice.isEmpty
                  ? 'Aucun conseil disponible pour ce post.'
                  : advice,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(
              'Important : cette application ne remplace pas un avis médical. '
                  'En cas de doute, consulte un dermatologue.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }
}
