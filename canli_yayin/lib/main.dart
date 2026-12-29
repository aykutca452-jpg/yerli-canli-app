import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

const String appId = "cea62bdfb2ac4b8381382c81806bbe95";
final String dbUrl = "https://" + "yerli-canli-default-rtdb" + ".europe-west1." + "firebasedatabase" + ".app";
final String tokenApi = "https://" + "yerli-canli-app" + ".onrender" + ".com";

String aktifDil = "TR";

String tr(String key) {
  const sozluk = {
    "TR": {
      "giris_btn": "GİRİŞ YAP / KAYIT OL",
      "sifremi_unuttum": "Şifremi Unuttum?",
      "k_adi": "Kullanıcı Adı",
      "sifre": "Şifre",
      "kesfet": "Keşfet",
      "yayin_ac": "Yayın Aç",
      "akis": "Akış",
      "profil": "Profil",
      "canli_yayin": "Kameralı Canlı Yayın",
      "sesli_oda": "Sesli Oda Başlat",
      "reklam_izle": "Reklam İzle (+100 JTN)",
      "profili_duzenle": "Profili Düzenle",
      "cikis": "Çıkış Yap"
    },
    "EN": {
      "giris_btn": "LOGIN / REGISTER",
      "sifremi_unuttum": "Forgot Password?",
      "k_adi": "Username",
      "sifre": "Password",
      "kesfet": "Discover",
      "yayin_ac": "Go Live",
      "akis": "Feed",
      "profil": "Profile",
      "canli_yayin": "Start Video Live",
      "sesli_oda": "Start Voice Room",
      "reklam_izle": "Watch Ad (+100 Coins)",
      "profili_duzenle": "Edit Profile",
      "cikis": "Log Out"
    },
    "AZ": {
      "giris_btn": "DAXİL OL / QEYDİYYAT",
      "sifremi_unuttum": "Şifrəni Unutdum?",
      "k_adi": "İstifadəçi Adı",
      "sifre": "Şifrə",
      "kesfet": "Kəşf Et",
      "yayin_ac": "Canlı Aç",
      "akis": "Axın",
      "profil": "Profil",
      "canli_yayin": "Kameralı Canlı Yayım",
      "sesli_oda": "Səsli Otaq Başlat",
      "reklam_izle": "Reklam İzlə (+100 JTN)",
      "profili_duzenle": "Profili Redaktə Et",
      "cikis": "Çıxış"
    },
    "DE": {
      "giris_btn": "ANMELDEN / REGISTRIEREN",
      "sifremi_unuttum": "Passwort vergessen?",
      "k_adi": "Benutzername",
      "sifre": "Passwort",
      "kesfet": "Entdecken",
      "yayin_ac": "Live gehen",
      "akis": "Videos",
      "profil": "Profil",
      "canli_yayin": "Video-Live starten",
      "sesli_oda": "Sprachraum starten",
      "reklam_izle": "Werbung ansehen (+100)",
      "profili_duzenle": "Profil bearbeiten",
      "cikis": "Abmelden"
    },
    "RU": {
      "giris_btn": "ВОЙТИ / РЕГИСТРАЦИЯ",
      "sifremi_unuttum": "Забыли пароль?",
      "k_adi": "Имя пользователя",
      "sifre": "Пароль",
      "kesfet": "Обзор",
      "yayin_ac": "Эфир",
      "akis": "Лента",
      "profil": "Профиль",
      "canli_yayin": "Видео прямой эфир",
      "sesli_oda": "Голосовая комната",
      "reklam_izle": "Реклама (+100 монет)",
      "profili_duzenle": "Редактировать профиль",
      "cikis": "Выйти"
    }
  };
  return sozluk[aktifDil]?[key] ?? sozluk["TR"]![key] ?? key;
}

String vipRozet(int j) {
  if (j >= 5000) return "👑 VIP 5";
  if (j >= 2000) return "💎 VIP 4";
  if (j >= 1000) return "🔥 VIP 3";
  if (j >= 300) return "⭐ VIP 2";
  return "✨ VIP 1";
}

Future<void> kullaniciKartiVeDmAc(
  BuildContext context, {
  required String benimAdim,
  required String hedefAd,
  bool yayinciModu = false,
  String odaAdi = "",
  VoidCallback? onOdadanAtildi,
}) async {
  final temizAd = hedefAd.contains("@") ? hedefAd.split("@").last.trim() : hedefAd.trim();
  if (temizAd.isEmpty || temizAd == benimAdim || temizAd.contains(" ")) return;

  final res = await http.get(Uri.parse("$dbUrl/kullanicilar/$temizAd.json"));
  Map<String, dynamic> veri = {};
  if (res.statusCode == 200 && res.body != "null") {
    veri = Map<String, dynamic>.from(jsonDecode(res.body));
  }
  final avatar = (veri["avatarUrl"] ?? "").toString();
  final sehir = (veri["sehir"] ?? "").toString();
  final burc = (veri["burc"] ?? "").toString();
  final hJet = int.tryParse((veri["jeton"] ?? 0).toString()) ?? 0;
  final dmCtrl = TextEditingController();

  if (!context.mounted) return;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF0F172A),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        CircleAvatar(
          radius: 34,
          backgroundColor: Colors.orange,
          backgroundImage: avatar.startsWith("http") ? NetworkImage(avatar) : null,
          child: !avatar.startsWith("http") ? Text(temizAd[0].toUpperCase(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)) : null,
        ),
        const SizedBox(height: 8),
        Text("@$temizAd • ${vipRozet(hJet)}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        if (sehir.isNotEmpty || burc.isNotEmpty)
          Text("$sehir ${burc.isNotEmpty ? "• $burc" : ""}", style: const TextStyle(color: Colors.white60, fontSize: 12)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurpleAccent),
              icon: const Icon(Icons.person_add, color: Colors.white, size: 18),
              label: const Text("Takip Et", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              onPressed: () async {
                await http.put(Uri.parse("$dbUrl/takipler/$benimAdim/$temizAd.json"), body: jsonEncode(true));
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("@$temizAd takip edildi!")));
                }
              },
            ),
          ),
          if (yayinciModu && odaAdi.isNotEmpty) ...[
            const SizedBox(width: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800]),
              icon: const Icon(Icons.volume_off, color: Colors.white, size: 18),
              label: const Text("Sustur", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              onPressed: () async {
                await http.put(Uri.parse("$dbUrl/oda_sustur/$odaAdi/$temizAd.json"), body: jsonEncode(true));
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("@$temizAd odada susturuldu.")));
                }
              },
            ),
            const SizedBox(width: 6),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              icon: const Icon(Icons.block, color: Colors.white, size: 18),
              label: const Text("At", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              onPressed: () async {
                await http.put(Uri.parse("$dbUrl/oda_yasak/$odaAdi/$temizAd.json"), body: jsonEncode(true));
                if (ctx.mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("@$temizAd odadan çıkarıldı.")));
                }
                if (onOdadanAtildi != null) onOdadanAtildi();
              },
            ),
          ],
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: TextField(
              controller: dmCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "@$temizAd kişisine özel mesaj (DM)...",
                hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                filled: true,
                fillColor: const Color(0xFF1E293B),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              if (dmCtrl.text.trim().isEmpty) return;
              await http.post(
                Uri.parse("$dbUrl/dm/$temizAd.json"),
                body: jsonEncode({"gonderen": benimAdim, "mesaj": dmCtrl.text.trim(), "zaman": DateTime.now().toIso8601String()}),
              );
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("💌 @$temizAd kişisine mesaj gönderildi!")));
              }
            },
            child: const Text("DM Gönder", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ]),
      ]),
    ),
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: AcilisEkrani()));
}

class AcilisEkrani extends StatefulWidget {
  const AcilisEkrani({super.key});
  @override
  State<AcilisEkrani> createState() => _AcilisEkraniState();
}

class _AcilisEkraniState extends State<AcilisEkrani> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  int _resimIndex = 0;
  final List<String> _vitrinGorselleri = [
    "https://" + "images.unsplash" + ".com/photo-1524504388940-b1c1722653e1?w=900&q=80",
    "https://" + "images.unsplash" + ".com/photo-1517841905240-472988babdf9?w=900&q=80",
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 3000))..forward();
    Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _resimIndex = 1);
    });
    Timer(const Duration(milliseconds: 3200), () async {
      if (!mounted) return;
      final prefs = await SharedPreferences.getInstance();
      final kayitliAd = prefs.getString("kayitli_kullanici");
      Widget hedef = const GirisEkrani();
      if (kayitliAd != null && kayitliAd.isNotEmpty) {
        int jeton = 1500;
        try {
          final r = await http.get(Uri.parse("$dbUrl/kullanicilar/$kayitliAd.json")).timeout(const Duration(seconds: 5));
          if (r.statusCode == 200 && r.body != "null") jeton = jsonDecode(r.body)["jeton"] ?? 1500;
        } catch (_) {}
        hedef = AnaEkran(kullanici: kayitliAd, baslangicJeton: jeton);
      }
      if (mounted) {
        Navigator.pushReplacement(context, PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (_, __, ___) => hedef,
          transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
        ));
      }
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090D16),
      body: Stack(fit: StackFit.expand, children: [
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, child) => Transform.scale(scale: 1.0 + (_ctrl.value * 0.12), child: child),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 700),
            child: Image.network(_vitrinGorselleri[_resimIndex], key: ValueKey(_resimIndex), fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF0F172A))),
          ),
        ),
        Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black.withOpacity(0.35), Colors.black.withOpacity(0.88)]))),
        SafeArea(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          const CircleAvatar(radius: 36, backgroundColor: Colors.orange, child: Icon(Icons.live_tv, size: 40, color: Colors.black)),
          const SizedBox(height: 14),
          const Text("LİVA", style: TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold, letterSpacing: 6)),
          const SizedBox(height: 6),
          const Text("Canlı Yayın • Kısa Akış • Topluluk", style: TextStyle(color: Colors.orange, fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 28),
          const SizedBox(width: 140, child: LinearProgressIndicator(color: Colors.orange, backgroundColor: Colors.white24)),
          const SizedBox(height: 44),
        ])),
      ]),
    );
  }
}

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});
  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final adCtrl = TextEditingController();
  final sifreCtrl = TextEditingController();
  final guvenlikCtrl = TextEditingController();
  bool yukleniyor = false;

  Future<void> _girisYap() async {
    final ad = adCtrl.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');
    if (ad.isEmpty || sifreCtrl.text.isEmpty) return;
    setState(() => yukleniyor = true);
    try {
      final url = Uri.parse("$dbUrl/kullanicilar/$ad.json");
      final res = await http.get(url);
      int jeton = 1500;
      if (res.body == "null") {
        if (guvenlikCtrl.text.trim().isEmpty) {
          setState(() => yukleniyor = false);
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("İlk kayıt için Güvenlik Kelimesi girin!")));
          return;
        }
        await http.put(url, body: jsonEncode({"sifre": sifreCtrl.text, "guvenlik": guvenlikCtrl.text.trim().toLowerCase(), "jeton": 1500}));
      } else {
        final data = jsonDecode(res.body);
        if (data["sifre"] != sifreCtrl.text) {
          setState(() => yukleniyor = false);
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.red, content: Text("Hatalı şifre! Unuttuysanız alttan sıfırlayın.")));
          return;
        }
        jeton = data["jeton"] ?? 1500;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("kayitli_kullanici", ad);
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AnaEkran(kullanici: ad, baslangicJeton: jeton)));
    } catch (_) {}
    if (mounted) setState(() => yukleniyor = false);
  }

  void _sifreSifirlaPenceresi() {
    final kCtrl = TextEditingController(text: adCtrl.text);
    final gCtrl = TextEditingController();
    final yeniSifreCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("Şifre Sıfırlama", style: TextStyle(color: Colors.orange, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: kCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(prefixText: "@", labelText: "Kullanıcı Adınız", border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: gCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Güvenlik Kelimeniz", border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: yeniSifreCtrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Yeni Şifre", border: OutlineInputBorder())),
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, height: 46, child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              final ad = kCtrl.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');
              if (ad.isEmpty || yeniSifreCtrl.text.isEmpty) return;
              final url = Uri.parse("$dbUrl/kullanicilar/$ad.json");
              final res = await http.get(url);
              if (res.body == "null") return;
              final data = jsonDecode(res.body);
              final kayitliGuvenlik = (data["guvenlik"] ?? "").toString();
              if (kayitliGuvenlik.isNotEmpty && kayitliGuvenlik != gCtrl.text.trim().toLowerCase()) return;
              await http.patch(url, body: jsonEncode({"sifre": yeniSifreCtrl.text, "guvenlik": gCtrl.text.trim().toLowerCase()}));
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text("ŞİFREYİ YENİLE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          )),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Wrap(
            spacing: 6,
            alignment: WrapAlignment.center,
            children: [
              {"kod": "TR", "ad": "🇹🇷 TR"},
              {"kod": "EN", "ad": "🇬🇧 EN"},
              {"kod": "AZ", "ad": "🇦🇿 AZ"},
              {"kod": "DE", "ad": "🇩🇪 DE"},
              {"kod": "RU", "ad": "🇷🇺 RU"},
            ].map((d) => ChoiceChip(
              selectedColor: Colors.orange,
              backgroundColor: const Color(0xFF1E293B),
              label: Text(d["ad"]!, style: TextStyle(color: aktifDil == d["kod"] ? Colors.black : Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              selected: aktifDil == d["kod"],
              onSelected: (_) => setState(() => aktifDil = d["kod"]!),
            )).toList(),
          ),
          const SizedBox(height: 12),
        const SizedBox(height: 36),
        const CircleAvatar(radius: 42, backgroundColor: Colors.orange, child: Icon(Icons.live_tv, size: 44, color: Colors.black)),
        const SizedBox(height: 16),
        const Text("LİVA", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 24),
        TextField(controller: adCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(prefixText: "@", labelText: "Kullanıcı Adı", border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: sifreCtrl, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Şifre", border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: guvenlikCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Güvenlik Kelimesi (İlk kayıt & kurtarma için)", border: OutlineInputBorder())),
        const SizedBox(height: 20),
        SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
          onPressed: yukleniyor ? null : _girisYap,
          child: yukleniyor ? const CircularProgressIndicator(color: Colors.black) : Text(tr("giris_btn"), style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        )),
        const SizedBox(height: 10),
        TextButton(onPressed: _sifreSifirlaPenceresi, child: Text(tr("sifremi_unuttum"), style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
      ]))),
    );
  }
}

class AnaEkran extends StatefulWidget {
  final String kullanici;
  final int baslangicJeton;
  const AnaEkran({super.key, required this.kullanici, required this.baslangicJeton});
  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  int sekme = 0;
  String seciliUlke = "Tümü";
  final List<String> ulkeler = ["Tümü", "🇹🇷 Türkiye", "🇦🇿 Azerbaycan", "🇩🇪 Almanya", "🇷🇺 Rusya", "🇺🇸 Global"];
  late int jeton;
  List<Map<String, dynamic>> odalar = [];
  List<Map<String, dynamic>> sesliOdalar = [];
  List<Map<String, dynamic>> akislar = [];
  List<String> takipEdilenler = [];
  int takipciSayisi = 0;
  Map<String, dynamic> profilBilgi = {};
  Timer? t;

  @override
  void initState() {
    super.initState();
    jeton = widget.baslangicJeton;
    _verileriCek();
    t = Timer.periodic(const Duration(seconds: 3), (_) => _verileriCek());
  }

  Future<void> _verileriCek() async {
    try {
      final r1 = await http.get(Uri.parse("$dbUrl/odalar.json"));
      if (r1.statusCode == 200 && mounted) {
        setState(() => odalar = r1.body != "null" ? (jsonDecode(r1.body) as Map).values.map((e) => Map<String, dynamic>.from(e)).toList() : []);
      }
      final rSes = await http.get(Uri.parse("$dbUrl/sesli_odalar.json"));
      if (rSes.statusCode == 200 && mounted) {
        setState(() => sesliOdalar = rSes.body != "null" ? (jsonDecode(rSes.body) as Map).values.map((e) => Map<String, dynamic>.from(e)).toList() : []);
      }
      final r2 = await http.get(Uri.parse("$dbUrl/akis.json"));
      if (r2.statusCode == 200 && r2.body != "null" && mounted) {
        final map2 = jsonDecode(r2.body) as Map;
        final liste = <Map<String, dynamic>>[];
        map2.forEach((k, v) { final m = Map<String, dynamic>.from(v); m["id"] = k; liste.add(m); });
        setState(() => akislar = liste.reversed.toList());
      }
      final r3 = await http.get(Uri.parse("$dbUrl/takip/${widget.kullanici}.json"));
      if (r3.statusCode == 200 && mounted) {
        setState(() => takipEdilenler = r3.body != "null" ? (jsonDecode(r3.body) as Map).keys.map((e) => e.toString()).toList() : []);
      }
      final r4 = await http.get(Uri.parse("$dbUrl/takipciler/${widget.kullanici}.json"));
      if (r4.statusCode == 200 && mounted) {
        setState(() => takipciSayisi = r4.body != "null" ? (jsonDecode(r4.body) as Map).length : 0);
      }
      final r5 = await http.get(Uri.parse("$dbUrl/kullanicilar/${widget.kullanici}.json"));
      if (r5.statusCode == 200 && r5.body != "null" && mounted) {
        setState(() => profilBilgi = Map<String, dynamic>.from(jsonDecode(r5.body)));
      }
    } catch (_) {}
  }

  Future<void> _takipDegistir(String hedef) async {
    if (hedef == widget.kullanici) return;
    final takipEdiyor = takipEdilenler.contains(hedef);
    if (takipEdiyor) {
      await http.delete(Uri.parse("$dbUrl/takip/${widget.kullanici}/$hedef.json"));
      await http.delete(Uri.parse("$dbUrl/takipciler/$hedef/${widget.kullanici}.json"));
    } else {
      await http.put(Uri.parse("$dbUrl/takip/${widget.kullanici}/$hedef.json"), body: jsonEncode(true));
      await http.put(Uri.parse("$dbUrl/takipciler/$hedef/${widget.kullanici}.json"), body: jsonEncode(true));
    }
    _verileriCek();
  }

  void _jetonGuncelle(int yeni) {
    setState(() => jeton = yeni);
    http.patch(Uri.parse("$dbUrl/kullanicilar/${widget.kullanici}.json"), body: jsonEncode({"jeton": yeni}));
  }

  void _akisPaylasPenceresi() {
    final metinCtrl = TextEditingController();
    String? secilenVideoYolu;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text("Kısa Video / Akış Paylaş", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black54, side: const BorderSide(color: Colors.orange)),
              icon: const Icon(Icons.video_library, color: Colors.orange),
              label: Text(secilenVideoYolu == null ? "Galeriden Dikey Video Seç" : "Video Seçildi ✓", style: const TextStyle(color: Colors.white)),
              onPressed: () async {
                final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
                if (picked != null) setModalState(() => secilenVideoYolu = picked.path);
              },
            ),
            const SizedBox(height: 10),
            TextField(controller: metinCtrl, maxLines: 2, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: "Açıklama veya başlık yaz...", border: OutlineInputBorder())),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () async {
                if (metinCtrl.text.trim().isEmpty && secilenVideoYolu == null) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Video buluta yükleniyor, lütfen bekleyin...")));
                String? bulutUrl;
                if (secilenVideoYolu != null) {
                  final cloudUri = Uri.parse("https://" + "api.cloudinary" + ".com/v1_1/kxmyygme/video/upload");
                  final req = http.MultipartRequest("POST", cloudUri)..fields["upload_preset"] = "liva_foto"..files.add(await http.MultipartFile.fromPath("file", secilenVideoYolu!));
                  final resp = await req.send();
                  final body = await resp.stream.bytesToString();
                  if (resp.statusCode == 200) bulutUrl = jsonDecode(body)["secure_url"];
                }
                await http.post(Uri.parse("$dbUrl/akis.json"), body: jsonEncode({"yazar": widget.kullanici, "metin": metinCtrl.text.trim().isEmpty ? "Yeni LİVA Klibi 🎬" : metinCtrl.text.trim(), "videoUrl": bulutUrl, "begeni": 0, "renk": Random().nextInt(0xFFFFFF)}));
                if (mounted) Navigator.pop(ctx);
                _verileriCek();
              },
              child: const Text("BULUTA YÜKLE VE PAYLAŞ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() { t?.cancel(); super.dispose(); }

  void _sesliOdaAcPenceresi() {
    final baslikCtrl = TextEditingController(text: "Gecenin Sesli Sohbeti 🎙️");
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("Yeni Sesli Sohbet Odası", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          TextField(controller: baslikCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Oda Konusu", border: OutlineInputBorder())),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, height: 46, child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              final odaId = "ses_${widget.kullanici}";
              final konu = baslikCtrl.text.trim().isEmpty ? "Sesli Sohbet Odası" : baslikCtrl.text.trim();
              Navigator.pop(ctx);
              final kalan = await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => SesliOdaEkrani(kullanici: widget.kullanici, odaAdi: odaId, kurucu: widget.kullanici, baslik: konu, jeton: jeton, kurucuMu: true)));
              if (kalan != null) _jetonGuncelle(kalan);
            },
            child: const Text("SESLİ ODAYI BAŞLAT", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          )),
        ]),
      ),
    );
  }

  Widget _sesliOdalarSekmesi() => Container(
    color: const Color(0xFF0F172A),
    padding: const EdgeInsets.all(16),
    child: SafeArea(child: Stack(children: [
      Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Chip(backgroundColor: Colors.orange, label: Text("🎙️ ${sesliOdalar.length} SESLİ ODA", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
          Chip(backgroundColor: Colors.black54, label: Text("🪙 $jeton JTN", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: 12),
        Expanded(
          child: sesliOdalar.isEmpty
              ? const Center(child: Text("Şu an açık sesli oda yok.\nSağ alttan ilk sesli sohbet odasını sen aç!", textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  itemCount: sesliOdalar.length,
                  itemBuilder: (c, i) {
                    final sOda = sesliOdalar[i];
                    return Card(
                      color: Colors.black54,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.purpleAccent, width: 1.5)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: const CircleAvatar(backgroundColor: Colors.deepPurple, child: Icon(Icons.mic, color: Colors.white)),
                        title: Text("${sOda["baslik"]}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        subtitle: Text("Kurucu: @${sOda["kurucu"]}", style: const TextStyle(color: Colors.orange)),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                          onPressed: () async {
                            final kalan = await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => SesliOdaEkrani(kullanici: widget.kullanici, odaAdi: sOda["odaId"], kurucu: sOda["kurucu"], baslik: sOda["baslik"], jeton: jeton, kurucuMu: false)));
                            if (kalan != null) _jetonGuncelle(kalan);
                          },
                          child: const Text("DİNLE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ]),
      Positioned(
        right: 4,
        bottom: 8,
        child: FloatingActionButton.extended(
          backgroundColor: Colors.orange,
          onPressed: _sesliOdaAcPenceresi,
          icon: const Icon(Icons.mic, color: Colors.black),
          label: const Text("Sesli Oda Aç", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
      ),
    ])),
  );

  @override
  Widget build(BuildContext context) {
    Widget govde = sekme == 0 ? _kesfet() : (sekme == 1 ? _sesliOdalarSekmesi() : (sekme == 2 ? _kisaAkis() : _profil()));
    return Scaffold(
      backgroundColor: Colors.black,
      body: govde,
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF121212),
        height: 64,
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          IconButton(icon: Icon(Icons.explore, color: sekme == 0 ? Colors.orange : Colors.white54), onPressed: () => setState(() => sekme = 0)),
          IconButton(icon: Icon(Icons.mic, color: sekme == 1 ? Colors.orange : Colors.white54), onPressed: () => setState(() => sekme = 1)),
          GestureDetector(
            onTap: () async {
              final kalan = await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => YayinEkrani(kullanici: widget.kullanici, odaAdi: "oda_${widget.kullanici}", yayinciAdi: widget.kullanici, jeton: jeton, yayinci: true)));
              if (kalan != null) _jetonGuncelle(kalan);
            },
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.videocam, color: Colors.black)),
          ),
          IconButton(icon: Icon(Icons.movie_filter, color: sekme == 2 ? Colors.orange : Colors.white54), onPressed: () => setState(() => sekme = 2)),
          IconButton(icon: Icon(Icons.person, color: sekme == 3 ? Colors.orange : Colors.white54), onPressed: () => setState(() => sekme = 3)),
        ]),
      ),
    );
  }

  void _dmKutusuAc() {
    showDialog(
      context: context,
      builder: (ctx) => FutureBuilder<http.Response>(
        future: http.get(Uri.parse("$dbUrl/dm/${widget.kullanici}.json")),
        builder: (ctx, snap) {
          List<Map<String, dynamic>> dmler = [];
          if (snap.hasData && snap.data!.statusCode == 200 && snap.data!.body != "null") {
            final raw = jsonDecode(snap.data!.body) as Map<String, dynamic>;
            raw.forEach((_, v) {
              if (v is Map) dmler.add(Map<String, dynamic>.from(v));
            });
            dmler = dmler.reversed.toList();
          }
          return AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.cyanAccent)),
            title: const Text("💌 Özel Mesajlarım (DM)", style: TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 16)),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: !snap.hasData
                  ? const Center(child: CircularProgressIndicator())
                  : dmler.isEmpty
                      ? const Center(child: Text("Henüz özel mesajınız yok.", style: TextStyle(color: Colors.white60)))
                      : ListView.builder(
                          itemCount: dmler.length,
                          itemBuilder: (_, i) {
                            final m = dmler[i];
                            return ListTile(
                              dense: true,
                              leading: const Icon(Icons.mail, color: Colors.cyanAccent),
                              title: Text("@${m["gonderen"]}", style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
                              subtitle: Text("${m["mesaj"]}", style: const TextStyle(color: Colors.white)),
                              onTap: () {
                                Navigator.pop(ctx);
                                kullaniciKartiVeDmAc(context, benimAdim: widget.kullanici, hedefAd: "${m["gonderen"]}");
                              },
                            );
                          },
                        ),
            ),
            actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Kapat", style: TextStyle(color: Colors.orange)))],
          );
        },
      ),
    );
  }

  Future<void> _liderlikTablosuAc() async {
    showDialog(
      context: context,
      builder: (ctx) => FutureBuilder<http.Response>(
        future: http.get(Uri.parse("$dbUrl/kullanicilar.json")),
        builder: (ctx, snap) {
          List<Map<String, dynamic>> liste = [];
          if (snap.hasData && snap.data!.statusCode == 200 && snap.data!.body != "null") {
            final raw = jsonDecode(snap.data!.body) as Map<String, dynamic>;
            raw.forEach((k, v) {
              if (v is Map) {
                liste.add({
                  "ad": k,
                  "jeton": int.tryParse((v["jeton"] ?? 0).toString()) ?? 0,
                  "avatar": (v["avatarUrl"] ?? "").toString(),
                  "sehir": (v["sehir"] ?? "").toString(),
                });
              }
            });
            liste.sort((a, b) => (b["jeton"] as int).compareTo(a["jeton"] as int));
          }
          return AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.amber, width: 1.5)),
            title: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.emoji_events, color: Colors.amber, size: 26),
                SizedBox(width: 8),
                Text("LİVA Haftanın Kralları", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: 330,
              child: !snap.hasData
                  ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                  : liste.isEmpty
                      ? const Center(child: Text("Henüz sıralama verisi yok.", style: TextStyle(color: Colors.white70)))
                      : ListView.builder(
                          itemCount: liste.length > 15 ? 15 : liste.length,
                          itemBuilder: (_, i) {
                            final u = liste[i];
                            final madalya = i == 0 ? "👑" : (i == 1 ? "🥈" : (i == 2 ? "🥉" : "#${i + 1}"));
                            return ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                backgroundColor: i < 3 ? Colors.amber : Colors.deepPurple,
                                backgroundImage: u["avatar"].toString().startsWith("http") ? NetworkImage(u["avatar"]) : null,
                                child: !u["avatar"].toString().startsWith("http") ? Text(madalya, style: const TextStyle(fontSize: 13)) : null,
                              ),
                              title: Text("$madalya @${u["ad"]}", style: TextStyle(color: i == 0 ? Colors.amber : Colors.white, fontWeight: FontWeight.bold)),
                              subtitle: Text("${vipRozet(u["jeton"])} ${u["sehir"].toString().isNotEmpty ? "• ${u["sehir"]}" : ""}", style: const TextStyle(color: Colors.white60, fontSize: 11)),
                              trailing: Text("${u["jeton"]} 🪙", style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
                            );
                          },
                        ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Kapat", style: TextStyle(color: Colors.orange))),
            ],
          );
        },
      ),
    );
  }

  Future<void> _gunlukSansCarkiAc() async {
    final prefs = await SharedPreferences.getInstance();
    final bugun = DateTime.now().toIso8601String().substring(0, 10);
    final sonCevirme = prefs.getString("cark_${widget.kullanici}") ?? "";
    final hakVar = sonCevirme != bugun;
    bool cevriliyor = false;
    int kazanilan = 0;

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.pinkAccent, width: 1.5)),
          title: const Text("🎡 Günlük Şans Çarkı", textAlign: TextAlign.center, style: TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.casino, color: cevriliyor ? Colors.amber : Colors.pinkAccent, size: 70),
            const SizedBox(height: 12),
            Text(
              kazanilan > 0
                  ? "Tebrikler! +$kazanilan Jeton Kazandın! 🎉"
                  : (hakVar ? "Günde 1 kez çevir, 250 Jeton’a kadar kazan!" : "Bugünkü çevirme hakkını kullandın. Yarın tekrar gel!"),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ]),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            if (hakVar && kazanilan == 0)
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent),
                onPressed: cevriliyor
                    ? null
                    : () async {
                        setModal(() => cevriliyor = true);
                        await Future.delayed(const Duration(seconds: 2));
                        final oduller = [25, 50, 100, 150, 250];
                        final odul = oduller[Random().nextInt(oduller.length)];
                        await prefs.setString("cark_${widget.kullanici}", bugun);
                        _jetonGuncelle(jeton + odul);
                        setModal(() {
                          cevriliyor = false;
                          kazanilan = odul;
                        });
                      },
                child: Text(cevriliyor ? "Çevriliyor..." : "ÇARKI ÇEVİR 🎲", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Kapat", style: TextStyle(color: Colors.orange))),
          ],
        ),
      ),
    );
  }

  Widget _kesfet() => Container(
    color: const Color(0xFF141B29),
    padding: const EdgeInsets.all(16),
    child: SafeArea(child: Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Chip(backgroundColor: Colors.orange, label: Text("LİVA • ${odalar.length} CANLI ODA", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
        Chip(backgroundColor: Colors.black54, label: Text("🪙 $jeton JTN", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
      ]),
      const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E1B4B), side: const BorderSide(color: Colors.pinkAccent), padding: const EdgeInsets.symmetric(vertical: 8)),
              icon: const Icon(Icons.casino, color: Colors.pinkAccent, size: 18),
              label: const Text("🎡 Günlük Şans Çarkı", style: TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold, fontSize: 12)),
              onPressed: _gunlukSansCarkiAc,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1E1B4B), side: const BorderSide(color: Colors.amber), padding: const EdgeInsets.symmetric(vertical: 8)),
              icon: const Icon(Icons.emoji_events, color: Colors.amber, size: 18),
              label: const Text("🏆 Krallar", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
              onPressed: _liderlikTablosuAc,
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            style: IconButton.styleFrom(backgroundColor: const Color(0xFF1E1B4B), side: const BorderSide(color: Colors.cyanAccent)),
            icon: const Icon(Icons.mail, color: Colors.cyanAccent, size: 18),
            onPressed: _dmKutusuAc,
          ),
        ]),
        const SizedBox(height: 8),
      SizedBox(
        height: 38,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: ulkeler.map((u) => Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              selectedColor: Colors.orange,
              backgroundColor: Colors.black54,
              label: Text(u, style: TextStyle(color: seciliUlke == u ? Colors.black : Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              selected: seciliUlke == u,
              onSelected: (_) => setState(() => seciliUlke = u),
            ),
          )).toList(),
        ),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: odalar.where((o) => seciliUlke == "Tümü" || (o["ulke"] ?? "🇹🇷 Türkiye") == seciliUlke).isEmpty
            ? const Center(child: Text("Şu an açık yayın odası yok\nİlk odayı açmak için turuncu kameraya basın", textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)))
            : ListView.builder(
                itemCount: odalar.where((o) => seciliUlke == "Tümü" || (o["ulke"] ?? "🇹🇷 Türkiye") == seciliUlke).length,
                itemBuilder: (c, i) {
                  final filtreliOdalar = odalar.where((o) => seciliUlke == "Tümü" || (o["ulke"] ?? "🇹🇷 Türkiye") == seciliUlke).toList();
                  final oda = filtreliOdalar[i];
                  final yAdi = oda["yayinci"].toString();
                  final takipEdiyor = takipEdilenler.contains(yAdi);
                  return Card(
                    color: Colors.black54,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: takipEdiyor ? Colors.greenAccent : Colors.orange, width: 1.5)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: const CircleAvatar(backgroundColor: Colors.red, child: Icon(Icons.sensors, color: Colors.white)),
                      title: Row(children: [
                        Text("@$yAdi", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        if (takipEdiyor) const Padding(padding: EdgeInsets.only(left: 6), child: Chip(backgroundColor: Colors.green, label: Text("TAKİP", style: TextStyle(color: Colors.white, fontSize: 10)))),
                      ]),
                      subtitle: Text("${oda["ulke"] ?? "🇹🇷 Türkiye"} • ${oda["baslik"]}", style: const TextStyle(color: Colors.orange)),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                        onPressed: () async {
                          final kalan = await Navigator.push<int>(context, MaterialPageRoute(builder: (_) => YayinEkrani(kullanici: widget.kullanici, odaAdi: oda["odaId"], yayinciAdi: yAdi, jeton: jeton, yayinci: false, baslik: oda["baslik"])));
                          if (kalan != null) _jetonGuncelle(kalan);
                        },
                        child: const Text("KATIL", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  );
                },
              ),
      ),
    ])),
  );

  Widget _kisaAkis() => Stack(children: [
    akislar.isEmpty
        ? const Center(child: Text("Henüz kısa video/akış yok.\nSağ alttaki + butonundan paylaş!", textAlign: TextAlign.center, style: TextStyle(color: Colors.white54)))
        : PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: akislar.length,
            itemBuilder: (c, i) {
              final item = akislar[i];
              final yazar = item["yazar"].toString();
              return AkisKarti(
                item: item,
                benimAdim: widget.kullanici,
                takipEdiyor: takipEdilenler.contains(yazar),
                onTakip: () => _takipDegistir(yazar),
                onBegen: () async {
                  await http.patch(Uri.parse("$dbUrl/akis/${item["id"]}.json"), body: jsonEncode({"begeni": (item["begeni"] ?? 0) + 1}));
                  _verileriCek();
                },
              );
            },
          ),
    Positioned(right: 16, bottom: 20, child: FloatingActionButton(backgroundColor: Colors.orange, onPressed: _akisPaylasPenceresi, child: const Icon(Icons.add, color: Colors.black))),
  ]);

  void _odulluReklamIzlet() {
    int kalan = 15;
    Timer? t;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          t ??= Timer.periodic(const Duration(seconds: 1), (timer) {
            if (kalan > 1) {
              setModal(() => kalan--);
            } else {
              timer.cancel();
              Navigator.pop(ctx);
              _jetonGuncelle(jeton + 100);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text("Tebrikler! +100 Jeton hesabına eklendi! 🎉")));
              }
            }
          });
          return AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.orange, width: 2)),
            title: const Text("🎬 LİVA Sponsor Ödülü", textAlign: TextAlign.center, style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.card_giftcard, color: Colors.amber, size: 64),
              const SizedBox(height: 12),
              const Text("LİVA Canlı Yayın & Radyo Topluluğu\nÖzel Jeton Kazanım Ekranı", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 14)),
              const SizedBox(height: 16),
              Text("Ödülüne son $kalan saniye...", style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 18)),
            ]),
          );
        },
      ),
    );
  }

    Future<void> _profilResmiYukle(String alan) async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 65, maxWidth: 900);
      if (picked == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fotoğraf seçimi iptal edildi.")));
        return;
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Fotoğraf buluta gönderiliyor...")));
      final bytes = await picked.readAsBytes();
      final cloudUri = Uri.parse("https://" + "api.cloudinary" + ".com/v1_1/kxmyygme/image/upload");
      final req = http.MultipartRequest("POST", cloudUri)
        ..fields["upload_preset"] = "liva_foto"
        ..files.add(http.MultipartFile.fromBytes("file", bytes, filename: "foto.jpg"));
      final resp = await req.send().timeout(const Duration(seconds: 30));
      final body = await resp.stream.bytesToString();
      if (resp.statusCode == 200) {
        final url = jsonDecode(body)["secure_url"];
        await http.patch(Uri.parse("$dbUrl/kullanicilar/${widget.kullanici}.json"), body: jsonEncode({alan: url}));
        await _verileriCek();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.green, content: Text("Fotoğraf başarıyla yüklendi! ✓")));
      } else {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, duration: const Duration(seconds: 6), content: Text("Bulut Hatası (${resp.statusCode}): $body")));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, duration: const Duration(seconds: 6), content: Text("Seçim/Ağ Hatası: $e")));
    }
  }

  void _profilDuzenlePenceresi() {
    final sehirCtrl = TextEditingController(text: (profilBilgi["sehir"] ?? "").toString());
    final yasCtrl = TextEditingController(text: (profilBilgi["yas"] ?? "").toString());
    final bioCtrl = TextEditingController(text: (profilBilgi["bio"] ?? "").toString());
    String cinsiyet = (profilBilgi["cinsiyet"] ?? "Belirtilmedi").toString();
    String burc = (profilBilgi["burc"] ?? "Koç").toString();
    final burclar = ["Koç", "Boğa", "İkizler", "Yengeç", "Aslan", "Başak", "Terazi", "Akrep", "Yay", "Oğlak", "Kova", "Balık"];
    if (!burclar.contains(burc)) burc = "Koç";
    final cinsiyetler = ["Belirtilmedi", "Kadın", "Erkek"];
    if (!cinsiyetler.contains(cinsiyet)) cinsiyet = "Belirtilmedi";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E293B),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text("Profil Bilgilerini Düzenle", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 17)),
            const SizedBox(height: 12),
            TextField(controller: sehirCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Yaşadığı Şehir (Örn: Bursa / İstanbul)", border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: yasCtrl, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Yaş", border: OutlineInputBorder())),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: cinsiyet,
              dropdownColor: const Color(0xFF0F172A),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: "Cinsiyet", border: OutlineInputBorder()),
              items: cinsiyetler.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) { if (v != null) setModal(() => cinsiyet = v); },
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: burc,
              dropdownColor: const Color(0xFF0F172A),
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: "Burç", border: OutlineInputBorder()),
              items: burclar.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
              onChanged: (v) { if (v != null) setModal(() => burc = v); },
            ),
            const SizedBox(height: 10),
            TextField(controller: bioCtrl, maxLines: 2, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Hakkında / Kısa Söz", border: OutlineInputBorder())),
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, height: 46, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () async {
                await http.patch(Uri.parse("$dbUrl/kullanicilar/${widget.kullanici}.json"), body: jsonEncode({
                  "sehir": sehirCtrl.text.trim(),
                  "yas": yasCtrl.text.trim(),
                  "cinsiyet": cinsiyet,
                  "burc": burc,
                  "bio": bioCtrl.text.trim(),
                }));
                if (mounted) Navigator.pop(ctx);
                _verileriCek();
              },
              child: const Text("BİLGİLERİ KAYDET", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            )),
          ])),
        ),
      ),
    );
  }

  Widget _profil() {
    final kapakUrl = (profilBilgi["kapakUrl"] ?? "").toString();
    final avatarUrl = (profilBilgi["avatarUrl"] ?? "").toString();
    final sehir = (profilBilgi["sehir"] ?? "Şehir eklenmedi").toString();
    final yas = (profilBilgi["yas"] ?? "").toString();
    final cinsiyet = (profilBilgi["cinsiyet"] ?? "Belirtilmedi").toString();
    final burc = (profilBilgi["burc"] ?? "Belirtilmedi").toString();
    final bio = (profilBilgi["bio"] ?? "LİVA dünyasına hoş geldin! ✨").toString();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1E1B4B), Color(0xFF090D16)]),
      ),
      child: SingleChildScrollView(child: Column(children: [
        Container(
          height: 165,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFF97316), Color(0xFFEC4899), Color(0xFF6366F1)]),
            image: kapakUrl.startsWith("http") ? DecorationImage(image: NetworkImage(kapakUrl), fit: BoxFit.cover) : null,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Colors.orange, Colors.pinkAccent])),
          child: CircleAvatar(
            radius: 48,
            backgroundColor: const Color(0xFF0F172A),
            backgroundImage: avatarUrl.startsWith("http") ? NetworkImage(avatarUrl) : null,
            child: !avatarUrl.startsWith("http") ? const Icon(Icons.person, size: 48, color: Colors.orange) : null,
          ),
        ),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            icon: const Icon(Icons.account_circle, color: Colors.black, size: 18),
            label: const Text("Profil Fotoğrafı", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () => _profilResmiYukle("avatarUrl"),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white12, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            icon: const Icon(Icons.wallpaper, color: Colors.orange, size: 18),
            label: const Text("Kapak Fotoğrafı", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: () => _profilResmiYukle("kapakUrl"),
          ),
        ]),
        const SizedBox(height: 10),
        Text("@${widget.kullanici}", style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: Text(bio, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13))),
        const SizedBox(height: 12),
        Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 6, children: [
          if (sehir.isNotEmpty) Chip(backgroundColor: Colors.deepPurple.withOpacity(0.5), label: Text("📍 $sehir", style: const TextStyle(color: Colors.white, fontSize: 12))),
          if (yas.isNotEmpty) Chip(backgroundColor: Colors.pink.withOpacity(0.45), label: Text("🎂 $yas Yaş", style: const TextStyle(color: Colors.white, fontSize: 12))),
          if (cinsiyet != "Belirtilmedi") Chip(backgroundColor: Colors.teal.withOpacity(0.45), label: Text("⚧ $cinsiyet", style: const TextStyle(color: Colors.white, fontSize: 12))),
          if (burc != "Belirtilmedi") Chip(backgroundColor: Colors.orange.withOpacity(0.35), label: Text("✨ $burc", style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Chip(backgroundColor: Colors.black54, label: Text("Takipçi: $takipciSayisi", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          const SizedBox(width: 8),
          Chip(backgroundColor: Colors.black54, label: Text("Takip: ${takipEdilenler.length}", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
          const SizedBox(width: 8),
          Chip(backgroundColor: Colors.black54, label: Text("🪙 $jeton JTN", style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurpleAccent),
            icon: const Icon(Icons.edit, color: Colors.white, size: 18),
            label: const Text("Profili Düzenle", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onPressed: _profilDuzenlePenceresi,
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            icon: const Icon(Icons.play_circle_fill, color: Colors.white, size: 18),
            label: Text(tr("reklam_izle"), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            onPressed: _odulluReklamIzlet,
          ),
        ]),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () async {
            final p = await SharedPreferences.getInstance();
            await p.remove("kayitli_kullanici");
            if (context.mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const GirisEkrani()));
          },
          child: const Text("Çıkış Yap", style: TextStyle(color: Colors.redAccent)),
        ),
        const SizedBox(height: 20),
      ])),
    );
  }
}

class AkisKarti extends StatefulWidget {
  final Map<String, dynamic> item;
  final String benimAdim;
  final bool takipEdiyor;
  final VoidCallback onTakip;
  final VoidCallback onBegen;
  const AkisKarti({super.key, required this.item, required this.benimAdim, required this.takipEdiyor, required this.onTakip, required this.onBegen});
  @override
  State<AkisKarti> createState() => _AkisKartiState();
}

class _AkisKartiState extends State<AkisKarti> {
  VideoPlayerController? _vCtrl;

  @override
  void initState() {
    super.initState();
    final url = widget.item["videoUrl"];
    if (url != null && url.toString().startsWith("http")) {
      _vCtrl = VideoPlayerController.networkUrl(Uri.parse(url.toString()))..initialize().then((_) { if (mounted) { setState(() {}); _vCtrl?.setLooping(true); _vCtrl?.play(); } });
    }
  }

  @override
  void dispose() { _vCtrl?.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final yazar = widget.item["yazar"].toString();
    return Container(
      color: Color(0xFF000000 | (widget.item["renk"] ?? 0x1E293B)).withOpacity(0.55),
      child: Stack(children: [
        if (_vCtrl != null && _vCtrl!.value.isInitialized) Center(child: AspectRatio(aspectRatio: _vCtrl!.value.aspectRatio, child: VideoPlayer(_vCtrl!)))
        else Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.play_circle_fill, size: 64, color: Colors.orange),
          const SizedBox(height: 16),
          Text("${widget.item["metin"]}", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        ]))),
        if (yazar == widget.benimAdim)
          Positioned(right: 16, top: 48, child: CircleAvatar(backgroundColor: Colors.black54, child: IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () async { await http.delete(Uri.parse("$dbUrl/akis/${widget.item["id"]}.json")); }))),
        Positioned(right: 16, bottom: 90, child: Column(children: [
          IconButton(icon: const Icon(Icons.favorite, color: Colors.redAccent, size: 36), onPressed: widget.onBegen),
          Text("${widget.item["begeni"] ?? 0}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ])),
        Positioned(left: 16, bottom: 24, right: 80, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text("@$yazar", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(width: 10),
            if (yazar != widget.benimAdim)
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: widget.takipEdiyor ? Colors.white24 : Colors.orange, minimumSize: const Size(70, 28)), onPressed: widget.onTakip, child: Text(widget.takipEdiyor ? "Takip Ediliyor" : "+ Takip Et", style: TextStyle(color: widget.takipEdiyor ? Colors.white : Colors.black, fontSize: 12, fontWeight: FontWeight.bold))),
          ]),
          const SizedBox(height: 6),
          Text("${widget.item["metin"]}", style: const TextStyle(color: Colors.white, fontSize: 14)),
        ])),
      ]),
    );
  }
}

class YayinEkrani extends StatefulWidget {
  final String kullanici;
  final String odaAdi;
  final String yayinciAdi;
  final int jeton;
  final bool yayinci;
  final String baslik;
  const YayinEkrani({super.key, required this.kullanici, required this.odaAdi, required this.yayinciAdi, required this.jeton, required this.yayinci, this.baslik = "LİVA Canlı Sohbete Hoş Geldiniz 🔥"});
  @override
  State<YayinEkrani> createState() => _YayinEkraniState();
}

class _YayinEkraniState extends State<YayinEkrani> {
  double guzellikPuruz = 0.0, guzellikAydinlik = 0.0, guzellikCanlilik = 0.0;
  String seciliFiltre = "Doğal";
  bool yayinMuzikCaliniyor = false;
  String yayinAktifIstasyon = "";
  String aktifEfekt = "Yok";
  Timer? _efektTimer;
  late RtcEngine _engine;
  bool hazir = false, yayinda = false, baglaniyor = false, cam = true, takipEdiyor = false;
  bool konukModu = false, istekGonderildi = false, pkAktif = false;
  int pkKirmizi = 0, pkMavi = 0, pkBitisMs = 0;
  late int benimUid;
  Set<int> uzakKullanicilar = {};
  Map<String, dynamic> istekler = {};
  Map<String, dynamic> aktifKonuklar = {};
  List<Map<String, dynamic>> digerYayincilar = [];
  Map<String, dynamic>? gelenDavet;
  late int jeton;
  int begeniSayisi = 0, kazanilanJeton = 0;
  DateTime? baslangicZamani;
  late TextEditingController bCtrl;
  String yayinUlkesi = "🇹🇷 Türkiye";
  final mCtrl = TextEditingController();
  List<Map<String, dynamic>> sohbet = [];
  List<int> kalpler = [];
  Timer? t;

  @override
  void initState() {
    super.initState();
    jeton = widget.jeton;
    benimUid = widget.yayinci ? 1 : (100 + Random().nextInt(899));
    bCtrl = TextEditingController(text: widget.baslik);
    _init();
  }

  Future<void> _init() async {
    if (widget.yayinci) await [Permission.microphone, Permission.camera].request();
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(appId: appId));
    _engine.registerEventHandler(RtcEngineEventHandler(
      onJoinChannelSuccess: (c, e) => setState(() { yayinda = true; baglaniyor = false; }),
      onError: (err, msg) => setState(() => baglaniyor = false),
      onUserJoined: (c, uid, e) => setState(() => uzakKullanicilar.add(uid)),
      onUserOffline: (c, uid, r) => setState(() => uzakKullanicilar.remove(uid)),
    ));
    await _engine.enableVideo();
    if (widget.yayinci) {
      await _engine.startPreview();
      setState(() => hazir = true);
    } else {
      await _takipKontrol();
      await _izleyiciKatil();
    }
  }

  Future<void> _takipKontrol() async {
    final r = await http.get(Uri.parse("$dbUrl/takip/${widget.kullanici}/${widget.yayinciAdi}.json"));
    if (r.statusCode == 200 && mounted) setState(() => takipEdiyor = r.body != "null");
  }

  Future<void> _takipEt() async {
    if (takipEdiyor) {
      await http.delete(Uri.parse("$dbUrl/takip/${widget.kullanici}/${widget.yayinciAdi}.json"));
      await http.delete(Uri.parse("$dbUrl/takipciler/${widget.yayinciAdi}/${widget.kullanici}.json"));
    } else {
      await http.put(Uri.parse("$dbUrl/takip/${widget.kullanici}/${widget.yayinciAdi}.json"), body: jsonEncode(true));
      await http.put(Uri.parse("$dbUrl/takipciler/${widget.yayinciAdi}/${widget.kullanici}.json"), body: jsonEncode(true));
      _yaz("SİSTEM", "@${widget.kullanici} yayıncıyı takip etmeye başladı! ⭐");
    }
    _takipKontrol();
  }

  Future<void> _izleyiciKatil() async {
    try {
      final res = await http.get(Uri.parse("$tokenApi/rtc/${widget.odaAdi}/subscriber/uid/$benimUid")).timeout(const Duration(seconds: 60));
      final tok = jsonDecode(res.body)["rtcToken"];
      await _engine.joinChannel(token: tok, channelId: widget.odaAdi, uid: benimUid, options: const ChannelMediaOptions(clientRoleType: ClientRoleType.clientRoleAudience, channelProfile: ChannelProfileType.channelProfileLiveBroadcasting));
      _cek();
      t = Timer.periodic(const Duration(seconds: 1), (_) => _cek());
    } catch (_) {}
  }

  Future<void> _konukIstegiGonder() async {
    setState(() => istekGonderildi = true);
    await http.put(Uri.parse("$dbUrl/oda_istek/${widget.odaAdi}/${widget.kullanici}.json"), body: jsonEncode({"uid": benimUid, "ad": widget.kullanici}));
    _yaz("🙋 İSTEK", "@${widget.kullanici} görüntülü konuk olmak istiyor!");
  }

  Future<void> _konukRoluneGec() async {
    await [Permission.microphone, Permission.camera].request();
    await _engine.enableLocalVideo(true);
    await _engine.enableLocalAudio(true);
    await _engine.startPreview();
    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    setState(() { konukModu = true; hazir = true; istekGonderildi = false; });
    _yaz("🎥 KONUK", "@${widget.kullanici} kameralı görüşmeye bağlandı!");
  }

  Future<void> _konukluktanCik() async {
    await _engine.stopPreview();
    await _engine.setClientRole(role: ClientRoleType.clientRoleAudience);
    await http.delete(Uri.parse("$dbUrl/oda_konuklar/${widget.odaAdi}/${widget.kullanici}.json"));
    setState(() { konukModu = false; hazir = false; });
  }

  Future<void> _pkBaslatVeyaBitir() async {
    if (!pkAktif) {
      final bitis = DateTime.now().add(const Duration(minutes: 3)).millisecondsSinceEpoch;
      await http.put(Uri.parse("$dbUrl/oda_pk/${widget.odaAdi}.json"), body: jsonEncode({"aktif": true, "kirmizi": 0, "mavi": 0, "bitis": bitis}));
      _yaz("⚔️ PK DÜELLO", "3 dakikalık PK Düellosu başladı! Favorini destekle!");
    } else {
      final kazanan = pkKirmizi > pkMavi ? "🔴 KIRMIZI (@${widget.yayinciAdi})" : (pkMavi > pkKirmizi ? "🔵 MAVİ (Rakip)" : "🤝 BERABERE");
      await _yaz("🏆 PK SONUCU", "Düello bitti! Kazanan: $kazanan ($pkKirmizi - $pkMavi JTN)", h: true);
      await http.delete(Uri.parse("$dbUrl/oda_pk/${widget.odaAdi}.json"));
    }
    _cek();
  }

  Future<void> _guzellikUygula() async {
    final aktif = guzellikPuruz > 0 || guzellikAydinlik > 0 || guzellikCanlilik > 0;
    await _engine.setBeautyEffectOptions(
      enabled: aktif,
      options: BeautyOptions(
        lighteningContrastLevel: LighteningContrastLevel.lighteningContrastNormal,
        lighteningLevel: guzellikAydinlik,
        smoothnessLevel: guzellikPuruz,
        rednessLevel: guzellikCanlilik,
      ),
    );
  }

  Future<void> _yayinMuzikBaslat(String ad, String yolVeyaUrl) async {
    try {
      await _engine.setEnableSpeakerphone(true);
      await _engine.stopAudioMixing();
      await _engine.startAudioMixing(
        filePath: yolVeyaUrl,
        loopback: false,
        cycle: -1,
      );
      await _engine.adjustAudioMixingVolume(65);
      await _engine.adjustAudioMixingPlayoutVolume(65);
      await _engine.adjustAudioMixingPublishVolume(65);
      setState(() { yayinMuzikCaliniyor = true; yayinAktifIstasyon = ad; });
      _yaz("🎵 YAYIN MÜZİĞİ", "@${widget.kullanici} yayında '$ad' çalmaya başladı!");
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Müzik başlatılamadı: $e")));
    }
  }

  Future<void> _yayinMuzikDurdur() async {
    await _engine.stopAudioMixing();
    setState(() { yayinMuzikCaliniyor = false; yayinAktifIstasyon = ""; });
  }

  void _yayinRadyoVeMp3Menusu() {
    final linkCtrl = TextEditingController();
    final kanallar = [
      {"ad": "🇹🇷 Kral FM (Arabesk)", "url": "https://" + "ssldyg.radyotvonline" + ".com/smil/smil:kralfm.smil/playlist.m3u8"},
      {"ad": "🥀 Radyo Arabesk TR", "url": "https://" + "yayin.radyoarabesk" + ".com.tr:8000/stream"},
      {"ad": "💔 Damar FM", "url": "https://" + "yayin.damarfm" + ".com:8080/;stream.mp3"},
      {"ad": "🔥 Fenomen Türk", "url": "https://" + "listen.radyofenomen" + ".com/fenomenturk/128/icecast.audio"},
      {"ad": "🎵 PowerTürk FM", "url": "https://" + "listen.powerapp" + ".com.tr/powerturk/mpeg/icecast.audio"},
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141B29),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("🎵 Canlı Yayın Radyo & MP3 Çalar", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurpleAccent, padding: const EdgeInsets.symmetric(vertical: 12)),
              icon: const Icon(Icons.audio_file, color: Colors.white),
              label: const Text("Telefon Hafızasından MP3 Seç", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              onPressed: () async {
                final res = await FilePicker.pickFiles(type: FileType.audio);
                if (res != null && res.isNotEmpty && res.first.path != null) {
                  final dosyaYolu = res.first.path!;
                  final dosyaAdi = res.first.name;
                  if (ctx.mounted) Navigator.pop(ctx);
                  _yayinMuzikBaslat(dosyaAdi, dosyaYolu);
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          ...kanallar.map((k) => ListTile(
            dense: true,
            leading: const Icon(Icons.radio, color: Colors.orange),
            title: Text(k["ad"]!, style: const TextStyle(color: Colors.white)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () {
                Navigator.pop(ctx);
                _yayinMuzikBaslat(k["ad"]!, k["url"]!);
              },
              child: const Text("ÇAL", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          )),
          const Divider(color: Colors.white12),
          Row(children: [
            Expanded(child: TextField(controller: linkCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: "Özel MP3 / Radyo URL...", isDense: true))),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                if (linkCtrl.text.trim().startsWith("http")) {
                  Navigator.pop(ctx);
                  _yayinMuzikBaslat("Özel Radyo/MP3", linkCtrl.text.trim());
                }
              },
              child: const Text("BAŞLAT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ]),
        ])),
      ),
    );
  }

  void _sahneEfektiTetikle(String efekt) {
    _efektTimer?.cancel();
    setState(() => aktifEfekt = efekt);
    if (efekt != "Yok") {
      _efektTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
        if (mounted && aktifEfekt != "Yok") setState(() {});
      });
    }
  }

  Widget _sahneEfektKatmani(BuildContext context) {
    if (aktifEfekt == "Yok") return const SizedBox.shrink();
    final ikon = aktifEfekt.split(" ").first;
    final rnd = Random();
    final w = MediaQuery.of(context).size.width;
    final h = MediaQuery.of(context).size.height;
    return IgnorePointer(
      child: Stack(
        children: List.generate(14, (i) => Positioned(
          left: rnd.nextDouble() * (w - 40),
          top: 80 + rnd.nextDouble() * (h - 220),
          child: Text(ikon, style: TextStyle(fontSize: 22 + rnd.nextDouble() * 24)),
        )),
      ),
    );
  }

  void _guzellikVeFiltreMenusu() {
    final filtreler = ["Doğal", "🌸 Pembe Rüya", "☀️ Altın Saat", "❄️ Buz Mavisi", "🎬 Siyah-Beyaz"];
    final efektler = ["Yok", "🎉 Konfeti", "💖 Kalp Yağmuru", "✨ Yıldız Tozu", "🔥 Alevler", "❄️ Kar Taneleri"];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141B29),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Center(child: Text("✨ Güzellik Modu & Sinematik Filtreler", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16))),
            const SizedBox(height: 12),
            Text("Cilt Pürüzsüzleştirme: ${(guzellikPuruz * 100).round()}%", style: const TextStyle(color: Colors.white, fontSize: 13)),
            Slider(
              activeColor: Colors.orange,
              value: guzellikPuruz,
              onChanged: (v) {
                setModal(() => guzellikPuruz = v);
                setState(() {});
                _guzellikUygula();
              },
            ),
            Text("Cilt Aydınlatma / Beyazlatma: ${(guzellikAydinlik * 100).round()}%", style: const TextStyle(color: Colors.white, fontSize: 13)),
            Slider(
              activeColor: Colors.pinkAccent,
              value: guzellikAydinlik,
              onChanged: (v) {
                setModal(() => guzellikAydinlik = v);
                setState(() {});
                _guzellikUygula();
              },
            ),
            Text("Yüz Canlılığı / Allık: ${(guzellikCanlilik * 100).round()}%", style: const TextStyle(color: Colors.white, fontSize: 13)),
            Slider(
              activeColor: Colors.redAccent,
              value: guzellikCanlilik,
              onChanged: (v) {
                setModal(() => guzellikCanlilik = v);
                setState(() {});
                _guzellikUygula();
              },
            ),
            const SizedBox(height: 8),
            const Text("🎨 Ekran Renk Filtresi", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: filtreler.map((f) => ChoiceChip(
              selectedColor: Colors.orange,
              backgroundColor: Colors.black54,
              label: Text(f, style: TextStyle(color: seciliFiltre == f ? Colors.black : Colors.white, fontSize: 12)),
              selected: seciliFiltre == f,
              onSelected: (_) {
                setModal(() => seciliFiltre = f);
                setState(() {});
              },
            )).toList()),
            const SizedBox(height: 10),
            const Text("🎆 Canlı Sahne Efektleri", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: efektler.map((ef) => ChoiceChip(
              selectedColor: Colors.deepPurpleAccent,
              backgroundColor: Colors.black54,
              label: Text(ef, style: const TextStyle(color: Colors.white, fontSize: 12)),
              selected: aktifEfekt == ef,
              onSelected: (_) {
                setModal(() => aktifEfekt = ef);
                _sahneEfektiTetikle(ef);
              },
            )).toList()),
          ])),
        ),
      ),
    );
  }

  void _kalpGonder() {
    final id = Random().nextInt(99999);
    setState(() { begeniSayisi++; kalpler.add(id); });
    Future.delayed(const Duration(milliseconds: 1400), () { if (mounted) setState(() => kalpler.remove(id)); });
  }

  Future<void> _yaz(String k, String m, {bool h = false}) async {
    await http.post(Uri.parse("$dbUrl/oda_sohbet/${widget.odaAdi}.json"), body: jsonEncode({"k": k, "m": m, "h": h}));
    _cek();
  }

  Future<void> _cek() async {
    try {
      final r = await http.get(Uri.parse("$dbUrl/oda_sohbet/${widget.odaAdi}.json"));
      if (r.statusCode == 200 && r.body != "null" && mounted) {
        setState(() => sohbet = (jsonDecode(r.body) as Map).values.map((e) => Map<String, dynamic>.from(e)).toList());
      }
      final rPk = await http.get(Uri.parse("$dbUrl/oda_pk/${widget.odaAdi}.json"));
      if (rPk.statusCode == 200 && mounted) {
        if (rPk.body != "null") {
          final pk = jsonDecode(rPk.body);
          setState(() { pkAktif = pk["aktif"] == true; pkKirmizi = pk["kirmizi"] ?? 0; pkMavi = pk["mavi"] ?? 0; pkBitisMs = pk["bitis"] ?? 0; });
          if (widget.yayinci && pkAktif && DateTime.now().millisecondsSinceEpoch >= pkBitisMs) _pkBaslatVeyaBitir();
        } else if (pkAktif) {
          setState(() { pkAktif = false; pkKirmizi = 0; pkMavi = 0; });
        }
      }
      final rIstek = await http.get(Uri.parse("$dbUrl/oda_istek/${widget.odaAdi}.json"));
      if (rIstek.statusCode == 200 && mounted) {
        setState(() => istekler = rIstek.body != "null" ? Map<String, dynamic>.from(jsonDecode(rIstek.body)) : {});
      }
      final rKonuk = await http.get(Uri.parse("$dbUrl/oda_konuklar/${widget.odaAdi}.json"));
      if (rKonuk.statusCode == 200 && mounted) {
        final yeniKonuklar = rKonuk.body != "null" ? Map<String, dynamic>.from(jsonDecode(rKonuk.body)) : <String, dynamic>{};
        setState(() => aktifKonuklar = yeniKonuklar);
        if (!widget.yayinci) {
          final benOnaylandim = yeniKonuklar.containsKey(widget.kullanici);
          if (benOnaylandim && !konukModu) _konukRoluneGec();
          else if (!benOnaylandim && konukModu) _konukluktanCik();
        }
      }
      if (widget.yayinci) {
        final rOdalar = await http.get(Uri.parse("$dbUrl/odalar.json"));
        if (rOdalar.statusCode == 200 && rOdalar.body != "null" && mounted) {
          final list = (jsonDecode(rOdalar.body) as Map).values.map((e) => Map<String, dynamic>.from(e)).where((o) => o["yayinci"] != widget.kullanici).toList();
          setState(() => digerYayincilar = list);
        } else if (mounted) {
          setState(() => digerYayincilar = []);
        }
        final rDavet = await http.get(Uri.parse("$dbUrl/yayin_davet/${widget.kullanici}.json"));
        if (rDavet.statusCode == 200 && mounted) {
          if (rDavet.body != "null") {
            final d = Map<String, dynamic>.from(jsonDecode(rDavet.body));
            if (gelenDavet == null) {
              setState(() => gelenDavet = d);
              _gelenDavetPenceresi(d);
            }
          } else {
            setState(() => gelenDavet = null);
          }
        }
      }
    } catch (_) {}
  }

  void _gelenDavetPenceresi(Map<String, dynamic> d) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("🎥 Ortak Yayın Daveti", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
        content: Text("@${d["kimden"]} seni canlı yayınına davet ediyor! Katılmak ister misin?", style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () async {
              await http.delete(Uri.parse("$dbUrl/yayin_davet/${widget.kullanici}.json"));
              setState(() => gelenDavet = null);
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text("Reddet", style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              await http.delete(Uri.parse("$dbUrl/yayin_davet/${widget.kullanici}.json"));
              await http.put(Uri.parse("$dbUrl/oda_konuklar/${d["odaId"]}/${widget.kullanici}.json"), body: jsonEncode({"ad": widget.kullanici}));
              if (mounted) {
                Navigator.pop(ctx);
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => YayinEkrani(
                  kullanici: widget.kullanici,
                  odaAdi: d["odaId"],
                  yayinciAdi: d["kimden"],
                  jeton: jeton,
                  yayinci: false,
                  baslik: d["baslik"] ?? "Ortak Canlı Yayın 🔥",
                )));
              }
            },
            child: const Text("KATIL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _basla() async {
    setState(() => baglaniyor = true);
    try {
      baslangicZamani = DateTime.now();
      final res = await http.get(Uri.parse("$tokenApi/rtc/${widget.odaAdi}/publisher/uid/1")).timeout(const Duration(seconds: 60));
      final tok = jsonDecode(res.body)["rtcToken"];
      await _engine.joinChannel(token: tok, channelId: widget.odaAdi, uid: 1, options: const ChannelMediaOptions(clientRoleType: ClientRoleType.clientRoleBroadcaster, channelProfile: ChannelProfileType.channelProfileLiveBroadcasting));
      await http.put(Uri.parse("$dbUrl/odalar/${widget.odaAdi}.json"), body: jsonEncode({"odaId": widget.odaAdi, "yayinci": widget.kullanici, "baslik": bCtrl.text, "ulke": yayinUlkesi}));
      await _yaz("SİSTEM", "@${widget.kullanici} '${bCtrl.text}' odasını açtı!");
      t = Timer.periodic(const Duration(seconds: 1), (_) => _cek());
    } catch (_) { setState(() => baglaniyor = false); }
  }

  void _konukYonetimPenceresi() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("Çoklu Kamera & Konuk Yönetimi", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          if (digerYayincilar.isNotEmpty) ...[
            const Align(alignment: Alignment.centerLeft, child: Text("🔴 Şu An Yayında Olanlar (Davet Et)", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 13))),
            ...digerYayincilar.map((dy) => ListTile(
              leading: const Icon(Icons.live_tv, color: Colors.redAccent),
              title: Text("@${dy["yayinci"]}", style: const TextStyle(color: Colors.white)),
              subtitle: Text("${dy["baslik"]}", style: const TextStyle(color: Colors.white54, fontSize: 12)),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: () async {
                  await http.put(Uri.parse("$dbUrl/yayin_davet/${dy["yayinci"]}.json"), body: jsonEncode({"kimden": widget.kullanici, "odaId": widget.odaAdi, "baslik": bCtrl.text}));
                  if (mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("@${dy["yayinci"]} yayıncısına davet gönderildi!")));
                  }
                },
                child: const Text("DAVET ET", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            )),
            const Divider(color: Colors.white24),
          ],
          if (istekler.isEmpty && aktifKonuklar.isEmpty && digerYayincilar.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text("Henüz konuk isteği veya aktif başka yayıncı yok.", style: TextStyle(color: Colors.white54))),
          ...istekler.entries.map((e) => ListTile(
            leading: const Icon(Icons.person_add, color: Colors.orange),
            title: Text("@${e.key}", style: const TextStyle(color: Colors.white)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () async {
                await http.put(Uri.parse("$dbUrl/oda_konuklar/${widget.odaAdi}/${e.key}.json"), body: jsonEncode(e.value));
                await http.delete(Uri.parse("$dbUrl/oda_istek/${widget.odaAdi}/${e.key}.json"));
                if (mounted) Navigator.pop(ctx);
                _cek();
              },
              child: const Text("YAYINA AL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )),
          ...aktifKonuklar.entries.map((e) => ListTile(
            leading: const Icon(Icons.videocam, color: Colors.greenAccent),
            title: Text("@${e.key} (Yayında)", style: const TextStyle(color: Colors.greenAccent)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await http.delete(Uri.parse("$dbUrl/oda_konuklar/${widget.odaAdi}/${e.key}.json"));
                if (mounted) Navigator.pop(ctx);
                _cek();
              },
              child: const Text("ÇIKAR", style: TextStyle(color: Colors.white)),
            ),
          )),
        ]),
      ),
    );
  }

  void _yayiniBitir() {
    if (widget.yayinci && yayinda) {
      final sure = baslangicZamani != null ? DateTime.now().difference(baslangicZamani!).inSeconds : 0;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => YayinOzetEkrani(kullanici: widget.kullanici, sureSn: sure, begeni: begeniSayisi, kazanilan: kazanilanJeton, kalanJeton: jeton)));
    } else {
      Navigator.pop(context, jeton);
    }
  }

  void _hediye() {
    String taraf = "kirmizi";
    final list = [{"ad": "☕ Çay", "b": 50}, {"ad": "🌹 Gül", "b": 100}, {"ad": "🇹🇷 Kahve", "b": 250}, {"ad": "🦁 Aslan", "b": 1000}];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (pkAktif)
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                ChoiceChip(selectedColor: Colors.red, label: Text("🔴 @${widget.yayinciAdi}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), selected: taraf == "kirmizi", onSelected: (_) => setModal(() => taraf = "kirmizi")),
                const SizedBox(width: 10),
                ChoiceChip(selectedColor: Colors.blue, label: const Text("🔵 Rakip / Konuk", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), selected: taraf == "mavi", onSelected: (_) => setModal(() => taraf = "mavi")),
              ]),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: list.map((x) => ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.black54, side: const BorderSide(color: Colors.orange)),
              onPressed: () async {
                final int b = x["b"] as int;
                if (jeton >= b) {
                  setState(() { jeton -= b; kazanilanJeton += b; });
                  Navigator.pop(ctx);
                  _kalpGonder();
                  if (pkAktif) {
                    if (taraf == "kirmizi") await http.patch(Uri.parse("$dbUrl/oda_pk/${widget.odaAdi}.json"), body: jsonEncode({"kirmizi": pkKirmizi + b}));
                    else await http.patch(Uri.parse("$dbUrl/oda_pk/${widget.odaAdi}.json"), body: jsonEncode({"mavi": pkMavi + b}));
                  }
                  final etiket = pkAktif ? (taraf == "kirmizi" ? "🔴 Kırmızı'ya" : "🔵 Mavi'ye") : "";
                  _yaz("🎁 HEDİYE", "@${widget.kullanici} $etiket ${x["ad"]} ($b JTN) gönderdi!", h: true);
                }
              },
              child: Text("${x["ad"]} (${x["b"]} JTN)", style: const TextStyle(color: Colors.white)),
            )).toList()),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    t?.cancel();
    if (widget.yayinci) {
      http.delete(Uri.parse("$dbUrl/odalar/${widget.odaAdi}.json"));
      http.delete(Uri.parse("$dbUrl/oda_sohbet/${widget.odaAdi}.json"));
      http.delete(Uri.parse("$dbUrl/oda_istek/${widget.odaAdi}.json"));
      http.delete(Uri.parse("$dbUrl/oda_konuklar/${widget.odaAdi}.json"));
      http.delete(Uri.parse("$dbUrl/oda_pk/${widget.odaAdi}.json"));
    } else {
      http.delete(Uri.parse("$dbUrl/oda_istek/${widget.odaAdi}/${widget.kullanici}.json"));
      http.delete(Uri.parse("$dbUrl/oda_konuklar/${widget.odaAdi}/${widget.kullanici}.json"));
    }
    _engine.leaveChannel();
    _efektTimer?.cancel();
    _engine.release();
    super.dispose();
  }

  Widget _pkGucCubugu() {
    final toplam = pkKirmizi + pkMavi;
    final double oran = toplam == 0 ? 0.5 : (pkKirmizi / toplam).clamp(0.12, 0.88);
    final kalanSn = max(0, (pkBitisMs - DateTime.now().millisecondsSinceEpoch) ~/ 1000);
    final dk = (kalanSn ~/ 60).toString().padLeft(2, '0');
    final sn = (kalanSn % 60).toString().padLeft(2, '0');
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text("🔴 $pkKirmizi JTN", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12)),
Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(8)), child: Text("⚔️ PK $dk:$sn", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11))),
Text("$pkMavi JTN 🔵", style: const TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold, fontSize: 12)),
]),
const SizedBox(height: 5),
ClipRRect(borderRadius: BorderRadius.circular(6), child: SizedBox(height: 10, child: Row(children: [
Expanded(flex: (oran * 100).round(), child: Container(color: Colors.red)),
Expanded(flex: ((1 - oran) * 100).round(), child: Container(color: Colors.blue)),
]))),
]),
);
}

Widget _cokluKameraEkrani() {
Widget anaYayinci;
final konukPencereleri = <Widget>[];
if (widget.yayinci) {
      anaYayinci = hazir && cam
          ? AgoraVideoView(controller: VideoViewController(rtcEngine: _engine, canvas: const VideoCanvas(uid: 0)))
          : Container(color: const Color(0xFF1E293B), child: const Center(child: Icon(Icons.videocam_off, color: Colors.white38, size: 70)));
      for (final uid in uzakKullanicilar) {
konukPencereleri.add(AgoraVideoView(controller: VideoViewController.remote(rtcEngine: _engine, canvas: VideoCanvas(uid: uid), connection: RtcConnection(channelId: widget.odaAdi))));
}
} else {
anaYayinci = uzakKullanicilar.contains(1)
? AgoraVideoView(controller: VideoViewController.remote(rtcEngine: _engine, canvas: const VideoCanvas(uid: 1), connection: RtcConnection(channelId: widget.odaAdi)))
: const Center(child: Text("Yayıncı görüntüsü bekleniyor...", style: TextStyle(color: Colors.white70)));
if (konukModu) {
konukPencereleri.add(hazir && cam
? AgoraVideoView(controller: VideoViewController(rtcEngine: _engine, canvas: const VideoCanvas(uid: 0)))
: Container(color: const Color(0xFF1E293B), child: const Center(child: Icon(Icons.videocam_off, color: Colors.white38, size: 30))));
}
for (final uid in uzakKullanicilar) {
if (uid != 1) konukPencereleri.add(AgoraVideoView(controller: VideoViewController.remote(rtcEngine: _engine, canvas: VideoCanvas(uid: uid), connection: RtcConnection(channelId: widget.odaAdi))));
}
}
return Stack(fit: StackFit.expand, children: [
anaYayinci,
if (konukPencereleri.isNotEmpty)
Positioned(
right: 12,
bottom: 195,
child: Column(mainAxisSize: MainAxisSize.min, children: konukPencereleri.map((kWidget) => Container(
width: 108,
height: 152,
margin: const EdgeInsets.only(bottom: 8),
decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.orange, width: 2), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 8)]),
child: ClipRRect(borderRadius: BorderRadius.circular(12), child: kWidget),
)).toList()),
),
]);
}

@override
Widget build(BuildContext context) {
final bool kameraSahibi = widget.yayinci || konukModu;
return Scaffold(
backgroundColor: Colors.black,
body: GestureDetector(
onDoubleTap: _kalpGonder,
child: Stack(children: [
_cokluKameraEkrani(),
          if (seciliFiltre != "Doğal")
            IgnorePointer(
              child: Container(
                color: seciliFiltre == "🌸 Pembe Rüya"
                    ? Colors.pinkAccent.withOpacity(0.18)
                    : (seciliFiltre == "☀️ Altın Saat"
                        ? Colors.orange.withOpacity(0.20)
                        : (seciliFiltre == "❄️ Buz Mavisi"
                            ? Colors.cyanAccent.withOpacity(0.16)
                            : Colors.black.withOpacity(0.35))),
              ),
            ),
          
          _sahneEfektKatmani(context),
          SafeArea(child: Padding(padding: const EdgeInsets.all(10), child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    if (yayinda) Chip(backgroundColor: Colors.red, label: Text("● ❤️ $begeniSayisi", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)))
                    else IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: _yayiniBitir),
                    if (!widget.yayinci)
                      Padding(padding: const EdgeInsets.only(left: 4), child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: takipEdiyor ? Colors.white24 : Colors.orange, minimumSize: const Size(60, 28)), onPressed: _takipEt, child: Text(takipEdiyor ? "Takip" : "+ Takip", style: TextStyle(color: takipEdiyor ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 11)))),
                  ]),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    if (widget.yayinci && yayinda) IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34, minHeight: 34), icon: Icon(Icons.flash_on, color: pkAktif ? Colors.redAccent : Colors.orange), onPressed: _pkBaslatVeyaBitir),
                    if (widget.yayinci && yayinda)
                      Stack(children: [
                        IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34, minHeight: 34), icon: const Icon(Icons.group_add, color: Colors.orange), onPressed: _konukYonetimPenceresi),
                        if (istekler.isNotEmpty) Positioned(right: 2, top: 2, child: CircleAvatar(radius: 7, backgroundColor: Colors.red, child: Text("${istekler.length}", style: const TextStyle(color: Colors.white, fontSize: 9)))),
                      ]),
                    if (kameraSahibi) IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34, minHeight: 34), icon: Icon(yayinMuzikCaliniyor ? Icons.stop_circle : Icons.music_note, color: yayinMuzikCaliniyor ? Colors.greenAccent : Colors.cyanAccent), onPressed: yayinMuzikCaliniyor ? _yayinMuzikDurdur : _yayinRadyoVeMp3Menusu),
                    if (kameraSahibi) IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34, minHeight: 34), icon: const Icon(Icons.auto_fix_high, color: Colors.pinkAccent), onPressed: _guzellikVeFiltreMenusu),
                    if (kameraSahibi) IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34, minHeight: 34), icon: const Icon(Icons.cameraswitch, color: Colors.white), onPressed: () => _engine.switchCamera()),
                    if (yayinda) Container(margin: const EdgeInsets.symmetric(horizontal: 2), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(12)), child: Text("🪙 $jeton", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11))),
                    if (yayinda) IconButton(padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 34, minHeight: 34), icon: const Icon(Icons.power_settings_new, color: Colors.red), onPressed: _yayiniBitir),
                  ]),
                ],
              ),
              if (pkAktif && yayinda) _pkGucCubugu(),
]),
if (widget.yayinci && !yayinda)
Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(16)), child: Column(children: [
DropdownButtonFormField<String>(
                  value: yayinUlkesi,
                  dropdownColor: const Color(0xFF1E293B),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  decoration: const InputDecoration(labelText: "Yayın Ülkesi", border: OutlineInputBorder()),
                  items: ["🇹🇷 Türkiye", "🇦🇿 Azerbaycan", "🇩🇪 Almanya", "🇷🇺 Rusya", "🇺🇸 Global"]
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (v) { if (v != null) setState(() => yayinUlkesi = v); },
                ),
                const SizedBox(height: 10),
                TextField(controller: bCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Oda Başlığı", border: OutlineInputBorder())),
const SizedBox(height: 10),
SizedBox(width: double.infinity, height: 46, child: ElevatedButton(
style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
onPressed: baglaniyor ? null : _basla,
child: baglaniyor ? const Text("ODA AÇILIYOR...", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)) : const Text("YAYINA BAŞLA", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
)),
]))
else
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(6)), child: Text(bCtrl.text, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12))),
if (!widget.yayinci && !konukModu)
ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: istekGonderildi ? Colors.white24 : Colors.green), icon: const Icon(Icons.video_call, color: Colors.white, size: 18), label: Text(istekGonderildi ? "İstek Bekleniyor" : "Konuk Ol", style: const TextStyle(color: Colors.white, fontSize: 12)), onPressed: istekGonderildi ? null : _konukIstegiGonder),
if (konukModu)
ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: _konukluktanCik, child: const Text("Konukluktan Çık", style: TextStyle(color: Colors.white, fontSize: 12))),
]),
SizedBox(height: 110, child: ListView.builder(itemCount: sohbet.length, itemBuilder: (c, i) {
final x = sohbet[i]; final h = x["h"] == true;
return Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: h ? Colors.orange : Colors.black54, borderRadius: BorderRadius.circular(8)), child: Text("${x["k"]}: ${x["m"]}", style: TextStyle(color: h ? Colors.black : Colors.white)));
})),
Row(children: [
Expanded(child: TextField(controller: mCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: "Yorum yaz...", isDense: true))),
IconButton(icon: const Icon(Icons.send, color: Colors.orange), onPressed: () { if (mCtrl.text.isNotEmpty) { final m = mCtrl.text; mCtrl.clear(); _yaz("${vipRozet(jeton)} @${widget.kullanici}", m); } }),
IconButton(icon: const Icon(Icons.favorite, color: Colors.redAccent), onPressed: _kalpGonder),
ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), onPressed: _hediye, child: const Text("🎁", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
]),
]),
]))),
]),
),
);
}
}

class YayinOzetEkrani extends StatelessWidget {
final String kullanici;
final int sureSn, begeni, kazanilan, kalanJeton;
const YayinOzetEkrani({super.key, required this.kullanici, required this.sureSn, required this.begeni, required this.kazanilan, required this.kalanJeton});

@override
Widget build(BuildContext context) {
final dk = (sureSn ~/ 60).toString().padLeft(2, '0');
final sn = (sureSn % 60).toString().padLeft(2, '0');
return Scaffold(
backgroundColor: const Color(0xFF0F172A),
body: SafeArea(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
const Icon(Icons.emoji_events, color: Colors.orange, size: 72),
const SizedBox(height: 12),
const Text("YAYIN SONA ERDİ", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
Text("@$kullanici", style: const TextStyle(color: Colors.orange)),
const SizedBox(height: 24),
Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(18)), child: Column(children: [
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("⏱ Süre:", style: TextStyle(color: Colors.white70)), Text("$dk:$sn", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
const Divider(color: Colors.white12, height: 24),
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("❤️ Beğeni:", style: TextStyle(color: Colors.white70)), Text("$begeni", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))]),
const Divider(color: Colors.white12, height: 24),
Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("🪙 Hediye:", style: TextStyle(color: Colors.white70)), Text("$kazanilan JTN", style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))]),
])),
const SizedBox(height: 24),
SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
onPressed: () => Navigator.pop(context, kalanJeton),
child: const Text("ANA SAYFAYA DÖN", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
)),
]))),
);
}
}

class SesliOdaEkrani extends StatefulWidget {
  final String kullanici;
  final String odaAdi;
  final String kurucu;
  final String baslik;
  final int jeton;
  final bool kurucuMu;
  const SesliOdaEkrani({super.key, required this.kullanici, required this.odaAdi, required this.kurucu, required this.baslik, required this.jeton, required this.kurucuMu});
  @override
  State<SesliOdaEkrani> createState() => _SesliOdaEkraniState();
}

class _SesliOdaEkraniState extends State<SesliOdaEkrani> {
  late RtcEngine _engine;
  bool baglandi = false, micAcik = true, muzikCaliniyor = false;
  String aktifIstasyon = "";
  int? koltukNo;
  late int jeton;
  Map<String, dynamic> koltuklar = {};
  List<Map<String, dynamic>> digerSesliOdalar = [];
  Map<String, dynamic>? gelenSesDavet;
  List<Map<String, dynamic>> sohbet = [];
  final mCtrl = TextEditingController();
  Timer? t;

  @override
  void initState() {
    super.initState();
    jeton = widget.jeton;
    _init();
  }

  Future<void> _init() async {
    await [Permission.microphone].request();
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(appId: appId));
    await _engine.disableVideo();
    await _engine.enableAudio();
    final uid = widget.kurucuMu ? 1 : (200 + Random().nextInt(700));
    final rolStr = widget.kurucuMu ? "publisher" : "subscriber";
    final rol = widget.kurucuMu ? ClientRoleType.clientRoleBroadcaster : ClientRoleType.clientRoleAudience;
    try {
      final res = await http.get(Uri.parse("$tokenApi/rtc/${widget.odaAdi}/$rolStr/uid/$uid")).timeout(const Duration(seconds: 60));
      final tok = jsonDecode(res.body)["rtcToken"];
      await _engine.setChannelProfile(ChannelProfileType.channelProfileLiveBroadcasting);
    await _engine.setAudioProfile(profile: AudioProfileType.audioProfileMusicHighQuality, scenario: AudioScenarioType.audioScenarioChatroom);
    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _engine.enableAudio();
    await _engine.setEnableSpeakerphone(true);
      if (widget.kurucuMu) {
        final uRes = await http.get(Uri.parse("$dbUrl/kullanicilar/${widget.kullanici}.json"));
        String av = "";
        if (uRes.statusCode == 200 && uRes.body != "null") {
          av = (jsonDecode(uRes.body)["avatarUrl"] ?? "").toString();
        }
        final k1Data = {"ad": widget.kullanici, "avatarUrl": av};
        await http.put(
          Uri.parse("$dbUrl/sesli_odalar/${widget.odaAdi}/koltuklar/k1.json"),
          body: jsonEncode(k1Data),
        );
        if (mounted) setState(() => koltuklar["k1"] = k1Data);
      }
    await _engine.joinChannel(
      token: tok,
      channelId: widget.odaAdi,
      uid: uid,
      options: const ChannelMediaOptions(
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
      ),
    );
    await _engine.setEnableSpeakerphone(true);
      if (widget.kurucuMu) {
        await http.put(Uri.parse("$dbUrl/sesli_odalar/${widget.odaAdi}.json"), body: jsonEncode({"odaId": widget.odaAdi, "kurucu": widget.kurucu, "baslik": widget.baslik}));
        await _koltugaOtur(1);
        await _yaz("SİSTEM", "@${widget.kullanici} sesli sohbet odasını başlattı! 🎙️");
      }
      if (mounted) setState(() => baglandi = true);
      _cek();
      t = Timer.periodic(const Duration(seconds: 2), (_) => _cek());
    } catch (_) {}
  }

  Future<void> _muzikBaslat(String ad, String url) async {
    try {
      await _engine.setEnableSpeakerphone(true);
      await _engine.stopAudioMixing();
      await _engine.startAudioMixing(
        filePath: url,
        loopback: false,
        cycle: -1,
      );
      await _engine.adjustAudioMixingVolume(85);
      await _engine.adjustAudioMixingPlayoutVolume(85);
      await _engine.adjustAudioMixingPublishVolume(85);
      setState(() { muzikCaliniyor = true; aktifIstasyon = ad; });
      _yaz("🎵 RADYO / MÜZİK", "@${widget.kullanici} yayına $ad açtı!");
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Yayın başlatılamadı: $e")));
    }
  }

  Future<void> _muzikDurdur() async {
    await _engine.stopAudioMixing();
    setState(() { muzikCaliniyor = false; aktifIstasyon = ""; });
  }

  void _radyoMenusu() {
    final linkCtrl = TextEditingController();
    final kanallar = [
      {"ad": "🇹🇷 Kral FM (Arabesk)", "url": "https://" + "ssldyg.radyotvonline" + ".com/smil/smil:kralfm.smil/playlist.m3u8"},
      {"ad": "🇹🇷 Radyo Arabesk TR", "url": "https://" + "yayin.radyoarabesk" + ".com.tr:8000/stream"},
      {"ad": "🇹🇷 Damar FM", "url": "https://" + "yayin.damarfm" + ".com:8080/;stream.mp3"},
      {"ad": "🇹🇷 Fenomen Türk", "url": "https://" + "listen.radyofenomen" + ".com/fenomenturk/128/icecast.audio"},
      {"ad": "🇦🇿 Azerbaycan Araz FM", "url": "https://" + "s39.myradiostream" + ".com:5498/listen.mp3"},
      {"ad": "🇩🇪 Almanya BigFM", "url": "https://" + "streams.bigfm" + ".de/bigfm-deutschland-128-mp3"},
      {"ad": "🇷🇺 Rusya Europa Plus", "url": "https://" + "ep128.hostingradio" + ".ru:8030/ep128"},
      {"ad": "🇺🇸 Global Dance / Hit", "url": "https://" + "listen.powerapp" + ".com.tr/powerfm/mpeg/icecast.audio"},
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A1A),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("🎵 Canlı Radyo & Arka Plan Müziği", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          ...kanallar.map((k) => ListTile(
            leading: const Icon(Icons.radio, color: Colors.orange),
            title: Text(k["ad"]!, style: const TextStyle(color: Colors.white)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () {
                Navigator.pop(ctx);
                _muzikBaslat(k["ad"]!, k["url"]!);
              },
              child: const Text("ÇAL", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          )),
          const Divider(color: Colors.white12),
          Row(children: [
            Expanded(child: TextField(controller: linkCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: "Özel MP3 / Radyo URL yapıştır...", isDense: true))),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () {
                if (linkCtrl.text.trim().startsWith("http")) {
                  Navigator.pop(ctx);
                  _muzikBaslat("Özel Müzik Yayını", linkCtrl.text.trim());
                }
              },
              child: const Text("BAŞLAT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ]),
        ]),
      ),
    );
  }

  Future<void> _koltugaOtur(int no) async {
    final mevcut = koltuklar["k$no"];
    if (mevcut != null && mevcut["ad"] == widget.kullanici) {
      await http.delete(Uri.parse("$dbUrl/sesli_odalar/${widget.odaAdi}/koltuklar/k$no.json"));
      if (mounted) setState(() => koltuklar.remove("k$no"));
      return;
    }
    if (mevcut == null) {
      final uRes = await http.get(Uri.parse("$dbUrl/kullanicilar/${widget.kullanici}.json"));
      String av = "";
      if (uRes.statusCode == 200 && uRes.body != "null") {
        av = (jsonDecode(uRes.body)["avatarUrl"] ?? "").toString();
      }
      final yeniKisi = {"ad": widget.kullanici, "avatarUrl": av};
      await http.put(
        Uri.parse("$dbUrl/sesli_odalar/${widget.odaAdi}/koltuklar/k$no.json"),
        body: jsonEncode(yeniKisi),
      );
      if (mounted) setState(() => koltuklar["k$no"] = yeniKisi);
      try {
        await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
        await _engine.enableLocalAudio(true);
      } catch (_) {}
    }
  }

  Future<void> _koltuktanKalk() async {
    if (koltukNo == null) return;
    await http.delete(Uri.parse("$dbUrl/sesli_koltuklar/${widget.odaAdi}/k$koltukNo.json"));
    await _engine.setClientRole(role: ClientRoleType.clientRoleAudience);
    setState(() => koltukNo = null);
  }

  Future<void> _yaz(String k, String m, {bool h = false}) async {
    await http.post(Uri.parse("$dbUrl/sesli_sohbet/${widget.odaAdi}.json"), body: jsonEncode({"k": k, "m": m, "h": h}));
    _cek();
  }

  Future<void> _cek() async {
    try {
      final r1 = await http.get(Uri.parse("$dbUrl/sesli_koltuklar/${widget.odaAdi}.json"));
      if (r1.statusCode == 200 && mounted) {
        setState(() => koltuklar = r1.body != "null" ? Map<String, dynamic>.from(jsonDecode(r1.body)) : {});
      }
      final r2 = await http.get(Uri.parse("$dbUrl/sesli_sohbet/${widget.odaAdi}.json"));
      if (r2.statusCode == 200 && r2.body != "null" && mounted) {
        setState(() => sohbet = (jsonDecode(r2.body) as Map).values.map((e) => Map<String, dynamic>.from(e)).toList());
      }
      if (widget.kurucuMu) {
        final rOdalar = await http.get(Uri.parse("$dbUrl/sesli_odalar.json"));
        if (rOdalar.statusCode == 200 && rOdalar.body != "null" && mounted) {
          final list = (jsonDecode(rOdalar.body) as Map).values.map((e) => Map<String, dynamic>.from(e)).where((o) => o["kurucu"] != widget.kullanici).toList();
          setState(() => digerSesliOdalar = list);
        } else if (mounted) {
          setState(() => digerSesliOdalar = []);
        }
        final rDavet = await http.get(Uri.parse("$dbUrl/sesli_davet/${widget.kullanici}.json"));
        if (rDavet.statusCode == 200 && mounted) {
          if (rDavet.body != "null") {
            final d = Map<String, dynamic>.from(jsonDecode(rDavet.body));
            if (gelenSesDavet == null) {
              setState(() => gelenSesDavet = d);
              _sesDavetPenceresi(d);
            }
          } else {
            setState(() => gelenSesDavet = null);
          }
        }
      }
    } catch (_) {}
  }

  void _sesDavetPenceresi(Map<String, dynamic> d) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text("🎙️ Sesli Oda Daveti", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
        content: Text("@${d["kimden"]} seni sesli sohbet odasına davet ediyor! Katılmak ister misin?", style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () async {
              await http.delete(Uri.parse("$dbUrl/sesli_davet/${widget.kullanici}.json"));
              setState(() => gelenSesDavet = null);
              if (mounted) Navigator.pop(ctx);
            },
            child: const Text("Reddet", style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              await http.delete(Uri.parse("$dbUrl/sesli_davet/${widget.kullanici}.json"));
              if (mounted) {
                Navigator.pop(ctx);
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SesliOdaEkrani(
                  kullanici: widget.kullanici,
                  odaAdi: d["odaId"],
                  kurucu: d["kimden"],
                  baslik: d["baslik"] ?? "Ortak Sesli Sohbet 🎙️",
                  jeton: jeton,
                  kurucuMu: false,
                )));
              }
            },
            child: const Text("KATIL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _sesliDavetMenusu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text("🎙️ Aktif Sesli Yayıncıları Davet Et", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          if (digerSesliOdalar.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text("Şu an açık başka sesli oda bulunmuyor.", style: TextStyle(color: Colors.white54))),
          ...digerSesliOdalar.map((so) => ListTile(
            leading: const Icon(Icons.mic, color: Colors.purpleAccent),
            title: Text("@${so["kurucu"]}", style: const TextStyle(color: Colors.white)),
            subtitle: Text("${so["baslik"]}", style: const TextStyle(color: Colors.white54, fontSize: 12)),
            trailing: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              onPressed: () async {
                await http.put(Uri.parse("$dbUrl/sesli_davet/${so["kurucu"]}.json"), body: jsonEncode({"kimden": widget.kullanici, "odaId": widget.odaAdi, "baslik": widget.baslik}));
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text("@${so["kurucu"]} yayıncısına sesli davet gönderildi!")));
                }
              },
              child: const Text("DAVET ET", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          )),
        ]),
      ),
    );
  }

  void _hediye() {
    final list = [{"ad": "☕ Çay", "b": 50}, {"ad": "🌹 Gül", "b": 100}, {"ad": "🇹🇷 Kahve", "b": 250}, {"ad": "🦁 Aslan", "b": 1000}];
    showModalBottomSheet(context: context, backgroundColor: const Color(0xFF1A1A1A), builder: (_) => Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(spacing: 8, runSpacing: 8, children: list.map((x) => ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: Colors.black54, side: const BorderSide(color: Colors.orange)),
        onPressed: () {
          final int b = x["b"] as int;
          if (jeton >= b) { setState(() => jeton -= b); Navigator.pop(context); _yaz("🎁 HEDİYE", "@${widget.kullanici} ${x["ad"]} ($b JTN) gönderdi!", h: true); }
        },
        child: Text("${x["ad"]} (${x["b"]} JTN)", style: const TextStyle(color: Colors.white)),
      )).toList()),
    ));
  }

  @override
  void dispose() {
    t?.cancel();
    if (widget.kurucuMu) {
      http.delete(Uri.parse("$dbUrl/sesli_odalar/${widget.odaAdi}.json"));
      http.delete(Uri.parse("$dbUrl/sesli_koltuklar/${widget.odaAdi}.json"));
      http.delete(Uri.parse("$dbUrl/sesli_sohbet/${widget.odaAdi}.json"));
    } else if (koltukNo != null) {
      http.delete(Uri.parse("$dbUrl/sesli_koltuklar/${widget.odaAdi}/k$koltukNo.json"));
    }
    _engine.leaveChannel();
    _engine.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      body: SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text("🎙️ ${widget.baslik}", style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
          if (widget.kurucuMu)
            IconButton(icon: const Icon(Icons.person_add_alt_1, color: Colors.orange), onPressed: _sesliDavetMenusu),
          Chip(backgroundColor: Colors.orange, label: Text("🪙 $jeton", style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
          IconButton(icon: const Icon(Icons.power_settings_new, color: Colors.red), onPressed: () => Navigator.pop(context, jeton)),
        ]),
        const SizedBox(height: 16),
        GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.92),
            itemCount: 6,
            itemBuilder: (c, i) {
              final no = i + 1;
              final kisi = koltuklar["k$no"];
              final dolu = kisi != null;
              final avatar = dolu ? (kisi["avatarUrl"] ?? "").toString() : "";
              return GestureDetector(
                onTap: () => _koltugaOtur(no),
                child: Container(
                  decoration: BoxDecoration(
                    color: dolu ? const Color(0xFF1E1B4B) : const Color(0xFF141B29),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: dolu ? Colors.orange : Colors.white12, width: 1.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 25,
                            backgroundColor: dolu ? Colors.deepPurple : Colors.white10,
                            backgroundImage: avatar.startsWith("http") ? NetworkImage(avatar) : null,
                            child: !avatar.startsWith("http")
                                ? Icon(dolu ? Icons.mic : Icons.mic, color: Colors.amber, color: dolu ? Colors.white : Colors.orange, size: 24)
                                : null,
                          ),
                          if (dolu && avatar.startsWith("http"))
                            const CircleAvatar(
                              radius: 8,
                              backgroundColor: Colors.green,
                              child: Icon(Icons.mic, color: Colors.white, size: 10),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        dolu ? "@${kisi["ad"]}" : "Koltuk $no",
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: dolu ? Colors.orangeAccent : Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        if (koltukNo != null)
          Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: micAcik ? Colors.green : Colors.red),
              icon: Icon(micAcik ? Icons.mic : Icons.mic_off, color: Colors.white),
              label: Text(micAcik ? "Mikrofon Açık" : "Sessizde", style: const TextStyle(color: Colors.white)),
              onPressed: () {
                setState(() => micAcik = !micAcik);
                _engine.muteLocalAudioStream(!micAcik);
              },
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: muzikCaliniyor ? Colors.deepPurple : Colors.orange),
              icon: Icon(muzikCaliniyor ? Icons.stop_circle : Icons.radio, color: muzikCaliniyor ? Colors.white : Colors.black),
              label: Text(muzikCaliniyor ? "Durdur ($aktifIstasyon)" : "Radyo / Müzik", style: TextStyle(color: muzikCaliniyor ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
              onPressed: muzikCaliniyor ? _muzikDurdur : _radyoMenusu,
            ),
            if (!widget.kurucuMu)
              OutlinedButton(onPressed: _koltuktanKalk, child: const Text("Koltuktan Kalk", style: TextStyle(color: Colors.orange))),
          ]),
        const SizedBox(height: 10),
        Expanded(child: ListView.builder(itemCount: sohbet.length, itemBuilder: (c, i) {
          final x = sohbet[i]; final h = x["h"] == true;
          return Container(margin: const EdgeInsets.only(top: 4), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: h ? Colors.orange : Colors.black45, borderRadius: BorderRadius.circular(10)), child: Text("${x["k"]}: ${x["m"]}", style: TextStyle(color: h ? Colors.black : Colors.white)));
        })),
        Row(children: [
          Expanded(child: TextField(controller: mCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: "Sesli odaya yaz...", isDense: true))),
          IconButton(icon: const Icon(Icons.send, color: Colors.orange), onPressed: () { if (mCtrl.text.isNotEmpty) { final m = mCtrl.text; mCtrl.clear(); _yaz("${vipRozet(jeton)} @${widget.kullanici}", m); } }),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange), onPressed: _hediye, child: const Text("🎁", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
        ]),
      ]))),
    );
  }
}
