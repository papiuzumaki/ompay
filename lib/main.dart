import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/auth_pin_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/home/providers/auth_provider.dart';
import 'features/home/providers/wallet_provider.dart';
import 'features/pin/pin_confirm_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const OmPayApp());
}

class OmPayApp extends StatelessWidget {
  const OmPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
      ],
      child: MaterialApp(
        title: 'OM Pay',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.dark(
            primary: kBrand,
            surface: kSurface,
          ),
          scaffoldBackgroundColor: kBg,
          fontFamily: 'Roboto',
          useMaterial3: true,
        ),
        initialRoute: '/login',
        routes: {
          '/login':    (_) => const LoginScreen(),
          '/auth-pin': (_) => const AuthPinScreen(),
          '/home':     (_) => const HomeScreen(),
          '/pin':      (_) => const PinConfirmScreen(),
        },
      ),
    );
  }
}
