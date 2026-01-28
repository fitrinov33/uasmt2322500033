import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:file_picker/file_picker.dart';

class CetakPengeluaran extends StatelessWidget {
  final List<dynamic> dataCetak;
  const CetakPengeluaran({super.key, required this.dataCetak});

  int get total {
    int t = 0;
    for (var d in dataCetak) {
      t += int.tryParse(d["jumlah"].toString()) ?? 0;
    }
    return t;
  }

  String rupiah(int n) {
    return "Rp ${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}";
  }

  Future<void> cetakPdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        margin: const pw.EdgeInsets.all(32),
        build:
            (_) => [
              pw.Text(
                "LAPORAN PENGELUARAN MAHASISWA",
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text("Total Pengeluaran: ${rupiah(total)}"),
              pw.SizedBox(height: 16),

              pw.Table.fromTextArray(
                headers: const [
                  "No",
                  "Tanggal",
                  "Kategori",
                  "Keterangan",
                  "Jumlah",
                ],
                data: List.generate(
                  dataCetak.length,
                  (i) => [
                    "${i + 1}",
                    dataCetak[i]["tanggal"],
                    dataCetak[i]["kategori"],
                    dataCetak[i]["keterangan"],
                    rupiah(int.parse(dataCetak[i]["jumlah"])),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  "Dicetak: ${DateTime.now().toString().substring(0, 10)}",
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ),
            ],
      ),
    );

    await Printing.layoutPdf(onLayout: (f) async => pdf.save());
  }

  Future<void> csv() async {
  final b = StringBuffer();
  b.writeln("No,Tanggal,Kategori,Keterangan,Jumlah");

  for (int i = 0; i < dataCetak.length; i++) {
    b.writeln(
      "${i + 1},${dataCetak[i]["tanggal"]},${dataCetak[i]["kategori"]},${dataCetak[i]["keterangan"]},${dataCetak[i]["jumlah"]}",
    );
  }

  final bytes = Uint8List.fromList(b.toString().codeUnits);

  await Printing.sharePdf(
    bytes: bytes,
    filename: "laporan_pengeluaran.csv",
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Pengeluaran"),
        backgroundColor: Colors.green.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: const Text("Total Pengeluaran"),
                subtitle: Text(rupiah(total)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.picture_as_pdf),
                      onPressed: cetakPdf,
                    ),
                    IconButton(
                      icon: const Icon(Icons.table_chart),
                      onPressed: csv,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: dataCetak.length,
                itemBuilder: (_, i) {
                  final d = dataCetak[i];
                  return ListTile(
                    leading: Text("${i + 1}"),
                    title: Text(d["keterangan"]),
                    subtitle: Text("${d["tanggal"]} • ${d["kategori"]}"),
                    trailing: Text(rupiah(int.parse(d["jumlah"]))),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
