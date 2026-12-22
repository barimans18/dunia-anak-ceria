import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedDrawingModel {
  final String id;
  final String filePath;
  final String mode;
  final String label;
  final DateTime timestamp;

  const SavedDrawingModel({
    required this.id,
    required this.filePath,
    required this.mode,
    required this.label,
    required this.timestamp,
  });

  String get modeDisplayName =>
      mode == 'coloring' ? 'Mewarnai' : 'Gambar Bebas';

  Map<String, dynamic> toMap() => {
        'id': id,
        'filePath': filePath,
        'mode': mode,
        'label': label,
        'timestamp': timestamp.toIso8601String(),
      };

  factory SavedDrawingModel.fromMap(Map<String, dynamic> map) {
    final mode = (map['mode'] as String?) ?? 'coloring';
    final fallbackLabel = mode == 'coloring' ? 'Mewarnai' : 'Gambar Bebas';
    return SavedDrawingModel(
      id: (map['id'] as String?) ?? '',
      filePath: (map['filePath'] as String?) ?? '',
      mode: mode,
      label: (map['label'] as String?) ?? fallbackLabel,
      timestamp:
          DateTime.tryParse(map['timestamp'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class DrawingHistoryService extends ChangeNotifier {
  static final DrawingHistoryService _instance =
      DrawingHistoryService._internal();
  factory DrawingHistoryService() => _instance;
  DrawingHistoryService._internal();

  static const String _storageKey = 'saved_drawings_history_list';

  Future<Directory> Function()? _directoryProvider;

  List<SavedDrawingModel> _drawings = [];
  bool _isLoading = false;
  bool _isLoaded = false;
  String? _errorMessage;

  List<SavedDrawingModel> get drawings => List.unmodifiable(_drawings);
  bool get isLoading => _isLoading;
  bool get isLoaded => _isLoaded;
  String? get errorMessage => _errorMessage;

  @visibleForTesting
  void setDirectoryProvider(Future<Directory> Function()? provider) {
    _directoryProvider = provider;
  }

  Future<Directory> _resolveBaseDirectory() {
    final provider = _directoryProvider;
    if (provider != null) {
      return provider();
    }
    return getApplicationDocumentsDirectory();
  }

  Future<void> loadDrawings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
        _drawings = decoded
            .map(
              (item) => SavedDrawingModel.fromMap(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .where((item) => item.filePath.isNotEmpty && File(item.filePath).existsSync())
            .toList();
        _drawings.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      } else {
        _drawings = [];
      }
      _isLoaded = true;
    } catch (e) {
      debugPrint('Error loading saved drawings: $e');
      _errorMessage = 'Gagal memuat riwayat karya. Ketuk Coba Lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<SavedDrawingModel?> saveDrawing({
    required Uint8List pngBytes,
    required String mode,
    required String label,
  }) async {
    try {
      final docsDir = await _resolveBaseDirectory();
      final drawingsFolder = Directory('${docsDir.path}/saved_drawings');
      if (!drawingsFolder.existsSync()) {
        await drawingsFolder.create(recursive: true);
      }

      final now = DateTime.now();
      final id = 'drawing_${now.millisecondsSinceEpoch}';
      final filePath = '${drawingsFolder.path}/$id.png';

      final file = File(filePath);
      await file.writeAsBytes(pngBytes, flush: true);

      final item = SavedDrawingModel(
        id: id,
        filePath: filePath,
        mode: mode,
        label: label.trim().isNotEmpty ? label.trim() : 'Karyaku',
        timestamp: now,
      );

      _drawings.insert(0, item);
      await _persist();
      _isLoaded = true;
      _errorMessage = null;
      notifyListeners();
      return item;
    } catch (e) {
      debugPrint('Error saving drawing: $e');
      return null;
    }
  }

  Future<bool> deleteDrawing(String id) async {
    try {
      final index = _drawings.indexWhere((d) => d.id == id);
      if (index == -1) return false;

      final target = _drawings[index];
      final file = File(target.filePath);
      if (file.existsSync()) {
        await file.delete();
      }

      _drawings.removeAt(index);
      await _persist();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting drawing: $e');
      return false;
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_drawings.map((d) => d.toMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
