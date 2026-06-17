import 'package:flutter/material.dart';

void main() {
  runApp(const TakvimApp());
}

class TakvimApp extends StatelessWidget {
  const TakvimApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TakvimSayfasi(),
    );
  }
}

class TakvimSayfasi extends StatefulWidget {
  const TakvimSayfasi({super.key});

  @override
  State<TakvimSayfasi> createState() => _TakvimSayfasiState();
}

class _TakvimSayfasiState extends State<TakvimSayfasi> {
  final TextEditingController etkinlikController = TextEditingController();
  final TextEditingController saatController = TextEditingController();

  DateTime secilenGun = DateTime.now();

  final List<Map<String, dynamic>> etkinlikler = [];

  void gunSec() async {
    DateTime? yeniGun = await showDatePicker(
      context: context,
      initialDate: secilenGun,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (yeniGun != null) {
      setState(() {
        secilenGun = yeniGun;
      });
    }
  }

  void etkinlikEkle() {
    String ad = etkinlikController.text;
    String saat = saatController.text;

    if (ad.isEmpty || saat.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen etkinlik adı ve saat giriniz.")),
      );
      return;
    }

    setState(() {
      etkinlikler.add({
        "ad": ad,
        "saat": saat,
        "tarih": secilenGun,
        "tamamlandi": false,
      });

      etkinlikController.clear();
      saatController.clear();
    });
  }

  void etkinlikTamamla(Map<String, dynamic> etkinlik) {
    setState(() {
      etkinlik["tamamlandi"] = !etkinlik["tamamlandi"];
    });
  }

  void etkinlikDuzenle(Map<String, dynamic> etkinlik) {
    TextEditingController yeniAdController =
    TextEditingController(text: etkinlik["ad"]);

    TextEditingController yeniSaatController =
    TextEditingController(text: etkinlik["saat"]);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Etkinliği Düzenle"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: yeniAdController,
                decoration: const InputDecoration(
                  labelText: "Etkinlik adı",
                ),
              ),
              TextField(
                controller: yeniSaatController,
                decoration: const InputDecoration(
                  labelText: "Saat",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () {
                if (yeniAdController.text.isEmpty ||
                    yeniSaatController.text.isEmpty) {
                  return;
                }

                setState(() {
                  etkinlik["ad"] = yeniAdController.text;
                  etkinlik["saat"] = yeniSaatController.text;
                });

                Navigator.pop(context);
              },
              child: const Text("Kaydet"),
            ),
          ],
        );
      },
    );
  }

  List<Map<String, dynamic>> get secilenGununEtkinlikleri {
    return etkinlikler.where((etkinlik) {
      DateTime tarih = etkinlik["tarih"];
      return tarih.day == secilenGun.day &&
          tarih.month == secilenGun.month &&
          tarih.year == secilenGun.year;
    }).toList();
  }

  String tarihYaz(DateTime tarih) {
    return "${tarih.day}.${tarih.month}.${tarih.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Takvim Uygulaması"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              color: Colors.grey[900],
              child: ListTile(
                title: const Text(
                  "Seçilen Gün",
                  style: TextStyle(color: Colors.white70),
                ),
                subtitle: Text(
                  tarihYaz(secilenGun),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: ElevatedButton(
                  onPressed: gunSec,
                  child: const Text("Gün Seç"),
                ),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: etkinlikController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Etkinlik adı",
                labelStyle: TextStyle(color: Colors.white),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: saatController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: "Saat örn: 14:30",
                labelStyle: TextStyle(color: Colors.white),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: etkinlikEkle,
              child: const Text("Etkinlik Ekle"),
            ),

            const SizedBox(height: 15),

            const Text(
              "Seçilen Günün Etkinlikleri",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: secilenGununEtkinlikleri.isEmpty
                  ? const Center(
                child: Text(
                  "Bu güne ait etkinlik yok.",
                  style: TextStyle(color: Colors.white70),
                ),
              )
                  : ListView.builder(
                itemCount: secilenGununEtkinlikleri.length,
                itemBuilder: (context, index) {
                  final etkinlik = secilenGununEtkinlikleri[index];
                  final bool tamamlandi = etkinlik["tamamlandi"];

                  return Card(
                    child: ListTile(
                      leading: IconButton(
                        onPressed: () {
                          etkinlikTamamla(etkinlik);
                        },
                        icon: Icon(
                          tamamlandi
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: tamamlandi ? Colors.green : Colors.grey,
                        ),
                      ),
                      title: Text(
                        etkinlik["ad"],
                        style: TextStyle(
                          decoration: tamamlandi
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: tamamlandi ? Colors.grey : Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        "Saat: ${etkinlik["saat"]}",
                        style: TextStyle(
                          decoration: tamamlandi
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: tamamlandi ? Colors.grey : Colors.black87,
                        ),
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          etkinlikDuzenle(etkinlik);
                        },
                        icon: const Icon(Icons.edit),
                      ),
                    ),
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