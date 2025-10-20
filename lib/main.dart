import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:yonetim/firebase_options.dart';
import 'package:yonetim/pages/SiteListPages.dart';
import 'package:yonetim/services/DatabaseService.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const Yonetim());
}

class Yonetim extends StatelessWidget {
  const Yonetim({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Montserrat'),
      home: const AnaEkran(),
    );
  }
}

class AnaEkran extends StatefulWidget {
  const AnaEkran({super.key});

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  final DatabaseService _databaseService = DatabaseService();

  late final TextEditingController _siteAdiController;
  late final TextEditingController _ilController;
  late final TextEditingController _ilceController;
  late final TextEditingController _adresController;
  late final TextEditingController _isinmaTuruController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _siteAdiController = TextEditingController();
    _ilController = TextEditingController();
    _ilceController = TextEditingController();
    _adresController = TextEditingController();
    _isinmaTuruController = TextEditingController();
  }

  @override
  void dispose() {
    _siteAdiController.dispose();
    _ilController.dispose();
    _ilceController.dispose();
    _adresController.dispose();
    _isinmaTuruController.dispose();
    super.dispose();
  }

  void _clearControllers() {
    _siteAdiController.clear();
    _ilController.clear();
    _ilceController.clear();
    _adresController.clear();
    _isinmaTuruController.clear();
  }

  void _showSiteEkleDialog() {
    showDialog(
      context: context,
      builder: (alertDialogContext) {
        return AlertDialog(
          title: const Text("Yeni Site Ekle"),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _siteAdiController,
                    decoration: const InputDecoration(labelText: "Site Adı"),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? "Site adı boş olamaz!"
                        : null,
                  ),
                  TextFormField(
                    controller: _ilController,
                    decoration: const InputDecoration(labelText: "Sitenin İli"),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? "İl bilgisi boş olamaz!"
                        : null,
                  ),
                  TextFormField(
                    controller: _ilceController,
                    decoration: const InputDecoration(
                      labelText: "Sitenin İlçesi",
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? "İlçe bilgisi boş olamaz!"
                        : null,
                  ),
                  TextFormField(
                    controller: _adresController,
                    decoration: const InputDecoration(
                      labelText: "Sitenin Adresi",
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? "Adres bilgisi boş olamaz!"
                        : null,
                  ),
                  TextFormField(
                    controller: _isinmaTuruController,
                    decoration: const InputDecoration(
                      labelText: "Sitenin Isınma Türü",
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? "Isınma türü boş olamaz!"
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
                  final siteData = {
                    'siteAdi': _siteAdiController.text.trim(),
                    'il': _ilController.text.trim(),
                    'ilce': _ilceController.text.trim(),
                    'adres': _adresController.text.trim(),
                    'isinmaTuru': _isinmaTuruController.text.trim(),
                  };

                  Navigator.pop(alertDialogContext); // Diyaloğu hemen kapat

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Site ekleniyor...")),
                  );

                  bool basarili = await _databaseService.siteEkle(siteData);
                  _clearControllers();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        basarili
                            ? "✅ Site başarıyla eklendi!"
                            : "❌ Hata! Site eklenemedi.",
                      ),
                      backgroundColor: basarili ? Colors.green : Colors.red,
                    ),
                  );
                }
              },
              child: const Text("Ekle"),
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
        title: const Text("Site Yönetim Paneli"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.visibility),
                label: const Text("Siteleri Görüntüle"),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SiteListPages(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text("Site Ekle"),
                onPressed: _showSiteEkleDialog,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
