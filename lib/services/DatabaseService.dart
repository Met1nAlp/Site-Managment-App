import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  // SİTE YÖNETİMİ
  Future<bool> siteEkle(Map<String, dynamic> siteVerisi) async {
    try {
      DatabaseReference yeniSiteRef = _dbRef.child('siteler').push();
      final veriPaketi = Map<String, Object>.from(siteVerisi);
      veriPaketi['eklenmeTarihi'] = ServerValue.timestamp;
      await yeniSiteRef.set(veriPaketi);
      return true;
    } catch (e) {
      print("DATABASE HATA (siteEkle): $e");
      return false;
    }
  }

  Future<bool> siteSil(String siteKey) async {
    try {
      await _dbRef.child('siteler').child(siteKey).remove();
      return true;
    } catch (e) {
      print("DATABASE HATA (siteSil): $e");
      return false;
    }
  }

  // DAİRE YÖNETİMİ
  Future<bool> daireEkle(
    String siteKey,
    Map<String, dynamic> daireVerisi,
  ) async {
    try {
      DatabaseReference yeniDaireRef = _dbRef
          .child('siteler')
          .child(siteKey)
          .child('daireler')
          .push();
      await yeniDaireRef.set(daireVerisi);
      return true;
    } catch (e) {
      print("DATABASE HATA (daireEkle): $e");
      return false;
    }
  }

  Future<bool> daireSil(String siteKey, String daireKey) async {
    try {
      await _dbRef
          .child('siteler')
          .child(siteKey)
          .child('daireler')
          .child(daireKey)
          .remove();
      return true;
    } catch (e) {
      print("DATABASE HATA (daireSil): $e");
      return false;
    }
  }

  Future<bool> daireGuncelle(
    String siteKey,
    String daireKey,
    Map<String, dynamic> guncelVeri,
  ) async {
    try {
      await _dbRef
          .child('siteler')
          .child(siteKey)
          .child('daireler')
          .child(daireKey)
          .update(guncelVeri);
      return true;
    } catch (e) {
      print("DATABASE HATA (daireGuncelle): $e");
      return false;
    }
  }

  Stream<DatabaseEvent> getDairelerStream(String siteKey) {
    return _dbRef.child('siteler').child(siteKey).child('daireler').onValue;
  }

  // GİDER YÖNETİMİ
  Future<bool> giderEkle(
    String siteKey,
    Map<String, dynamic> giderVerisi,
  ) async {
    try {
      DatabaseReference yeniGiderRef = _dbRef
          .child('siteler')
          .child(siteKey)
          .child('giderler')
          .push();
      await yeniGiderRef.set(giderVerisi);
      return true;
    } catch (e) {
      print("DATABASE HATA (giderEkle): $e");
      return false;
    }
  }

  Future<bool> giderGuncelle(
    String siteKey,
    String giderKey,
    Map<String, dynamic> guncelVeri,
  ) async {
    try {
      await _dbRef
          .child('siteler')
          .child(siteKey)
          .child('giderler')
          .child(giderKey)
          .update(guncelVeri);
      return true;
    } catch (e) {
      print("DATABASE HATA (giderGuncelle): $e");
      return false;
    }
  }

  Future<bool> giderSil(String siteKey, String giderKey) async {
    try {
      await _dbRef
          .child('siteler')
          .child(siteKey)
          .child('giderler')
          .child(giderKey)
          .remove();
      return true;
    } catch (e) {
      print("DATABASE HATA (giderSil): $e");
      return false;
    }
  }

  Stream<DatabaseEvent> getGiderlerStream(String siteKey) {
    return _dbRef.child('siteler').child(siteKey).child('giderler').onValue;
  }

  // AİDAT YÖNETİMİ
  Future<bool> aidatEkle(
    String siteKey,
    Map<String, dynamic> aidatVerisi,
  ) async {
    try {
      DatabaseReference yeniAidatRef = _dbRef
          .child('siteler')
          .child(siteKey)
          .child('aidatlar')
          .push();

      final veriPaketi = Map<String, Object>.from(aidatVerisi);
      veriPaketi['olusturmaTarihi'] = ServerValue.timestamp;

      await yeniAidatRef.set(veriPaketi);
      return true;
    } catch (e) {
      print("DATABASE HATA (aidatEkle): $e");
      return false;
    }
  }

  Future<bool> aidatGuncelle(
    String siteKey,
    String aidatKey,
    Map<String, dynamic> guncelVeri,
  ) async {
    try {
      await _dbRef
          .child('siteler')
          .child(siteKey)
          .child('aidatlar')
          .child(aidatKey)
          .update(guncelVeri);
      return true;
    } catch (e) {
      print("DATABASE HATA (aidatGuncelle): $e");
      return false;
    }
  }

  Future<bool> aidatSil(String siteKey, String aidatKey) async {
    try {
      await _dbRef
          .child('siteler')
          .child(siteKey)
          .child('aidatlar')
          .child(aidatKey)
          .remove();
      return true;
    } catch (e) {
      print("DATABASE HATA (aidatSil): $e");
      return false;
    }
  }

  Future<bool> aidatOdemeDurumuGuncelle(
    String siteKey,
    String aidatKey,
    String daireKey,
    bool odendi,
  ) async {
    try {
      await _dbRef
          .child('siteler')
          .child(siteKey)
          .child('aidatlar')
          .child(aidatKey)
          .child('odemeler')
          .child(daireKey)
          .set({
            'odendi': odendi,
            'odemeTarihi': odendi ? ServerValue.timestamp : null,
          });
      return true;
    } catch (e) {
      print("DATABASE HATA (aidatOdemeDurumuGuncelle): $e");
      return false;
    }
  }

  Stream<DatabaseEvent> getAidatlarStream(String siteKey) {
    return _dbRef.child('siteler').child(siteKey).child('aidatlar').onValue;
  }

  Stream<DatabaseEvent> getSitelerStream() {
    return _dbRef.child('siteler').onValue;
  }
}
