import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Manages optional on-demand offline AI packs in app documents storage so the
/// base APK remains small and users can free storage anytime.
class OfflineModelManager {
  static const String _dirName = 'resq_offline_ai';
  static const String customModelFileName = 'custom_injury_model.tflite';
  static const String customLabelsFileName = 'custom_labels.txt';
  static const String llmPackFileName = 'resq_offline_llm.bin';

  Future<Directory> _getStorageDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory('${appDir.path}/$_dirName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<File?> getDownloadedInjuryModel() async {
    final dir = await _getStorageDir();
    final modelFile = File('${dir.path}/$customModelFileName');
    final labelsFile = File('${dir.path}/$customLabelsFileName');
    if (await modelFile.exists() && await labelsFile.exists()) {
      return modelFile;
    }
    return null;
  }

  Future<File?> getDownloadedInjuryLabels() async {
    final dir = await _getStorageDir();
    final labelsFile = File('${dir.path}/$customLabelsFileName');
    return await labelsFile.exists() ? labelsFile : null;
  }

  Future<bool> isLlmPackDownloaded() async {
    final dir = await _getStorageDir();
    return File('${dir.path}/$llmPackFileName').exists();
  }

  /// Returns total bytes used by optional downloaded offline AI packs.
  Future<int> getDownloadedBytes() async {
    final dir = await _getStorageDir();
    int total = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  String formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  /// Streams an optional model pack to disk with progress (0.0 to 1.0).
  Future<File> downloadPack({
    required Uri url,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    final dir = await _getStorageDir();
    final target = File('${dir.path}/$fileName');
    final temp = File('${dir.path}/$fileName.part');

    final request = http.Request('GET', url);
    final response = await request.send();
    if (response.statusCode != 200) {
      throw Exception('Download failed (HTTP ${response.statusCode})');
    }

    final totalBytes = response.contentLength ?? 0;
    int received = 0;
    final sink = temp.openWrite();

    try {
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (totalBytes > 0 && onProgress != null) {
          onProgress(received / totalBytes);
        }
      }
      await sink.flush();
      await sink.close();
      if (await target.exists()) {
        await target.delete();
      }
      return await temp.rename(target.path);
    } catch (e) {
      await sink.close();
      if (await temp.exists()) await temp.delete();
      rethrow;
    }
  }

  /// Deletes all optional downloaded AI packs to reclaim user storage.
  Future<void> clearDownloadedPacks() async {
    final dir = await _getStorageDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}
