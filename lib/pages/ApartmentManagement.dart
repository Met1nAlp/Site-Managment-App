import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:yonetim/services/DatabaseService.dart';

class ApartmentManagment extends StatefulWidget {
  final String siteKey;
  final String siteAdi;

  const ApartmentManagment({
    super.key,
    required this.siteKey,
    required this.siteAdi,
  });

  @override
  State<ApartmentManagment> createState() => _ApartmentManagmentState();
}

class _ApartmentManagmentState extends State<ApartmentManagment> {
  final DatabaseService _databaseService = DatabaseService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Filtreleme için seçili blok
  String? _selectedBlok;
  Set<String> _availableBloks = {};

  // Form denetleyicileri
  late final TextEditingController _blokController;
  late final TextEditingController _daireNoController;
  late final TextEditingController _katNoController;
  late final TextEditingController _alanController;
  late final TextEditingController _netAlanController;
  late final TextEditingController _aciklamaController;
  late final TextEditingController _sahibiController;
  late final TextEditingController _kiraciController;

  @override
  void initState() {
    super.initState();
    _blokController = TextEditingController();
    _daireNoController = TextEditingController();
    _katNoController = TextEditingController();
    _alanController = TextEditingController();
    _netAlanController = TextEditingController();
    _aciklamaController = TextEditingController();
    _sahibiController = TextEditingController();
    _kiraciController = TextEditingController();
  }

  @override
  void dispose() {
    _blokController.dispose();
    _daireNoController.dispose();
    _katNoController.dispose();
    _alanController.dispose();
    _netAlanController.dispose();
    _aciklamaController.dispose();
    _sahibiController.dispose();
    _kiraciController.dispose();
    super.dispose();
  }

  void _clearControllers() {
    _blokController.clear();
    _daireNoController.clear();
    _katNoController.clear();
    _alanController.clear();
    _netAlanController.clear();
    _aciklamaController.clear();
    _sahibiController.clear();
    _kiraciController.clear();
  }

  void _showDaireDialog({Map<dynamic, dynamic>? daire}) {
    if (daire != null) {
      _blokController.text = daire['blok'] ?? '';
      _daireNoController.text = daire['daireNo'] ?? '';
      _katNoController.text = daire['katNo'] ?? '';
      _alanController.text = daire['alan'] ?? '';
      _netAlanController.text = daire['netAlan'] ?? '';
      _aciklamaController.text = daire['aciklama'] ?? '';
      _sahibiController.text = daire['sahibi'] ?? '';
      _kiraciController.text = daire['kiraci'] ?? '';
    }

    showDialog(
      context: context,
      builder: (alertDialogContext) {
        return AlertDialog(
          title: Text(
            daire == null ? "Yeni Daire Ekle" : "Daire Bilgilerini Düzenle",
          ),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _blokController,
                    decoration: const InputDecoration(
                      labelText: "Blok Bilgisi (örn: A Blok)",
                    ),
                  ),
                  TextFormField(
                    controller: _daireNoController,
                    decoration: const InputDecoration(
                      labelText: "Daire Numarası",
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? "Daire No zorunludur"
                        : null,
                  ),
                  TextFormField(
                    controller: _katNoController,
                    decoration: const InputDecoration(
                      labelText: "Kat Numarası",
                    ),
                  ),
                  TextFormField(
                    controller: _alanController,
                    decoration: const InputDecoration(labelText: "Alan (m²)"),
                  ),
                  TextFormField(
                    controller: _netAlanController,
                    decoration: const InputDecoration(
                      labelText: "NetAlan (m²)",
                    ),
                  ),
                  TextFormField(
                    controller: _aciklamaController,
                    decoration: const InputDecoration(labelText: "Açıklama"),
                  ),
                  TextFormField(
                    controller: _sahibiController,
                    decoration: const InputDecoration(
                      labelText: "Daire Sahibi",
                    ),
                  ),
                  TextFormField(
                    controller: _kiraciController,
                    decoration: const InputDecoration(
                      labelText: "Kiracı (varsa)",
                    ),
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
                  final daireData = {
                    'blok': _blokController.text.trim(),
                    'daireNo': _daireNoController.text.trim(),
                    'katNo': _katNoController.text.trim(),
                    'alan': _alanController.text.trim(),
                    'netAlan': _netAlanController.text.trim(),
                    'aciklama': _aciklamaController.text.trim(),
                    'sahibi': _sahibiController.text.trim(),
                    'kiraci': _kiraciController.text.trim(),
                  };

                  Navigator.pop(alertDialogContext);

                  bool basarili = false;
                  String islemTipi = "";

                  if (daire == null) {
                    basarili = await _databaseService.daireEkle(
                      widget.siteKey,
                      daireData,
                    );
                    islemTipi = "eklendi";
                  } else {
                    basarili = await _databaseService.daireGuncelle(
                      widget.siteKey,
                      daire['key'],
                      daireData,
                    );
                    islemTipi = "güncellendi";
                  }

                  _clearControllers();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        basarili
                            ? "Daire başarıyla $islemTipi."
                            : "Hata: İşlem başarısız oldu.",
                      ),
                      backgroundColor: basarili ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: Text(daire == null ? "Ekle" : "Kaydet"),
            ),
          ],
        );
      },
    );
  }

  void _showDaireSilConfirmDialog(String daireKey, String daireNo) {
    showDialog(
      context: context,
      builder: (alertDialogContext) {
        return AlertDialog(
          title: const Text("Silmeyi Onayla"),
          content: Text(
            "'$daireNo' numaralı daireyi kalıcı olarak silmek istediğinize emin misiniz?",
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
                await _databaseService.daireSil(widget.siteKey, daireKey);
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
        title: Text('${widget.siteAdi} - Daire Yönetimi'),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.grey[200],
            child: Row(
              children: [
                const Text(
                  'Blok Filtrele: ',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedBlok,
                    hint: const Text('Tüm Bloklar'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Tüm Bloklar'),
                      ),
                      ..._availableBloks.map((blok) {
                        return DropdownMenuItem<String>(
                          value: blok,
                          child: Text(
                            blok.isEmpty ? 'Blok Belirtilmemiş' : blok,
                          ),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedBlok = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: _databaseService.getDairelerStream(widget.siteKey),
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
                    snapshot.data?.snapshot.value == null) {
                  return const Center(
                    child: Text(
                      "Bu sitede henüz daire bulunmuyor.\nSağ alttaki '+' butonu ile ekleyebilirsiniz.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                final dairelerMap =
                    snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
                final dairelerList = dairelerMap.entries.map((e) {
                  return {"key": e.key, ...e.value as Map<dynamic, dynamic>};
                }).toList();

                _availableBloks = dairelerList
                    .map((d) => (d['blok'] as String?) ?? '')
                    .toSet();

                final filteredDaireler = _selectedBlok == null
                    ? dairelerList
                    : dairelerList.where((d) {
                        final blok = (d['blok'] as String?) ?? '';
                        return blok == _selectedBlok;
                      }).toList();

                filteredDaireler.sort((a, b) {
                  int daireNoA =
                      int.tryParse(a['daireNo'] as String? ?? '0') ?? 0;
                  int daireNoB =
                      int.tryParse(b['daireNo'] as String? ?? '0') ?? 0;
                  return daireNoA.compareTo(daireNoB);
                });

                if (filteredDaireler.isEmpty) {
                  return const Center(
                    child: Text(
                      "Bu blokta daire bulunmuyor.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: filteredDaireler.length,
                  itemBuilder: (context, index) {
                    final daire = filteredDaireler[index];
                    final daireKey = daire['key'] as String;
                    final daireNo = daire['daireNo'] as String? ?? 'N/A';

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ExpansionTile(
                        leading: CircleAvatar(child: Text(daireNo)),
                        title: Text(
                          "Blok: ${daire['blok']} - Daire No: $daireNo",
                        ),
                        subtitle: Text(
                          "Kat: ${daire['katNo'] ?? 'Belirtilmemiş'}",
                        ),
                        children: <Widget>[
                          _buildDetailRow(
                            Icons.square_foot,
                            "Alan",
                            "${daire['alan']} m²",
                          ),
                          _buildDetailRow(
                            Icons.square_foot,
                            "Net Alan",
                            "${daire['netAlan']} m²",
                          ),
                          _buildDetailRow(
                            Icons.person,
                            "Daire Sahibi",
                            daire['sahibi'],
                          ),
                          _buildDetailRow(
                            Icons.people_alt,
                            "Kiracı",
                            daire['kiraci'],
                          ),
                          _buildDetailRow(
                            Icons.info_outline,
                            "Açıklama",
                            daire['aciklama'],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 4.0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  icon: const Icon(Icons.edit, size: 20),
                                  label: const Text("Düzenle"),
                                  onPressed: () =>
                                      _showDaireDialog(daire: daire),
                                ),
                                const SizedBox(width: 8),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                  icon: const Icon(Icons.delete, size: 20),
                                  label: const Text("Sil"),
                                  onPressed: () => _showDaireSilConfirmDialog(
                                    daireKey,
                                    daireNo,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
          _showDaireDialog();
        },
        tooltip: 'Yeni Daire Ekle',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String? value) {
    if (value == null || value.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return ListTile(
      leading: Icon(icon, color: Colors.green),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value),
    );
  }
}
