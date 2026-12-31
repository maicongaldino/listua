import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../utils/result.dart';

/// Serviço de upload e exclusão de fotos opcionais de produtos no bucket `item-photos`
/// do Supabase Storage (limite de 5 MB, JPEG/PNG/WebP).
class SupabaseStorageService {
  SupabaseStorageService({
    required String supabaseUrl,
    required String supabaseAnonKey,
    this.tokenProvider,
    this.userIdProvider,
    http.Client? httpClient,
  }) : _supabaseUrl = supabaseUrl.endsWith('/')
           ? supabaseUrl.substring(0, supabaseUrl.length - 1)
           : supabaseUrl,
       _supabaseAnonKey = supabaseAnonKey,
       _http = httpClient ?? http.Client();

  static const int maxBytes = 5 * 1024 * 1024;
  static const String bucket = 'item-photos';
  static const Set<String> allowedMimeTypes = {'image/jpeg', 'image/png', 'image/webp'};

  final String _supabaseUrl;
  final String _supabaseAnonKey;
  final String? Function()? tokenProvider;
  final String? Function()? userIdProvider;
  final http.Client _http;

  Future<Result<String>> uploadItemPhoto({
    required Uint8List bytes,
    required String fileName,
    String? mimeType,
  }) async {
    if (bytes.isEmpty) {
      return Result.error(Exception('A imagem selecionada está vazia.'));
    }
    if (bytes.length > maxBytes) {
      return Result.error(Exception('A foto excede o limite máximo de 5 MB.'));
    }

    final resolvedMime = _resolveMimeType(fileName, mimeType);
    if (!allowedMimeTypes.contains(resolvedMime)) {
      return Result.error(Exception('Formato não suportado. Use JPG, PNG ou WebP.'));
    }

    final token = tokenProvider?.call();
    final userId = userIdProvider?.call();
    if (token == null || token.isEmpty || userId == null || userId.isEmpty) {
      return Result.error(Exception('Faça login novamente para enviar fotos de produtos.'));
    }

    final ext = switch (resolvedMime) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
    final objectPath = '$userId/${DateTime.now().microsecondsSinceEpoch}.$ext';
    final uploadUri = Uri.parse('$_supabaseUrl/storage/v1/object/$bucket/$objectPath');

    try {
      final response = await _http.post(
        uploadUri,
        headers: {
          'apikey': _supabaseAnonKey,
          'Authorization': 'Bearer $token',
          'Content-Type': resolvedMime,
          'x-upsert': 'true',
        },
        body: bytes,
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final publicUrl = '$_supabaseUrl/storage/v1/object/public/$bucket/$objectPath';
        return Result.ok(publicUrl);
      }

      return Result.error(
        Exception('Falha ao enviar foto (HTTP ${response.statusCode}). Tente novamente.'),
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  Future<void> deleteItemPhoto(String photoUrl) async {
    final marker = '/storage/v1/object/public/$bucket/';
    final idx = photoUrl.indexOf(marker);
    if (idx == -1) return;

    final token = tokenProvider?.call();
    if (token == null || token.isEmpty) return;

    final objectPath = photoUrl.substring(idx + marker.length);
    if (objectPath.isEmpty) return;

    try {
      await _http.delete(
        Uri.parse('$_supabaseUrl/storage/v1/object/$bucket/$objectPath'),
        headers: {'apikey': _supabaseAnonKey, 'Authorization': 'Bearer $token'},
      );
    } catch (_) {
      // Exclusão de mídia no Storage é best-effort para não bloquear a remoção do item.
    }
  }

  static String _resolveMimeType(String fileName, String? mimeType) {
    final lowerMime = (mimeType ?? '').trim().toLowerCase();
    if (allowedMimeTypes.contains(lowerMime)) return lowerMime;
    if (lowerMime == 'image/jpg') return 'image/jpeg';

    final lowerName = fileName.trim().toLowerCase();
    if (lowerName.endsWith('.png')) return 'image/png';
    if (lowerName.endsWith('.webp')) return 'image/webp';
    if (lowerName.endsWith('.jpg') || lowerName.endsWith('.jpeg')) return 'image/jpeg';
    return 'application/octet-stream';
  }
}
