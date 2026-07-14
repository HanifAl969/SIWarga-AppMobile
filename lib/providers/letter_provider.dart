import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/letter_model.dart';

class LetterProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  List<LetterModel> _letters = [];

  List<LetterModel> get letters => _letters;

  Future<void> loadLetters() async {
    final db = await _db.database;
    final rows = await db.query('letters', orderBy: 'date DESC');
    _letters = rows.map((r) => LetterModel.fromDb(r)).toList();
    notifyListeners();
  }

  Future<List<LetterModel>> getLettersByUser(String userId) async {
    final db = await _db.database;
    final rows = await db.query(
      'letters',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return rows.map((r) => LetterModel.fromDb(r)).toList();
  }

  Future<void> submitLetter(LetterModel letter) async {
    final db = await _db.database;
    await db.insert('letters', letter.toDb());
    await loadLetters();
  }

  Future<void> updateStatus(String id, String status, {String? adminNote}) async {
    final db = await _db.database;
    final values = <String, dynamic>{'status': status};
    if (adminNote != null) values['adminNote'] = adminNote;
    await db.update('letters', values, where: 'id = ?', whereArgs: [id]);

    if (status == 'selesai') {
      final rows = await db.query('letters', where: 'id = ?', whereArgs: [id]);
      if (rows.isNotEmpty) {
        final letter = LetterModel.fromDb(rows.first);
        final filePath = await _generatePdf(letter);
        await db.update('letters', {'filePath': filePath}, where: 'id = ?', whereArgs: [id]);
      }
    }

    await loadLetters();
  }

  Future<String> _generatePdf(LetterModel letter) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'SURAT KETERANGAN',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                  'RT 03 / RW 07',
                  style: pw.TextStyle(fontSize: 14),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Divider(),
              pw.SizedBox(height: 16),
              _pdfRow('Jenis Surat', letter.letterType),
              _pdfRow('Nama Pemohon', letter.userName),
              _pdfRow('Tanggal', letter.date),
              _pdfRow('Alasan', letter.reason),
              pw.SizedBox(height: 24),
              pw.Text(
                'Surat ini diterbitkan oleh pengurus RT/RW dan dapat digunakan sebagaimana mestinya.',
                style: pw.TextStyle(fontSize: 11),
              ),
              pw.SizedBox(height: 32),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text('Jakarta, ${letter.date}'),
                      pw.SizedBox(height: 40),
                      pw.Text('Ketua RT'),
                      pw.SizedBox(height: 4),
                      pw.Container(width: 120, child: pw.Divider()),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    final dbPath = await getDatabasesPath();
    final dir = Directory(p.join(dbPath, 'letter_files'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final filePath = p.join(dir.path, '${letter.id}.pdf');
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());
    return filePath;
  }

  pw.Widget _pdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          ),
          pw.Text(':  $value'),
        ],
      ),
    );
  }

  Future<void> deleteLetter(String id) async {
    final db = await _db.database;
    final rows = await db.query('letters', where: 'id = ?', whereArgs: [id]);
    if (rows.isNotEmpty) {
      final letter = LetterModel.fromDb(rows.first);
      if (letter.filePath != null) {
        final file = File(letter.filePath!);
        if (await file.exists()) await file.delete();
      }
    }
    await db.delete('letters', where: 'id = ?', whereArgs: [id]);
    await loadLetters();
  }
}
