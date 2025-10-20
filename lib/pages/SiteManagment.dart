import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yonetim/pages/ApartmentManagement.dart';
import 'package:yonetim/pages/DuesManagment.dart';
import 'package:yonetim/pages/ExpensesManagment.dart';
import 'package:yonetim/pages/SiteInfo.dart';
import 'package:yonetim/pages/SiteListPages.dart';
import 'package:yonetim/pages/TenantManagment.dart';

class SiteManagment extends StatelessWidget {
  const SiteManagment({
    super.key,
    required this.siteKey,
    required this.siteAdi,
  });

  final String siteKey;
  final String siteAdi;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 171, 255, 171),
        centerTitle: true,
        title: Text('$siteAdi - Yönetimi'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: <Widget>[
            _MenuKarti(
              title: 'Daire Yönetimi',
              icon: Icons.home,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ApartmentManagment(siteAdi: siteAdi, siteKey: siteKey),
                  ),
                );
              },
            ),
            _MenuKarti(
              title: 'Kiracı/Mal Yönetimi',
              icon: Icons.people,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        TenantManagment(siteAdi: siteAdi, siteKey: siteKey),
                  ),
                );
              },
            ),
            _MenuKarti(
              title: 'Aidat Yönetimi',
              icon: Icons.account_balance_wallet,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        DuesManagment(siteKey: siteKey, siteAdi: siteAdi),
                  ),
                );
              },
            ),
            _MenuKarti(
              title: 'Site Giderleri',
              icon: Icons.receipt_long,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ExpensesManagment(siteAdi: siteAdi, siteKey: siteKey),
                  ),
                );
              },
            ),
            _MenuKarti(
              title: 'Site Bilgileri',
              icon: Icons.info,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        SiteInfo(siteAdi: siteAdi, siteKey: siteKey),
                  ),
                );
              },
            ),

            _MenuKarti(
              title: 'Çıkış Yap',
              icon: Icons.exit_to_app,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Çıkış'),
                    content: const Text(
                      'Çıkış yapmak istediğinize emin misiniz?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('İptal'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SiteListPages(),
                            ),
                          );
                        },
                        child: const Text('Çıkış'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuKarti extends StatelessWidget {
  const _MenuKarti({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 50, color: Colors.green),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}
