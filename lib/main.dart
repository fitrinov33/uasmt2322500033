import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'globals.dart';
import 'entri_pengeluaran.dart';
import 'cetak_pengeluaran.dart';
import 'detail_pengeluaran.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initIp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DashboardPengeluaran(),
    );
  }
}

class DashboardPengeluaran extends StatefulWidget {
  const DashboardPengeluaran({super.key});

  @override
  State<DashboardPengeluaran> createState() => _DashboardPengeluaranState();
}

class _DashboardPengeluaranState extends State<DashboardPengeluaran> {
  final String url = urlApi;

  List<dynamic> data = [];
  List<dynamic> filtered = [];
  String filterKategori = "Semua";

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final res = await http.post(Uri.parse(url), body: {"aksi": "tampil"});
    data = json.decode(res.body);
    applyFilter();
  }

  void applyFilter() {
    filtered =
        filterKategori == "Semua"
            ? data
            : data.where((e) => e["kategori"] == filterKategori).toList();
    setState(() {});
  }

  void hapus(String id) async {
    await http.post(
      Uri.parse(url),
      body: {"aksi": "hapus", "id_pengeluaran": id},
    );
    loadData();
  }

  void konfirmasiHapus(String id) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Hapus Pengeluaran"),
            content: const Text(
              "Data yang dihapus tidak dapat dikembalikan.\nYakin ingin menghapus?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Batal"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  Navigator.pop(context);
                  hapus(id);
                },
                child: const Text("Hapus"),
              ),
            ],
          ),
    );
  }

  Color warnaKategori(String k) {
    switch (k) {
      case "Makan":
        return Colors.orange;
      case "Transport":
        return Colors.blue;
      case "Pendidikan":
        return Colors.purple;
      case "Hiburan":
        return Colors.pink;
      case "Kesehatan":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String rupiah(String v) {
    final n = int.tryParse(v) ?? 0;
    return "Rp ${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text("Catatan Pengeluaran"),
        backgroundColor: Colors.green.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: "Laporan",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CetakPengeluaran(dataCetak: filtered),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: "Tambah",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EntriPengeluaran()),
              ).then((_) => loadData());
            },
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField(
              value: filterKategori,
              decoration: const InputDecoration(
                labelText: "Kategori Pengeluaran",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              items:
                  const [
                        "Semua",
                        "Makan",
                        "Transport",
                        "Pendidikan",
                        "Hiburan",
                        "Kesehatan",
                        "Lainnya",
                      ]
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
              onChanged: (v) {
                filterKategori = v!;
                applyFilter();
              },
            ),
          ),

          Expanded(
            child:
                filtered.isEmpty
                    ? const Center(child: Text("Belum ada pengeluaran"))
                    : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: filtered.length,
                      itemBuilder: (c, i) {
                        final item = filtered[i];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(blurRadius: 6, color: Colors.black12),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 90,
                                decoration: BoxDecoration(
                                  color: warnaKategori(item["kategori"]),
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(12),
                                  ),
                                ),
                              ),

                              Expanded(
                                child: ListTile(
                                  title: Text(
                                    rupiah(item["jumlah"]),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                      color: Colors.green,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item["keterangan"]),
                                      Text(
                                        item["tanggal"],
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.chevron_right),
                                        tooltip: "Detail",
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (_) => DetailPengeluaran(
                                                    data: item,
                                                  ),
                                            ),
                                          ).then((_) => loadData());
                                        },
                                      ),

                                      IconButton(
                                        icon: const Icon(Icons.delete),
                                        color: Colors.red,
                                        tooltip: "Hapus",
                                        onPressed:
                                            () => konfirmasiHapus(
                                              item["id_pengeluaran"],
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
