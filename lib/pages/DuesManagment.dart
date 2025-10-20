import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:yonetim/services/DatabaseService.dart';

class DuesManagment extends StatefulWidget {
  const DuesManagment({
    super.key,
    required this.siteKey,
    required this.siteAdi,
  });

  final String siteKey;
  final String siteAdi;

  @override
  State<DuesManagment> createState() => _DuesManagmentState();
}

class _DuesManagmentState extends State<DuesManagment> {
  final DatabaseService _databaseService = DatabaseService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _ayController;
  late final TextEditingController _yilController;
  late final TextEditingController _tutarController;
  late final TextEditingController _aciklamaController;

  @override
  void initState() {
    super.initState();
    _ayController = TextEditingController();
    _yilController = TextEditingController();
    _tutarController = TextEditingController();
    _aciklamaController = TextEditingController();
  }

  @override
  void dispose() {
    _ayController.dispose();
    _yilController.dispose();
    _tutarController.dispose();
    _aciklamaController.dispose();
    super.dispose();
  }

  void _clearControllers() {
    _ayController.clear();
    _yilController.clear();
    _tutarController.clear();
    _aciklamaController.clear();
  }

  // Aidat Ekleme/Düzenleme Diyaloğu
  void _showAidatDialog({Map<dynamic, dynamic>? aidat}) {
    if (aidat != null) {
      _ayController.text = aidat['ay'] ?? '';
      _yilController.text = aidat['yil'] ?? '';
      _tutarController.text = aidat['tutar'] ?? '';
      _aciklamaController.text = aidat['aciklama'] ?? '';
    }

    showDialog(
      context: context,
      builder: (alertDialogContext) {
        return AlertDialog(
          title: Text(
            aidat == null ? "Yeni Aidat Dönemi Ekle" : "Aidat Dönemini Düzenle",
          ),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _ayController,
                    decoration: const InputDecoration(
                      labelText: "Ay (örn: Mart)",
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? "Ay bilgisi zorunludur"
                        : null,
                  ),
                  TextFormField(
                    controller: _yilController,
                    decoration: const InputDecoration(
                      labelText: "Yıl (örn: 2025)",
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? "Yıl bilgisi zorunludur"
                        : null,
                  ),
                  TextFormField(
                    controller: _tutarController,
                    decoration: const InputDecoration(labelText: "Tutar (₺)"),
                    keyboardType: TextInputType.number,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? "Tutar zorunludur"
                        : null,
                  ),
                  TextFormField(
                    controller: _aciklamaController,
                    decoration: const InputDecoration(
                      labelText: "Açıklama (opsiyonel)",
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _clearControllers();
                Navigator.pop(alertDialogContext);
              },
              child: const Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState?.validate() ?? false) {
                  final aidatData = {
                    'ay': _ayController.text.trim(),
                    'yil': _yilController.text.trim(),
                    'tutar': _tutarController.text.trim(),
                    'aciklama': _aciklamaController.text.trim(),
                  };

                  Navigator.pop(alertDialogContext);

                  bool basarili = false;
                  if (aidat == null) {
                    basarili = await _databaseService.aidatEkle(
                      widget.siteKey,
                      aidatData,
                    );
                  } else {
                    basarili = await _databaseService.aidatGuncelle(
                      widget.siteKey,
                      aidat['key'],
                      aidatData,
                    );
                  }

                  _clearControllers();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        basarili
                            ? "İşlem başarılı."
                            : "Hata: İşlem başarısız oldu.",
                      ),
                      backgroundColor: basarili ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: Text(aidat == null ? "Ekle" : "Kaydet"),
            ),
          ],
        );
      },
    );
  }

  // Aidat Silme Onay Diyaloğu
  void _showAidatSilConfirmDialog(String aidatKey, String aidatAdi) {
    showDialog(
      context: context,
      builder: (alertDialogContext) {
        return AlertDialog(
          title: const Text("Silmeyi Onayla"),
          content: Text(
            "'$aidatAdi' aidat dönemini kalıcı olarak silmek istediğinize emin misiniz?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(alertDialogContext),
              child: const Text("İptal"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(alertDialogContext);
                await _databaseService.aidatSil(widget.siteKey, aidatKey);
              },
              child: const Text("Sil"),
            ),
          ],
        );
      },
    );
  }

  // ÖDEME DURUMU DİYALOĞU (GÜNCELLENDİ)
  void _showAidatDetayDialog(
    String aidatKey,
    Map<dynamic, dynamic> aidat,
    List<Map<dynamic, dynamic>> daireler,
  ) {
    final Map<dynamic, dynamic> odemeler = Map.from(
      aidat['odemeler'] as Map<dynamic, dynamic>? ?? {},
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Text("${aidat['ay']} ${aidat['yil']} - Ödeme Durumu"),
          content: SizedBox(
            width: double.maxFinite,
            child: daireler.isEmpty
                ? const Center(child: Text("Bu sitede henüz daire bulunmuyor."))
                : StatefulBuilder(
                    // ÇÖZÜM: Diyalog içeriğini stateful yapıyoruz
                    builder: (BuildContext context, StateSetter dialogSetState) {
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: daireler.length,
                        itemBuilder: (context, index) {
                          final daire = daireler[index];
                          final daireKey = daire['key'] as String;
                          final odendi = odemeler[daireKey]?['odendi'] ?? false;

                          return Card(
                            elevation: 0.5,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CheckboxListTile(
                              title: Text(
                                "${daire['blok']} - Daire: ${daire['daireNo']}",
                              ),
                              subtitle: Text("Sahibi: ${daire['sahibi']}"),
                              value: odendi,
                              activeColor: Colors.green,
                              controlAffinity: ListTileControlAffinity.trailing,
                              onChanged: (bool? value) async {
                                if (value != null) {
                                  // 1. Önce veritabanını güncelle
                                  await _databaseService
                                      .aidatOdemeDurumuGuncelle(
                                        widget.siteKey,
                                        aidatKey,
                                        daireKey,
                                        value,
                                      );

                                  // 2. Sonra anında geri bildirim için yerel durumu ve arayüzü güncelle
                                  dialogSetState(() {
                                    if (value) {
                                      odemeler[daireKey] = {'odendi': true};
                                    } else {
                                      odemeler.remove(daireKey);
                                    }
                                  });
                                }
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Kapat"),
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
        backgroundColor: const Color.fromARGB(255, 171, 255, 171),
        centerTitle: true,
        title: Text('${widget.siteAdi} - Aidat Yönetimi'),
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _databaseService.getAidatlarStream(widget.siteKey),
        builder: (context, aidatSnapshot) {
          if (aidatSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (aidatSnapshot.hasError ||
              !aidatSnapshot.hasData ||
              aidatSnapshot.data!.snapshot.value == null) {
            return const Center(child: Text("Henüz aidat dönemi eklenmemiş."));
          }

          final aidatlarMap =
              aidatSnapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          final aidatlarListesi = aidatlarMap.entries
              .map((e) => {'key': e.key, ...e.value as Map<dynamic, dynamic>})
              .toList();
          aidatlarListesi.sort(
            (a, b) => (int.tryParse(b['yil'] ?? '0') ?? 0).compareTo(
              int.tryParse(a['yil'] ?? '0') ?? 0,
            ),
          );

          return StreamBuilder<DatabaseEvent>(
            stream: _databaseService.getDairelerStream(widget.siteKey),
            builder: (context, daireSnapshot) {
              List<Map<dynamic, dynamic>> daireler = [];
              if (daireSnapshot.hasData &&
                  daireSnapshot.data!.snapshot.value != null) {
                final dairelerMap =
                    daireSnapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                daireler = dairelerMap.entries
                    .map(
                      (e) => {
                        "key": e.key,
                        ...e.value as Map<dynamic, dynamic>,
                      },
                    )
                    .toList();
                daireler.sort(
                  (a, b) => (int.tryParse(a['daireNo'] as String? ?? '0') ?? 0)
                      .compareTo(
                        int.tryParse(b['daireNo'] as String? ?? '0') ?? 0,
                      ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: aidatlarListesi.length,
                itemBuilder: (context, index) {
                  final aidat = aidatlarListesi[index];
                  return _buildAidatKarti(aidat, daireler);
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _clearControllers();
          _showAidatDialog();
        },
        tooltip: 'Yeni Aidat Dönemi Ekle',
        child: const Icon(Icons.add),
      ),
    );
  }

  // ARAYÜZ İYİLEŞTİRMESİ: Ana liste elemanı için yardımcı widget
  Widget _buildAidatKarti(
    Map<dynamic, dynamic> aidat,
    List<Map<dynamic, dynamic>> daireler,
  ) {
    final aidatKey = aidat['key'] as String;
    final ay = aidat['ay'] as String? ?? 'Bilinmeyen Ay';
    final yil = aidat['yil'] as String? ?? '';
    final odemeler = aidat['odemeler'] as Map<dynamic, dynamic>? ?? {};
    final int toplamDaire = daireler.length;
    final int odenenSayisi = odemeler.values
        .where((o) => o['odendi'] == true)
        .length;
    final double odemeOrani = toplamDaire > 0
        ? odenenSayisi / toplamDaire
        : 0.0;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: InkWell(
        onTap: () => _showAidatDetayDialog(aidatKey, aidat, daireler),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$ay $yil",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tutar: ${aidat['tutar']} ₺',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'duzenle')
                        _showAidatDialog(aidat: aidat);
                      else if (value == 'sil')
                        _showAidatSilConfirmDialog(aidatKey, "$ay $yil");
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'duzenle',
                        child: Text('Düzenle'),
                      ),
                      const PopupMenuItem(
                        value: 'sil',
                        child: Text('Sil', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: odemeOrani,
                      backgroundColor: Colors.grey.shade300,
                      color: odemeOrani == 1.0 ? Colors.green : Colors.orange,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$odenenSayisi/$toplamDaire',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
