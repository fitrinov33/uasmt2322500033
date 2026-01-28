import 'package:flutter/material.dart';
import 'globals.dart';
import 'entri_pengeluaran.dart';

class DetailPengeluaran extends StatelessWidget {
  final Map data;
  const DetailPengeluaran({super.key, required this.data});

  String rupiah(String v) {
    final n = int.tryParse(v) ?? 0;
    return "Rp ${n.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}";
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text("Detail Pengeluaran"),
        backgroundColor: Colors.green.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: "Edit",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EntriPengeluaran(data: data)),
              ).then((_) => Navigator.pop(context));
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "Bukti Transaksi",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 8),

          GestureDetector(
            onTap: () {
              if (data["bukti"] != null &&
                  data["bukti"].toString().isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) =>
                            _FullscreenImage(url: "$urlCover${data["bukti"]}"),
                  ),
                );
              }
            },
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 220),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child:
                    data["bukti"] != null && data["bukti"].toString().isNotEmpty
                        ? Image.network(
                          Uri.encodeFull("$urlCover${data["bukti"]}"),
                          fit: BoxFit.contain,
                          errorBuilder:
                              (_, __, ___) => const Center(
                                child: Icon(Icons.broken_image, size: 64),
                              ),
                        )
                        : const Center(
                          child: Icon(Icons.image_not_supported, size: 64),
                        ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    "Total Pengeluaran",
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    rupiah(data["jumlah"]),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _infoRow("Tanggal", data["tanggal"]),
                  _infoRow(
                    "Kategori",
                    data["kategori"],
                    badge: true,
                    badgeColor: warnaKategori(data["kategori"]),
                  ),
                  _infoRow("Metode", data["metode_pembayaran"]),
                  _infoRow("Keterangan", data["keterangan"], multiline: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(
    String label,
    String value, {
    bool multiline = false,
    bool badge = false,
    Color? badgeColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment:
            multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          Expanded(
            child:
                badge
                    ? Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        value,
                        style: const TextStyle(color: Colors.white),
                      ),
                    )
                    : Text(value, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}

class _FullscreenImage extends StatelessWidget {
  final String url;
  const _FullscreenImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(child: InteractiveViewer(child: Image.network(url))),
    );
  }
}
