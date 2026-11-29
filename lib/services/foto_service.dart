import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'manejo_errores.dart';

/// Sube fotos de productos al bucket público `productos` en Supabase Storage
/// y construye su URL pública (F-13).
class FotoService {
  FotoService._();

  static final FotoService instancia = FotoService._();

  static const String _bucket = 'productos';

  SupabaseClient get _db => Supabase.instance.client;

  /// Sube [archivo] con nombre `<milisegundos>_<nombre>` y devuelve la ruta.
  Future<String> subir(XFile archivo) async {
    final nombre = '${DateTime.now().millisecondsSinceEpoch}_${archivo.name}';
    try {
      final bytes = await archivo.readAsBytes();
      final opciones = archivo.mimeType != null
          ? FileOptions(contentType: archivo.mimeType)
          : const FileOptions();
      await _db.storage.from(_bucket).uploadBinary(
            nombre,
            bytes,
            fileOptions: opciones,
          );
      return nombre;
    } catch (e) {
      throw errorDeServicio(e);
    }
  }

  /// Devuelve la URL pública de la foto guardada en [ruta] (no usa la red).
  String urlPublica(String ruta) {
    return _db.storage.from(_bucket).getPublicUrl(ruta);
  }
}
