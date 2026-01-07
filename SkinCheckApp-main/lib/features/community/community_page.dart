import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../result/result_models.dart';

enum CommunityFilter { all, consult, monitor, benign }

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  late Future<List<Map<String, dynamic>>> _futurePosts;
  CommunityFilter _currentFilter = CommunityFilter.all;
  final _dateFormat = DateFormat('yyyy-MM-dd HH:mm');

  @override
  void initState() {
    super.initState();
    _futurePosts = _loadPosts();
  }

  Future<List<Map<String, dynamic>>> _loadPosts() async {
    final supabase = Supabase.instance.client;

    final response = await supabase
        .from('posts')
        .select()
        .order('created_at', ascending: false);

    final list = (response as List).cast<Map<String, dynamic>>();
    return list;
  }

  Future<void> _refresh() async {
    setState(() {
      _futurePosts = _loadPosts();
    });
  }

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

  String _formatDate(dynamic raw) {
    if (raw == null) return '';
    try {
      final dt = DateTime.parse(raw.toString());
      return _dateFormat.format(dt);
    } catch (_) {
      return raw.toString();
    }
  }

  String _filterLabel(CommunityFilter f) {
    switch (f) {
      case CommunityFilter.all:
        return 'Tous';
      case CommunityFilter.consult:
        return 'Consult';
      case CommunityFilter.monitor:
        return 'Monitor';
      case CommunityFilter.benign:
        return 'Benign';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Communauté'),
      ),
      body: Column(
        children: [
          // 🔹 Barre de filtre
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Text('Filtre : '),
                const SizedBox(width: 8),
                DropdownButton<CommunityFilter>(
                  value: _currentFilter,
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _currentFilter = value;
                    });
                  },
                  items: CommunityFilter.values.map((f) {
                    return DropdownMenuItem(
                      value: f,
                      child: Text(_filterLabel(f)),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _futurePosts,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text('Erreur de chargement : ${snapshot.error}'),
                    );
                  }
                  final posts = snapshot.data ?? [];

                  // 🔹 Filtrage selon le risque
                  final filtered = posts.where((post) {
                    if (_currentFilter == CommunityFilter.all) return true;
                    final label = (post['label'] ?? '').toString().toLowerCase();
                    switch (_currentFilter) {
                      case CommunityFilter.all:
                        return true;
                      case CommunityFilter.consult:
                        return label.contains('consult');
                      case CommunityFilter.monitor:
                        return label.contains('monitor');
                      case CommunityFilter.benign:
                        return label.contains('benign');
                    }
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text(
                        'Aucun post pour ce filtre.\nPublie un résultat pour commencer.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final post = filtered[index];
                      final imageUrl = post['image_url'] as String?;
                      final label = (post['label'] ?? '').toString();
                      final rawConfidence = post['confidence'];
                      double confidence;
                      if (rawConfidence is num) {
                        confidence = rawConfidence.toDouble();
                      } else {
                        confidence = double.tryParse(rawConfidence?.toString() ?? '') ?? 0.0;
                      }
                      final createdAtStr = _formatDate(post['created_at']);
                      final advice = (post['advice'] ?? '').toString();

                      final risk = parseLabel(label);
                      final riskColor = _riskColor(risk);
                      final riskLabel = _riskText(risk);

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          context.go(
                            '/community/detail',
                            extra: {
                              'imageUrl': imageUrl ?? '',
                              'label': label,
                              'confidence': confidence,
                              'advice': advice,
                              'createdAt': post['created_at']?.toString(),
                            },
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (imageUrl != null && imageUrl.isNotEmpty)
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: Image.network(
                                      imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stack) =>
                                      const Center(child: Icon(Icons.broken_image)),
                                    ),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Ligne titre + badge
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            label.toUpperCase(),
                                            style: theme.textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: riskColor,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: riskColor.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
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
                                    const SizedBox(height: 4),
                                    Text(
                                      'Confiance : ${(confidence * 100).toStringAsFixed(1)}%',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    if (createdAtStr.isNotEmpty)
                                      Text(
                                        createdAtStr,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: Colors.grey,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
