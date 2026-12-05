import 'dart:typed_data';

/// Un cuaderno abierto en el editor que acepta cambios de la nube en vivo (lo implementa NotebookScreen).
/// Todos los métodos devuelven false si ahora no se puede aplicar sin riesgo: el motor lo deja para después (aviso de siempre).
abstract class LiveNotebook {
  String get id;

  /// Ids de todas las hojas del cuaderno en memoria (todas las secciones).
  Set<String> get sheetIds;

  /// Reemplaza el contenido de la hoja [sheetId] (que ya está en el cuaderno) por [bytes] (un .sheet válido). Solo si en
  /// disco sigue [expectDiskMd5] y la hoja se puede soltar (no sucia, sin selección, trazo, foco ni historial que la toque).
  Future<bool> replaceSheet(String sheetId, Uint8List bytes, String expectDiskMd5);

  /// Escribe el archivo de una hoja que el cuaderno todavía no tiene (llega antes que el notebook.json que la nombra).
  Future<bool> putNewSheetFile(String sheetId, Uint8List bytes);

  /// Borra el archivo de una hoja que el cuaderno ya no tiene (la borró la nube y el notebook.json nuevo ya se aplicó).
  Future<bool> deleteSheetFile(String sheetId, String expectDiskMd5);

  /// Aplica a la memoria y al disco un notebook.json nuevo ([text], ya validado). Solo si en disco sigue [expectDiskMd5]
  /// y en memoria no hay nada sin guardar.
  Future<bool> applyNotebookJson(String text, String expectDiskMd5);
}
