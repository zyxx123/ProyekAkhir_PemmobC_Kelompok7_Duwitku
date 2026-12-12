import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'repositories/rate_repository.dart';
import 'repositories/transaction_repository.dart';
import 'utils/app_strings.dart';
import 'utils/app_theme.dart';
import 'views/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID'); // nama hari & bulan dalam Bahasa Indonesia
  await Hive.initFlutter(); // siapkan database lokal
  final transactionBox = await Hive.openBox<Map>(TransactionRepository.boxName);

  runApp(
    // Repository dibuat sekali di sini, lalu bisa diambil di layar mana pun
    // lewat context.read<TransactionRepository>()
    MultiProvider(
      providers: [
        Provider(create: (_) => TransactionRepository(transactionBox)),
        Provider(create: (_) => RateRepository(http.Client())),
      ],
      child: const DuwitkuApp(),
    ),
  );
}

class DuwitkuApp extends StatelessWidget {
  const DuwitkuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(), // otomatis mengikuti mode gelap HP
      // Bahasa Indonesia untuk komponen bawaan (mis. kalender pemilih tanggal)
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Warna ikon status bar mengikuti tema (Beranda menimpanya karena header-nya gelap)
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: (Theme.of(context).brightness == Brightness.light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
            .copyWith(statusBarColor: Colors.transparent),
        child: child ?? const SizedBox.shrink(),
      ),
      home: const MainShell(),
    );
  }
}
