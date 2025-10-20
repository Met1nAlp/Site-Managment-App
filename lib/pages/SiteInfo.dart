import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class SiteInfo extends StatefulWidget {
  const SiteInfo({super.key, required this.siteKey, required this.siteAdi});

  final String siteKey;
  final String siteAdi;

  @override
  State<SiteInfo> createState() => _SiteInfoState();
}

class _SiteInfoState extends State<SiteInfo> {
  late final DatabaseService _databaseService;
  late final Future<Map<String, dynamic>?> _verilerFuture;

  @override
  void initState() {
    super.initState();
    _databaseService = DatabaseService(siteKey: widget.siteKey);
    _verilerFuture = _databaseService.getTumSiteBilgileri();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 171, 255, 171),
        centerTitle: true,
        title: Text('${widget.siteAdi} - Bilgileri'),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _verilerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Hata: ${snapshot.error}'));
          }

          final veriler = snapshot.data;

          if (veriler == null) {
            return const Center(child: Text('Veri bulunamadı'));
          }

          // EKLENDİ: Listenin etrafına boşluk ekleyerek daha ferah bir görünüm sağlandı.
          return Padding(
            padding: const EdgeInsets.all(12.0),
            child: GridView.count(
              crossAxisCount: 1,
              mainAxisSpacing: 12, // Kartlar arası boşluk biraz artırıldı
              childAspectRatio: 4 / 1, // Kartların en-boy oranı ayarlandı
              children: <Widget>[
                // DEĞİŞTİ: Tüm kartlara etiketler ve uygun ikonlar eklendi.
                _MenuKarti(
                  baslik: 'Site Adı: ${widget.siteAdi}',
                  icon: Icons.apartment, // Daha uygun bir ikon
                ),
                _MenuKarti(
                  baslik: 'Bina ID: ${widget.siteKey}',
                  icon: Icons.vpn_key, // ID için en uygun ikon
                ),
                _MenuKarti(
                  baslik: 'İl: ${veriler['il'] ?? 'Bilinmiyor'}',
                  icon: Icons.location_on,
                ),
                _MenuKarti(
                  baslik: 'İlçe: ${veriler['ilce'] ?? 'Bilinmiyor'}',
                  icon: Icons.map, // İlçe için daha uygun bir ikon
                ),
                _MenuKarti(
                  baslik: 'Adres: ${veriler['adres'] ?? 'Bilinmiyor'}',
                  icon: Icons.home, // Adres için en uygun ikon
                ),
                _MenuKarti(
                  baslik:
                      'Isınma Türü: ${veriler['isinmaTuru'] ?? 'Bilinmiyor'}',
                  icon: Icons.whatshot, // Isınma için en uygun ikon
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MenuKarti extends StatelessWidget {
  const _MenuKarti({required this.baslik, required this.icon});

  final String baslik;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // DEĞİŞTİ: Kart tasarımı daha modern ve standart olan ListTile ile güncellendi.
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 5,
      child: Center(
        child: ListTile(
          leading: Icon(icon, size: 40, color: Colors.green.shade700),
          title: Text(
            baslik,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

class DatabaseService {
  DatabaseService({required this.siteKey});

  final String siteKey;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  Future<Map<String, dynamic>?> getTumSiteBilgileri() async {
    final DatabaseReference siteRef = _dbRef.child('siteler').child(siteKey);

    final DatabaseEvent event = await siteRef.once();

    final dataSnapshot = event.snapshot;

    if (dataSnapshot.value != null) {
      // Gelen verinin Map olduğunu varsayarak güvenli bir şekilde cast ediyoruz.
      final Map<String, dynamic> siteData = Map<String, dynamic>.from(
        dataSnapshot.value as Map,
      );
      return siteData;
    } else {
      return null;
    }
  }
}
