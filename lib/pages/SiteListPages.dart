import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:yonetim/pages/SiteManagment.dart'; // Bu dosyayı oluşturmanız gerekecek
import 'package:yonetim/services/DatabaseService.dart';

class SiteListPages extends StatefulWidget {
  const SiteListPages({super.key});

  @override
  State<SiteListPages> createState() => _SiteListPagesState();
}

class _SiteListPagesState extends State<SiteListPages> {
  final DatabaseService _databaseService = DatabaseService();

  void _showDeleteConfirmDialog(String siteKey, String siteAdi) {
    showDialog(
      context: context,
      builder: (alertDialogContext) {
        return AlertDialog(
          title: const Text("Silmeyi Onayla"),
          content: Text(
            "'$siteAdi' adlı siteyi silmek istediğinize emin misiniz?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(alertDialogContext),
              child: const Text("İptal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(alertDialogContext); // Diyaloğu kapat

                if (!mounted) return;

                bool basarili = await _databaseService.siteSil(siteKey);

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      basarili
                          ? "'$siteAdi' başarıyla silindi."
                          : "Silme işlemi başarısız oldu.",
                    ),
                    backgroundColor: basarili ? Colors.green : Colors.red,
                  ),
                );
              },
              child: const Text("Sil"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kayıtlı Siteler"),
        backgroundColor: const Color.fromARGB(255, 171, 255, 171),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _databaseService.getSitelerStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Bir hata oluştu: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
            return const Center(
              child: Text("Henüz eklenmiş bir site bulunmuyor."),
            );
          }

          final data = snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          final sitelerListesi = data.entries.map((entry) {
            return {"key": entry.key, ...entry.value as Map<dynamic, dynamic>};
          }).toList();

          // En son eklenen en üste gelsin diye listeyi ters çevirebiliriz
          sitelerListesi.sort(
            (a, b) => b['eklenmeTarihi'].compareTo(a['eklenmeTarihi']),
          );

          return ListView.builder(
            itemCount: sitelerListesi.length,
            itemBuilder: (context, index) {
              final site = sitelerListesi[index];
              final siteKey = site['key'] as String;
              final siteAdi = site['siteAdi'] as String? ?? 'İsimsiz Site';
              final siteIli = site['il'] as String? ?? 'Belirtilmemiş';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.apartment),
                  title: Text(siteAdi),
                  subtitle: Text(siteIli),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _showDeleteConfirmDialog(siteKey, siteAdi),
                  ),
                  onTap: () {
                    // Site detay sayfasına git
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SiteManagment(siteKey: siteKey, siteAdi: siteAdi),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
