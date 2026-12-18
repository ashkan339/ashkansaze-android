import 'package:material_ui/material_ui.dart';

import '../features/listings/data/listings_repository.dart';
import '../features/listings/presentation/home_screen.dart';

const brandNavy = Color(0xFF142D4E);
const brandGold = Color(0xFFD8A83E);

class AshkanSazehApp extends StatelessWidget {
  AshkanSazehApp({super.key}) : _repository = ListingsRepository();

  final ListingsRepository _repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'اشکان سازه',
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brandNavy,
          primary: brandNavy,
          secondary: brandGold,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F6F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: brandNavy,
          foregroundColor: Colors.white,
        ),
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(repository: _repository),
      ),
    );
  }
}
