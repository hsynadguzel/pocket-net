import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/lan_scanner/presentation/pages/lan_scanner_page.dart';
import 'features/rest_client/presentation/pages/rest_client_page.dart';
import 'features/ssl_dns_inspector/presentation/pages/ssl_dns_inspector_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const ProviderScope(child: PocketNetApp()));
}

/// Root widget for PocketNet — Offline-first Network Diagnostics & REST Client.
class PocketNetApp extends StatelessWidget {
  const PocketNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketNet',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: AppTheme.darkTheme,
      theme: AppTheme.lightTheme,
      home: const _PocketNetShell(),
    );
  }
}

class _PocketNetShell extends StatefulWidget {
  const _PocketNetShell();

  @override
  State<_PocketNetShell> createState() => _PocketNetShellState();
}

class _PocketNetShellState extends State<_PocketNetShell> {
  int _selectedIndex = 0;

  static const _destinations =
      <({String label, IconData icon, String subtitle})>[
        (
          label: 'REST Client',
          icon: Icons.http_rounded,
          subtitle: 'HTTP/HTTPS requests, timings & cURL import',
        ),
        (
          label: 'LAN Scanner',
          icon: Icons.lan_rounded,
          subtitle: 'Isolate subnet discovery, port scan & Wake-on-LAN',
        ),
        (
          label: 'SSL & DNS',
          icon: Icons.verified_user_outlined,
          subtitle: 'X.509 certificate chain & DoH record inspector',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(
              Icons.terminal_rounded,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text('PocketNet', overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                'OFFLINE-FIRST',
                style: AppTheme.monoStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
      body: switch (_selectedIndex) {
        0 => const RestClientPage(),
        1 => const LanScannerPage(),
        _ => const SslDnsInspectorPage(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          for (final item in _destinations)
            NavigationDestination(icon: Icon(item.icon), label: item.label),
        ],
      ),
    );
  }
}
