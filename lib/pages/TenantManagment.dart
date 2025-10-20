import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:yonetim/services/DatabaseService.dart';

class TenantManagment extends StatefulWidget {
  const TenantManagment({
    super.key,
    required this.siteKey,
    required this.siteAdi,
  });

  final String siteKey;
  final String siteAdi;

  @override
  State<TenantManagment> createState() => _TenantManagmentState();
}

class _TenantManagmentState extends State<TenantManagment> {
  final DatabaseService _databaseService = DatabaseService();

  String _selectedFilter = 'tumunu';
  String? _selectedBlok;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 171, 255, 171),
        centerTitle: true,
        title: Text('${widget.siteAdi} - Sakin Yönetimi'),
      ),
      body: StreamBuilder<DatabaseEvent>(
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
          if (!snapshot.hasData || snapshot.data?.snapshot.value == null) {
            return const Center(
              child: Text(
                "Bu sitede henüz daire bulunmuyor.\nÖnce Daire Yönetimi ekranından daire ekleyin.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final dairelerMap =
              snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
          final tumDaireler = dairelerMap.entries.map((e) {
            return {"key": e.key, ...e.value as Map<dynamic, dynamic>};
          }).toList();

          final Set<String> availableBloks = tumDaireler
              .map((d) => (d['blok'] as String?) ?? '')
              .toSet();

          List<Map<dynamic, dynamic>> filtrelenmisDaireler = tumDaireler;

          if (_selectedFilter == 'ev_sahibi') {
            filtrelenmisDaireler = filtrelenmisDaireler.where((d) {
              final kiraci = (d['kiraci'] as String?) ?? '';
              return kiraci.trim().isEmpty;
            }).toList();
          } else if (_selectedFilter == 'kiraci') {
            filtrelenmisDaireler = filtrelenmisDaireler.where((d) {
              final kiraci = (d['kiraci'] as String?) ?? '';
              return kiraci.trim().isNotEmpty;
            }).toList();
          }

          if (_selectedBlok != null) {
            filtrelenmisDaireler = filtrelenmisDaireler.where((d) {
              final blok = (d['blok'] as String?) ?? '';
              return blok == _selectedBlok;
            }).toList();
          }

          final int toplamDaire = filtrelenmisDaireler.length;
          final int evSahibiSayisi = filtrelenmisDaireler
              .where((d) => ((d['kiraci'] as String?) ?? '').trim().isEmpty)
              .length;
          final int kiraciSayisi = toplamDaire - evSahibiSayisi;

          return Column(
            children: [
              _buildFilterAndStatsSection(
                availableBloks,
                toplamDaire,
                evSahibiSayisi,
                kiraciSayisi,
              ),
              Expanded(
                child: filtrelenmisDaireler.isEmpty
                    ? const Center(
                        child: Text("Seçili filtreye uygun daire bulunamadı."),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        itemCount: filtrelenmisDaireler.length,
                        itemBuilder: (context, index) {
                          final daire = filtrelenmisDaireler[index];
                          return _buildDaireKarti(daire);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterAndStatsSection(
    Set<String> availableBloks,
    int toplam,
    int sahip,
    int kiraci,
  ) {
    return Material(
      elevation: 2,
      child: Container(
        padding: const EdgeInsets.all(12.0),
        color: Colors.white,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatCard(
                  icon: Icons.home,
                  label: 'Toplam',
                  value: toplam.toString(),
                  color: Colors.blue,
                ),
                _StatCard(
                  icon: Icons.person,
                  label: 'Boş',
                  value: sahip.toString(),
                  color: Colors.green,
                ),
                _StatCard(
                  icon: Icons.people_alt,
                  label: 'Kiralandı',
                  value: kiraci.toString(),
                  color: Colors.orange,
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'tumunu', label: Text('Tümü')),
                      ButtonSegment(value: 'ev_sahibi', label: Text('Boş')),
                      ButtonSegment(value: 'kiraci', label: Text('Kiralandı')),
                    ],
                    selected: {_selectedFilter},
                    onSelectionChanged: (newSelection) =>
                        setState(() => _selectedFilter = newSelection.first),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    value: _selectedBlok,
                    isExpanded: true,
                    decoration: InputDecoration(
                      hintText: 'Blok Seç',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Tüm Bloklar'),
                      ),
                      ...availableBloks
                          .map(
                            (blok) => DropdownMenuItem<String>(
                              value: blok,
                              child: Text(blok.isEmpty ? 'Blok Yok' : blok),
                            ),
                          )
                          .toList(),
                    ],
                    onChanged: (value) => setState(() => _selectedBlok = value),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDaireKarti(Map<dynamic, dynamic> daire) {
    final daireNo = daire['daireNo'] as String? ?? 'N/A';
    final blok = daire['blok'] as String? ?? '';
    final sahibi = daire['sahibi'] as String? ?? 'Belirtilmemiş';
    final kiraci = (daire['kiraci'] as String?) ?? '';
    final isKiraci = kiraci.trim().isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: isKiraci
                      ? Colors.orange.shade100
                      : Colors.green.shade100,
                  child: Icon(
                    isKiraci ? Icons.people_alt : Icons.person,
                    color: isKiraci
                        ? Colors.orange.shade800
                        : Colors.green.shade800,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "${blok.isNotEmpty ? '$blok - ' : ''}Daire $daireNo",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(isKiraci ? 'Kiralandı' : 'Boş'),
                  backgroundColor: isKiraci ? Colors.orange : Colors.green,
                  labelStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
              ],
            ),
            const Divider(height: 20),
            _buildInfoRow(Icons.person_outline, "Ev Sahibi", sahibi),
            if (isKiraci)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: _buildInfoRow(Icons.people_outline, "Kiracı", kiraci),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text("$label: ", style: TextStyle(color: Colors.grey.shade700)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
      ],
    );
  }
}
