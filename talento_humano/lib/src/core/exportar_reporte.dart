import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart' as zip;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:talento_humano/src/core/modelos_rh.dart';

enum FormatoReporte {
  word('docx', 'Word',
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document'),
  excel('xlsx', 'Excel',
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'),
  pdf('pdf', 'PDF', 'application/pdf');

  final String extension;
  final String etiqueta;
  final String mimeType;
  const FormatoReporte(this.extension, this.etiqueta, this.mimeType);
}

/// Datos que se exportan: encabezado + tabla.
class DocumentoReporte {
  final String titulo;
  final List<String> encabezado;
  final TablaReporte tabla;

  const DocumentoReporte({
    required this.titulo,
    required this.encabezado,
    required this.tabla,
  });
}

/// Genera archivos Word (.docx), Excel (.xlsx) y PDF de un reporte.
class ExportadorReporte {
  static const String _azul = '1B3A5C';

  static Future<Uint8List> generar(
    FormatoReporte formato,
    DocumentoReporte doc,
  ) async {
    switch (formato) {
      case FormatoReporte.word:
        return generarDocx(doc);
      case FormatoReporte.excel:
        return generarXlsx(doc);
      case FormatoReporte.pdf:
        return generarPdf(doc);
    }
  }

  /// Genera el archivo y abre el menú de compartir del teléfono
  /// (guardar en Archivos/Drive, enviar por WhatsApp o correo, etc.).
  static Future<void> compartir(
    FormatoReporte formato,
    DocumentoReporte doc, {
    required String nombreBase,
  }) async {
    final bytes = await generar(formato, doc);
    final nombre = '${_nombreArchivo(nombreBase)}.${formato.extension}';

    final XFile archivo;
    if (kIsWeb) {
      archivo = XFile.fromData(bytes, mimeType: formato.mimeType, name: nombre);
    } else {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$nombre');
      await file.writeAsBytes(bytes, flush: true);
      archivo = XFile(file.path, mimeType: formato.mimeType, name: nombre);
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [archivo],
        subject: doc.titulo,
      ),
    );
  }

  static String _nombreArchivo(String base) {
    const acentos = {
      'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', 'ñ': 'n',
      'Á': 'A', 'É': 'E', 'Í': 'I', 'Ó': 'O', 'Ú': 'U', 'Ü': 'U', 'Ñ': 'N',
    };
    final sb = StringBuffer();
    for (final ch in base.split('')) {
      sb.write(acentos[ch] ?? ch);
    }
    return sb
        .toString()
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]+'), '_')
        .replaceAll(RegExp(r'_+'), '_');
  }

  // ---------------------------------------------------------------------------
  // Utilidades XML / ZIP
  // ---------------------------------------------------------------------------

  static String _esc(String s) => s
      .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static Uint8List _zip(Map<String, String> archivos) {
    final archive = zip.Archive();
    archivos.forEach((nombre, contenido) {
      archive.addFile(zip.ArchiveFile.bytes(nombre, utf8.encode(contenido)));
    });
    return Uint8List.fromList(zip.ZipEncoder().encode(archive));
  }

  static const String _xmlDecl =
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';

  // ---------------------------------------------------------------------------
  // Excel (.xlsx)
  // ---------------------------------------------------------------------------

  static String _columna(int i) {
    var n = i + 1;
    var s = '';
    while (n > 0) {
      final r = (n - 1) % 26;
      s = String.fromCharCode(65 + r) + s;
      n = (n - 1) ~/ 26;
    }
    return s;
  }

  static Uint8List generarXlsx(DocumentoReporte doc) {
    final t = doc.tabla;
    final filas = <String>[];
    var r = 1;

    String celda(int col, String texto, int estilo) =>
        '<c r="${_columna(col)}$r" t="inlineStr" s="$estilo"><is>'
        '<t xml:space="preserve">${_esc(texto)}</t></is></c>';

    void fila(List<String> celdas) {
      filas.add('<row r="$r">${celdas.join()}</row>');
      r++;
    }

    fila([celda(0, doc.titulo, 1)]);
    for (final e in doc.encabezado) {
      fila([celda(0, e, 4)]);
    }
    for (final linea in t.resumen) {
      fila([celda(0, linea.trim(), 0)]);
    }
    r++; // renglón en blanco
    if (t.columnas.isNotEmpty) {
      fila([
        for (var i = 0; i < t.columnas.length; i++) celda(i, t.columnas[i], 2),
      ]);
      for (final f in t.filas) {
        fila([for (var i = 0; i < f.length; i++) celda(i, f[i], 3)]);
      }
    }

    final anchos = StringBuffer('<cols>');
    for (var i = 0; i < t.columnas.length; i++) {
      var maximo = t.columnas[i].length;
      for (final f in t.filas) {
        if (i < f.length && f[i].length > maximo) maximo = f[i].length;
      }
      final ancho = (maximo + 2).clamp(10, 50);
      anchos.write(
          '<col min="${i + 1}" max="${i + 1}" width="$ancho" customWidth="1"/>');
    }
    anchos.write('</cols>');
    final cols = t.columnas.isEmpty ? '' : anchos.toString();

    final hoja = '$_xmlDecl<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '$cols<sheetData>${filas.join()}</sheetData></worksheet>';

    const estilos = '$_xmlDecl<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<fonts count="4">'
        '<font><sz val="11"/><name val="Calibri"/></font>'
        '<font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>'
        '<font><b/><sz val="14"/><color rgb="FF$_azul"/><name val="Calibri"/></font>'
        '<font><i/><sz val="10"/><color rgb="FF555555"/><name val="Calibri"/></font>'
        '</fonts>'
        '<fills count="3"><fill><patternFill patternType="none"/></fill>'
        '<fill><patternFill patternType="gray125"/></fill>'
        '<fill><patternFill patternType="solid"><fgColor rgb="FF$_azul"/><bgColor indexed="64"/></patternFill></fill>'
        '</fills>'
        '<borders count="2"><border><left/><right/><top/><bottom/><diagonal/></border>'
        '<border><left style="thin"><color rgb="FFBBBBBB"/></left><right style="thin"><color rgb="FFBBBBBB"/></right>'
        '<top style="thin"><color rgb="FFBBBBBB"/></top><bottom style="thin"><color rgb="FFBBBBBB"/></bottom><diagonal/></border>'
        '</borders>'
        '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
        '<cellXfs count="5">'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
        '<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
        '<xf numFmtId="0" fontId="1" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1"/>'
        '<xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1"><alignment vertical="top" wrapText="1"/></xf>'
        '<xf numFmtId="0" fontId="3" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
        '</cellXfs>'
        '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles>'
        '</styleSheet>';

    return _zip({
      '[Content_Types].xml': '$_xmlDecl<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
          '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
          '<Default Extension="xml" ContentType="application/xml"/>'
          '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
          '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
          '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
          '</Types>',
      '_rels/.rels': '$_xmlDecl<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
          '</Relationships>',
      'xl/workbook.xml': '$_xmlDecl<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
          'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
          '<sheets><sheet name="Reporte" sheetId="1" r:id="rId1"/></sheets></workbook>',
      'xl/_rels/workbook.xml.rels': '$_xmlDecl<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
          '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
          '</Relationships>',
      'xl/styles.xml': estilos,
      'xl/worksheets/sheet1.xml': hoja,
    });
  }

  // ---------------------------------------------------------------------------
  // Word (.docx)
  // ---------------------------------------------------------------------------

  static String _parrafo(
    String texto, {
    int tam = 22,
    bool negrita = false,
    bool cursiva = false,
    String? color,
    int despues = 80,
  }) {
    final rpr = '<w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/>'
        '${negrita ? '<w:b/>' : ''}${cursiva ? '<w:i/>' : ''}'
        '${color != null ? '<w:color w:val="$color"/>' : ''}'
        '<w:sz w:val="$tam"/></w:rPr>';
    return '<w:p><w:pPr><w:spacing w:after="$despues"/></w:pPr>'
        '<w:r>$rpr<w:t xml:space="preserve">${_esc(texto)}</w:t></w:r></w:p>';
  }

  static String _celdaWord(String texto, bool encabezado) {
    final shd = encabezado
        ? '<w:shd w:val="clear" w:color="auto" w:fill="$_azul"/>'
        : '';
    final rpr = '<w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/>'
        '${encabezado ? '<w:b/><w:color w:val="FFFFFF"/>' : ''}'
        '<w:sz w:val="18"/></w:rPr>';
    return '<w:tc><w:tcPr><w:tcW w:w="0" w:type="auto"/>$shd</w:tcPr>'
        '<w:p><w:pPr><w:spacing w:after="0"/></w:pPr>'
        '<w:r>$rpr<w:t xml:space="preserve">${_esc(texto)}</w:t></w:r></w:p></w:tc>';
  }

  static Uint8List generarDocx(DocumentoReporte doc) {
    final t = doc.tabla;
    final horizontal = t.columnas.length >= 5;
    final body = StringBuffer()
      ..write(_parrafo(doc.titulo,
          tam: 32, negrita: true, color: _azul, despues: 120));
    for (final e in doc.encabezado) {
      body.write(_parrafo(e, tam: 18, cursiva: true, color: '555555', despues: 40));
    }
    for (final linea in t.resumen) {
      body.write(_parrafo(linea.trim(), despues: 60));
    }
    body.write(_parrafo('', despues: 60));

    if (t.columnas.isNotEmpty) {
      const lados = ['top', 'left', 'bottom', 'right', 'insideH', 'insideV'];
      final bordes = lados
          .map((l) =>
              '<w:$l w:val="single" w:sz="4" w:space="0" w:color="BBBBBB"/>')
          .join();
      body
        ..write('<w:tbl><w:tblPr><w:tblW w:w="5000" w:type="pct"/>'
            '<w:tblBorders>$bordes</w:tblBorders>'
            '<w:tblCellMar><w:left w:w="80" w:type="dxa"/><w:right w:w="80" w:type="dxa"/></w:tblCellMar>'
            '</w:tblPr><w:tblGrid>')
        ..write(List.filled(t.columnas.length, '<w:gridCol/>').join())
        ..write('</w:tblGrid>')
        ..write('<w:tr><w:trPr><w:tblHeader/></w:trPr>')
        ..write(t.columnas.map((c) => _celdaWord(c, true)).join())
        ..write('</w:tr>');
      for (final f in t.filas) {
        body
          ..write('<w:tr>')
          ..write(f.map((c) => _celdaWord(c, false)).join())
          ..write('</w:tr>');
      }
      body.write('</w:tbl>');
      if (t.filas.isEmpty) {
        body.write(_parrafo('Sin registros para los filtros elegidos.',
            cursiva: true, color: '555555'));
      }
    }
    body.write(_parrafo('', despues: 0));

    final pagina = horizontal
        ? '<w:pgSz w:w="15840" w:h="12240" w:orient="landscape"/>'
        : '<w:pgSz w:w="12240" w:h="15840"/>';
    final documento = '$_xmlDecl<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:body>$body<w:sectPr>$pagina'
        '<w:pgMar w:top="1080" w:right="1080" w:bottom="1080" w:left="1080" w:header="720" w:footer="720" w:gutter="0"/>'
        '</w:sectPr></w:body></w:document>';

    return _zip({
      '[Content_Types].xml': '$_xmlDecl<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
          '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
          '<Default Extension="xml" ContentType="application/xml"/>'
          '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
          '</Types>',
      '_rels/.rels': '$_xmlDecl<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
          '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
          '</Relationships>',
      'word/document.xml': documento,
    });
  }

  // ---------------------------------------------------------------------------
  // PDF
  // ---------------------------------------------------------------------------

  /// Las fuentes estándar del PDF solo traen caracteres latinos básicos
  /// (sí incluyen acentos y ñ); se sustituyen los demás símbolos.
  static String _pdfTexto(String s) => s
      .replaceAll('•', '-')
      .replaceAll('—', '-')
      .replaceAll('–', '-')
      .replaceAll('“', '"')
      .replaceAll('”', '"')
      .replaceAll('’', "'")
      .replaceAll(RegExp(r'[^\x00-\xFF]'), '');

  static Future<Uint8List> generarPdf(DocumentoReporte doc) async {
    final t = doc.tabla;
    final azul = PdfColor.fromHex('#$_azul');
    final pdf = pw.Document(title: doc.titulo, author: 'Talento Humano HSJS');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: t.columnas.length >= 5
            ? PdfPageFormat.letter.landscape
            : PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(36),
        footer: (ctx) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Página ${ctx.pageNumber} de ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
          ),
        ),
        build: (ctx) => [
          pw.Text(
            _pdfTexto(doc.titulo),
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: azul,
            ),
          ),
          pw.SizedBox(height: 6),
          for (final e in doc.encabezado)
            pw.Text(
              _pdfTexto(e),
              style: pw.TextStyle(
                fontSize: 9,
                fontStyle: pw.FontStyle.italic,
                color: PdfColors.grey700,
              ),
            ),
          pw.SizedBox(height: 8),
          for (final linea in t.resumen)
            pw.Text(_pdfTexto(linea.trim()),
                style: const pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 12),
          if (t.columnas.isNotEmpty)
            pw.TableHelper.fromTextArray(
              headers: t.columnas.map(_pdfTexto).toList(),
              data: t.filas.map((f) => f.map(_pdfTexto).toList()).toList(),
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: azul),
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignment: pw.Alignment.centerLeft,
              border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
              cellPadding:
                  const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
            ),
          if (t.columnas.isNotEmpty && t.filas.isEmpty)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 8),
              child: pw.Text(
                'Sin registros para los filtros elegidos.',
                style: pw.TextStyle(
                  fontSize: 10,
                  fontStyle: pw.FontStyle.italic,
                  color: PdfColors.grey700,
                ),
              ),
            ),
        ],
      ),
    );
    return pdf.save();
  }
}
