import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:yonetim/services/DatabaseService.dart';

class ExpensesManagment extends StatefulWidget {
  const ExpensesManagment({
    super.key,
    required this.siteKey,
    required this.siteAdi,
  });

  final String siteKey;
  final String siteAdi;

  @override
  State<ExpensesManagment> createState() => _ExpensesManagmentState();
}

class _ExpensesManagmentState extends State<ExpensesManagment> {
  final DatabaseService _databaseService = DatabaseService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _giderController;
  late final TextEditingController _tarihController;
  late final TextEditingController _tutarController;

  @override
  void initState() {
    super.initState();
    _giderController = TextEditingController();
    _tarihController = TextEditingController();
    _tutarController = TextEditingController();
  }

  @override
  void dispose() {
    _giderController.dispose();
    _tarihController.dispose();
    _tutarController.dispose();
    super.dispose();
  }

  void _clearControllers() {
    _giderController.clear();
    _tarihController.clear();
    _tutarController.clear();
  }

  void _showGiderDialog({Map<dynamic, dynamic>? gider}) {
    if (gider != null) {
      _giderController.text = gider['gider'] ?? '';
      _tarihController.text = gider['tarih'] ?? '';
      _tutarController.text = gider['tutar'] ?? '';
    }

    showDialog(
      context: context,
      builder: (alertDialogContext) {
        return AlertDialog(
          title: Text(
            gider == null ? "Yeni Gider Ekle" : "Gider Bilgilerini Düzenle",
          ),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _giderController,
                    decoration: const InputDecoration(labelText: "Gider Adı"),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? "Gider adı zorunludur"
                        : null,
                  ),
                  TextFormField(
                    controller: _tarihController,
                    decoration: const InputDecoration(
                      labelText: "Tarih (örn: 01.01.2025)",
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? "Tarih zorunludur"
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
                  final giderData = {
                    'gider': _giderController.text.trim(),
                    'tarih': _tarihController.text.trim(),
                    'tutar': _tutarController.text.trim(),
                  };

                  Navigator.pop(alertDialogContext);

                  bool basarili = false;
                  String islemTipi = "";

                  if (gider == null) {
                    basarili = await _databaseService.giderEkle(
                      widget.siteKey,
                      giderData,
                    );
                    islemTipi = "eklendi";
                  } else {
                    basarili = await _databaseService.giderGuncelle(
                      widget.siteKey,
                      gider['key'],
                      giderData,
                    );
                    islemTipi = "güncellendi";
                  }

                  _clearControllers();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        basarili
                            ? "Gider başarıyla $islemTipi."
                            : "Hata: İşlem başarısız oldu.",
                      ),
                      backgroundColor: basarili ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: Text(gider == null ? "Ekle" : "Kaydet"),
            ),
          ],
        );
      },
    );
  }

  void _showGiderSilConfirmDialog(String giderKey, String giderAdi) {
    showDialog(
      context: context,
      builder: (alertDialogContext) {
        return AlertDialog(
          title: const Text("Silmeyi Onayla"),
          content: Text(
            "'$giderAdi' giderini kalıcı olarak silmek istediğinize emin misiniz?",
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
                bool basarili = await _databaseService.giderSil(
                  widget.siteKey,
                  giderKey,
                );

                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      basarili
                          ? "Gider başarıyla silindi."
                          : "Hata: Silme işlemi başarısız oldu.",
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
        backgroundColor: const Color.fromARGB(255, 171, 255, 171),
        centerTitle: true,
        title: Text('${widget.siteAdi} - Gider Yönetimi'),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: _databaseService.getGiderlerStream(widget.siteKey),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Center(
                    child: Text("Veriler yüklenirken bir hata oluştu."),
                  );
                }
                if (!snapshot.hasData ||
                    snapshot.data!.snapshot.value == null) {
                  return const Center(
                    child: Text(
                      "Bu sitede henüz gider bilgileri girilmemiş.\nSağ alttaki '+' butonu ile ekleyebilirsiniz.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                final giderlerMap =
                    snapshot.data!.snapshot.value as Map<dynamic, dynamic>;

                final giderlerListesi = giderlerMap.entries.map((entry) {
                  return {
                    'key': entry.key,
                    ...entry.value as Map<dynamic, dynamic>,
                  };
                }).toList();

                // Tarihe göre sıralama (opsiyonel)
                giderlerListesi.sort((a, b) {
                  return (b['tarih'] ?? '').compareTo(a['tarih'] ?? '');
                });

                return ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: giderlerListesi.length,
                  itemBuilder: (context, index) {
                    final gider = giderlerListesi[index];
                    final giderKey = gider['key'] as String;
                    final giderAdi =
                        gider['gider'] as String? ?? 'Gider adı yok';

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.receipt_long,
                          color: Colors.blueGrey,
                        ),
                        title: Text(giderAdi),
                        subtitle: Text(
                          'Tarih: ${gider['tarih'] ?? 'Tarih yok'}',
                        ),
                        trailing: Text(
                          '${gider['tutar'] ?? 0} ₺',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.red,
                          ),
                        ),
                        onTap: () => _showGiderDialog(gider: gider),
                        onLongPress: () =>
                            _showGiderSilConfirmDialog(giderKey, giderAdi),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _clearControllers();
          _showGiderDialog();
        },
        tooltip: 'Yeni Gider Ekle',
        child: const Icon(Icons.add),
      ),
    );
  }
}
