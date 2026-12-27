import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

void main() => runApp(const MaterialApp(
    title: 'ArenaKu', debugShowCheckedModeBanner: false, home: ArenaKu()));

// Diisi saat build: --dart-define=APLIKASI=penyewa atau mitra
const aplikasi = String.fromEnvironment('APLIKASI', defaultValue: 'penyewa');

class ArenaKu extends StatefulWidget {
  const ArenaKu({super.key});
  @override
  State<ArenaKu> createState() => _ArenaKuState();
}

class _ArenaKuState extends State<ArenaKu> {
  late final WebViewController web;

  @override
  void initState() {
    super.initState();
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
          onNavigationRequest: (r) {
        // Tautan luar (Google Maps) dibuka di aplikasi lain
        if (r.url.startsWith('http')) {
          launchUrl(Uri.parse(r.url), mode: LaunchMode.externalApplication);
          return NavigationDecision.prevent;
        }
        return NavigationDecision.navigate;
      }))
      ..loadFlutterAsset('assets/$aplikasi.html');

    final p = web.platform;
    if (p is AndroidWebViewController) {
      // Unggah foto lapangan dari galeri
      p.setOnShowFileSelector((_) async {
        final f = await ImagePicker().pickImage(source: ImageSource.gallery);
        return f == null ? <String>[] : [Uri.file(f.path).toString()];
      });
      // Izin lokasi untuk fitur peta
      p.setGeolocationPermissionsPromptCallbacks(onShowPrompt: (_) async {
        var izin = await Geolocator.checkPermission();
        if (izin == LocationPermission.denied) {
          izin = await Geolocator.requestPermission();
        }
        final boleh = izin == LocationPermission.always ||
            izin == LocationPermission.whileInUse;
        return GeolocationPermissionsResponse(allow: boleh, retain: false);
      });
    }
  }

  // Tombol kembali HP: mundur satu layar, keluar jika sudah di beranda
  Future<void> kembali() async {
    final r = await web.runJavaScriptReturningResult(
        "(function(){if(window.S&&(S.view!=='list'||S.sub)){back();return 1}return 0})()");
    if (r.toString() != '1') SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (keluar, _) {
          if (!keluar) kembali();
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF0B1426),
          body: SafeArea(child: WebViewWidget(controller: web)),
        ),
      );
}
