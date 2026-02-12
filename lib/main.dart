import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MonasteroApp());
}

class MonasteroApp extends StatelessWidget {
  const MonasteroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monastero Trappiste Vitorchiano',
      theme: ThemeData(
        // Theme inspired by the monastery website (Brown/Earth tones)
        primaryColor: const Color(0xFF5D4037), // Brown
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5D4037),
          secondary: const Color(0xFFD7CCC8), // Light Brown
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF5D4037),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: kIsWeb ? const WebLandingPage() : const WebViewContainer(),
    );
  }
}

class WebLandingPage extends StatelessWidget {
  const WebLandingPage({super.key});

  Future<void> _launchSite() async {
    final Uri url = Uri.parse('https://www.trappistevitorchiano.it/');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trappiste Vitorchiano'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.public, size: 80, color: Color(0xFF5D4037)),
              const SizedBox(height: 24),
              Text(
                'Benvenuto nell\'App Web',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Per motivi di sicurezza del sito originale, la versione Web non può essere incorporata direttamente.\n\nPuoi visitare il sito completo cliccando qui sotto, oppure scarica l\'app su Android/iOS per l\'esperienza integrata.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _launchSite,
                icon: const Icon(Icons.open_in_new),
                label: const Text('Visita il Sito Ufficiale'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WebViewContainer extends StatefulWidget {
  const WebViewContainer({super.key});

  @override
  State<WebViewContainer> createState() => _WebViewContainerState();
}

class _WebViewContainerState extends State<WebViewContainer> {
  late final WebViewController _controller;
  int _selectedIndex = 0;
  bool _isLoading = true;
  bool _hasError = false;

  // URLs for the main tabs
  final List<String> _tabUrls = [
    'https://www.trappistevitorchiano.it/', // Main Site
    'https://www.preghieraallatrappa.it/vit/', // Preghiera Site
  ];

  @override
  void initState() {
    super.initState();

    // Initialize WebViewController
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
              _hasError = false;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _isLoading = false;
              _hasError = true;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            final Uri uri = Uri.parse(request.url);
            final String scheme = uri.scheme;
            final String urlLower = request.url.toLowerCase();

            // 1. Handle non-http schemes (mailto, tel, whatsapp, fb, etc.)
            if (scheme != 'http' && scheme != 'https') {
               _launchExternalUrl(request.url);
               return NavigationDecision.prevent;
            }
            
            // 2. Handle Shop/External keywords for HTTP links
            if (urlLower.contains('shop') || 
                urlLower.contains('store') || 
                urlLower.contains('cart') ||
                urlLower.contains('dallatrappapervoi') || 
                urlLower.contains('edizionitrappiste')) { 
              
              _launchExternalUrl(request.url);
              return NavigationDecision.prevent;
            }
            
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(_tabUrls[0]));
  }

  // Helper to launch external URLs
  Future<void> _launchExternalUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // Handle error silently or show snackbar
      debugPrint('Could not launch $url');
    }
  }

  // Handle Bottom Navigation Taps
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _controller.loadRequest(Uri.parse(_tabUrls[index]));
  }

  // Handle Android Back Button
  Future<bool> _onWillPop() async {
    if (await _controller.canGoBack()) {
      _controller.goBack();
      return false; // Prevent app exit
    }
    return true; // Allow app exit
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        // appBar: AppBar(
        //   title: const Text('Trappiste Vitorchiano'),
        //   actions: [
        //     // Refresh button
        //     IconButton(
        //       icon: const Icon(Icons.refresh),
        //       onPressed: () => _controller.reload(),
        //     ),
        //   ],
        // ),
        body: SafeArea(
          child: Stack(
            children: [
              // WebView
              if (!_hasError)
                WebViewWidget(controller: _controller),
              
              // Loading Indicator
              if (_isLoading)
                const Center(
                  child: CircularProgressIndicator(),
                ),
              
              // Error View
              if (_hasError)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 60, color: Colors.red),
                      const SizedBox(height: 16),
                      const Text(
                        'Errore di connessione',
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _controller.reload(),
                        child: const Text('Riprova'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Monastero',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book),
              label: 'Preghiera',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Theme.of(context).primaryColor,
          unselectedItemColor: Colors.grey,
          onTap: _onItemTapped,
          // type: BottomNavigationBarType.fixed, // Not strictly needed for 2 items
        ),
      ),
    );
  }
}
