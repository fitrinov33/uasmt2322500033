import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'globals.dart';

class EntriPengeluaran extends StatefulWidget {
  final Map? data;
  const EntriPengeluaran({super.key, this.data});

  @override
  State<EntriPengeluaran> createState() => _EntriPengeluaranState();
}

class _EntriPengeluaranState extends State<EntriPengeluaran> {
  final _formKey = GlobalKey<FormState>();

  final tanggal = TextEditingController();
  final keterangan = TextEditingController();
  final jumlah = TextEditingController();

  String kategori = "Makan";
  String metode = "Tunai";

  Uint8List? imageBytes;
  String? imageName;
  bool edit = false;

  @override
  void initState() {
    super.initState();
    if (widget.data != null) {
      edit = true;
      tanggal.text = widget.data!["tanggal"];
      kategori = widget.data!["kategori"];
      keterangan.text = widget.data!["keterangan"];

      jumlah.text = formatRupiah(widget.data!["jumlah"].toString());

      metode = widget.data!["metode_pembayaran"];
      imageName = widget.data!["bukti"];
    }
  }

  Future<void> pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          tanggal.text.isNotEmpty
              ? DateTime.parse(tanggal.text)
              : DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      tanggal.text = picked.toString().substring(0, 10);
      setState(() {});
    }
  }

  String formatRupiah(String value) {
    if (value.isEmpty) return "";
    final number = int.parse(value.replaceAll(RegExp(r'[^0-9]'), ''));
    return "Rp ${number.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}";
  }

  String cleanRupiah(String value) {
    return value.replaceAll(RegExp(r'[^0-9]'), '');
  }

  Future<void> pilihGambar() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) {
      imageBytes = await img.readAsBytes();
      imageName = img.name;
      setState(() {});
    }
  }

  Future<void> simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final req = http.MultipartRequest("POST", Uri.parse(urlApi));

    req.fields.addAll({
      "aksi": edit ? "ubah" : "simpan",
      "tanggal": tanggal.text,
      "kategori": kategori,
      "keterangan": keterangan.text,
      "jumlah": cleanRupiah(jumlah.text),
      "metode_pembayaran": metode,
      "tanggal_input": DateTime.now().toString().substring(0, 10),
    });

    if (edit) {
      req.fields["id_pengeluaran"] = widget.data!["id_pengeluaran"];
    }

    if (imageBytes != null) {
      req.files.add(
        http.MultipartFile.fromBytes("bukti", imageBytes!, filename: imageName),
      );
    }

    final res = await req.send();

    if (res.statusCode == 200) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan data")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text(edit ? "Edit Pengeluaran" : "Tambah Pengeluaran"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: tanggal,
                readOnly: true,
                keyboardType: TextInputType.none,
                decoration: const InputDecoration(
                  labelText: "Tanggal",
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                onTap: pilihTanggal,
                validator: (v) => v!.isEmpty ? "Tanggal wajib diisi" : null,
              ),

              const SizedBox(height: 16),
              _dropdownKategori(),

              const SizedBox(height: 16),
              _input(keterangan, "Keterangan", 50),

              TextFormField(
                controller: jumlah,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (v) {
                  final clean = cleanRupiah(v);
                  jumlah.value = TextEditingValue(
                    text: formatRupiah(clean),
                    selection: TextSelection.collapsed(
                      offset: formatRupiah(clean).length,
                    ),
                  );
                },
                validator: (v) => v!.isEmpty ? "Jumlah wajib diisi" : null,
                decoration: const InputDecoration(
                  labelText: "Jumlah (Rp)",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),
              _dropdownMetode(),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: pilihGambar,
                icon: const Icon(Icons.upload),
                label: const Text("Upload Bukti (Opsional)"),
              ),

              const SizedBox(height: 8),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                ),
                child:
                    imageBytes != null
                        ? Image.memory(imageBytes!, fit: BoxFit.cover)
                        : (imageName != null
                            ? Image.network(
                              "$urlCover$imageName",
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (_, __, ___) =>
                                      const Center(child: Icon(Icons.image)),
                            )
                            : const Center(child: Text("Tidak ada bukti"))),
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: simpan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text("Simpan", style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropdownKategori() {
    return DropdownButtonFormField(
      value: kategori,
      decoration: const InputDecoration(
        labelText: "Kategori",
        border: OutlineInputBorder(),
      ),
      items:
          const [
            "Makan",
            "Transport",
            "Pendidikan",
            "Hiburan",
            "Kesehatan",
            "Lainnya",
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (v) => setState(() => kategori = v!),
    );
  }

  Widget _dropdownMetode() {
    return DropdownButtonFormField(
      value: metode,
      decoration: const InputDecoration(
        labelText: "Metode Pembayaran",
        border: OutlineInputBorder(),
      ),
      items:
          const [
            "Tunai",
            "E-Wallet",
            "Transfer",
          ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (v) => setState(() => metode = v!),
    );
  }

  Widget _input(TextEditingController c, String label, int max) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        maxLength: max,
        validator: (v) => v!.isEmpty ? "$label wajib diisi" : null,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
