import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;

import '../common/services/api_client.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  final _picker = ImagePicker();
  File? _image;
  bool _loading = false;
  String? _error;

  // 🔍 Analyse qualité : retourne true si l’image est trop floue / mal éclairée
  Future<bool> _isImageLowQuality(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return true;

      final gray = img.grayscale(image);

      // stats pour luminosité + flou
      double sumGray = 0;
      int countGray = 0;

      // Laplacien
      const laplacian = [
        [0, -1, 0],
        [-1, 4, -1],
        [0, -1, 0],
      ];

      double sumLap = 0;
      int countLap = 0;

      // On échantillonne tous les 2 pixels pour ne pas exploser le CPU
      for (int y = 1; y < gray.height - 1; y += 2) {
        for (int x = 1; x < gray.width - 1; x += 2) {
          // FIX 1: Utilisation de .r pour obtenir la valeur du canal Rouge (gris)
          final centerVal = gray.getPixel(x, y).r;
          sumGray += centerVal;
          countGray++;

          double pixel = 0;
          for (int ky = -1; ky <= 1; ky++) {
            for (int kx = -1; kx <= 1; kx++) {
              // FIX 1: Utilisation de .r pour obtenir la valeur du canal Rouge (gris)
              final val = gray.getPixel(x + kx, y + ky).r;
              pixel += laplacian[ky + 1][kx + 1] * val;
            }
          }
          sumLap += pixel * pixel;
          countLap++;
        }
      }

      final meanGray = countGray == 0 ? 0 : sumGray / countGray;
      final varianceLap = countLap == 0 ? 0 : sumLap / countLap;

      // 🔢 Seuils à ajuster selon tes tests
      const darkThreshold = 40.0;   // trop sombre
      const brightThreshold = 230.0; // trop clair
      const blurThreshold = 1200.0; // trop flou

      final tooDark = meanGray < darkThreshold;
      final tooBright = meanGray > brightThreshold;
      final tooBlurry = varianceLap < blurThreshold;

      debugPrint(
        '[QUALITY] meanGray=$meanGray, varianceLap=$varianceLap, '
            'tooDark=$tooDark, tooBright=$tooBright, tooBlurry=$tooBlurry',
      );

      return tooDark || tooBright || tooBlurry;
    } catch (e) {
      debugPrint('[QUALITY] error analyzing image: $e');
      // En cas d’erreur on considère que c’est pas bon
      return true;
    }
  }

  Future<void> _pick(ImageSource src) async {
    setState(() {
      _error = null;
    });

    final xfile = await _picker.pickImage(
      source: src,
      maxWidth: 1280,
    );
    if (xfile == null) return;

    final file = File(xfile.path);

    // 🔍 Vérification qualité
    final lowQuality = await _isImageLowQuality(file);
    /*
    if (lowQuality) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "L'image semble floue ou mal éclairée.\nMerci de reprendre une photo plus nette et bien éclairée.",
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

     */

    if (!mounted) return;
    setState(() {
      _image = file;
    });
  }

  double _parseConfidence(dynamic raw) {
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw?.toString() ?? '') ?? 0.0;
  }

  Future<void> _analyze() async {
    if (_image == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = ApiClient();
      final res = await api.analyzeImage(_image!);
      if (!mounted) return;

      final label = (res['label'] ?? 'Unknown').toString();
      final confidence = _parseConfidence(res['confidence']);
      final advice = (res['advice'] ?? '').toString();

      context.go(
        '/capture/result',
        extra: {
          'label': label,
          'confidence': confidence,
          'advice': advice,
          'imagePath': _image!.path,
        },
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SkinCheck'),
      ),
      // FIX 2: Ajout de SingleChildScrollView pour prévenir l'overflow
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            // Le Column doit avoir une taille minimale dans un SingleChildScrollView
            mainAxisSize: MainAxisSize.min,
            children: [
              // 🔹 Titre + sous-titre
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Analyse de la peau',
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Prends une photo nette d’une zone de peau pour obtenir une analyse préliminaire.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 12),

              // 🔹 Conseils de prise de photo
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "📸 Conseils pour une photo optimale",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text("• Utilise une lumière naturelle ou une lumière douce"),
                      Text("• Évite les ombres fortes et le flash direct"),
                      Text("• Maintiens le téléphone stable"),
                      Text("• Rapproche-toi jusqu’à ce que la lésion remplisse le cadre"),
                      Text("• Vérifie que l’image est nette avant de valider"),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 🔹 Zone d’aperçu de l’image
              // FIX 2: Remplacement d'Expanded par SizedBox pour éviter l'erreur d'Overflow
              SizedBox(
                height: 300, // Hauteur ajustée pour la prévisualisation
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: _image == null
                          ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.image_search_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Aucune image sélectionnée',
                            style: theme.textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Utilise la caméra ou la galerie pour choisir une photo de la zone à analyser.',
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      )
                          : ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          _image!,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // 🔹 Erreur API éventuelle
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                    textAlign: TextAlign.center,
                  ),
                ),

              // 🔹 Boutons Galerie / Caméra
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _loading ? null : () => _pick(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Galerie'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _loading ? null : () => _pick(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Caméra'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 🔹 Bouton analyser
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _image == null || _loading ? null : _analyze,
                  child: _loading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Text('Analyser l’image'),
                ),
              ),

              const SizedBox(height: 8),

              // 🔹 Disclaimer
              Container(
                width: double.infinity,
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
                        'SkinCheck ne fournit pas de diagnostic médical. '
                            'Les résultats sont à but informatif uniquement. '
                            'En cas de doute, consulte toujours un professionnel de santé.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}