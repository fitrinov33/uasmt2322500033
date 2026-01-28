import 'package:flutter/services.dart';

late String ip;

Future<void> initIp() async {
  ip = (await rootBundle.loadString("assets/ip.txt")).trim();
}

String get urlApi => "http://$ip/management_pengeluaran/pengeluaran.php";
String get urlCover => "http://$ip/management_pengeluaran/bukti.php?f=";
