import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

// Modern Color Palette
const Color kDeepBlue = Color(0xFF1A237E);      // Deep tech blue
const Color kElectricBlue = Color(0xFF2962FF);  // Bright electric blue
const Color kCyberTeal = Color(0xFF00BFA5);     // Modern teal accent
const Color kDarkCharcoal = Color(0xFF212121);  // Dark background
const Color kLightGray = Color(0xFFF5F5F5);     // Light background
const Color kSilver = Color(0xFFE0E0E0);        // Silver/metallic

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);

  final cartProvider = CartProvider();
  cartProvider.initializeAuthListener();

  runApp(
    ChangeNotifierProvider.value(
      value: cartProvider,
      child: const MyApp(),
    ),
  );

  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartHome Hub',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kElectricBlue,
          brightness: Brightness.light,
          primary: kElectricBlue,
          onPrimary: Colors.white,
          secondary: kCyberTeal,
          background: kLightGray,
          surface: Colors.white,
          onSurface: kDarkCharcoal,
        ),
        useMaterial3: true,

        scaffoldBackgroundColor: kLightGray,

        // Modern minimalist font
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme,
        ).copyWith(
          headlineLarge: GoogleFonts.inter(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: kDeepBlue,
            letterSpacing: -0.5,
          ),
          headlineMedium: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: kDeepBlue,
            letterSpacing: -0.3,
          ),
          titleLarge: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: kDarkCharcoal,
          ),
          bodyLarge: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: kDarkCharcoal.withOpacity(0.8),
          ),
        ),

        // Elevated buttons with modern gradient effect
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kElectricBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
            shadowColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
          ),
        ),

        // Text buttons with modern style
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: kElectricBlue,
            textStyle: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          ),
        ),

        // Input fields with modern floating labels
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: kElectricBlue, width: 2.0),
          ),
          labelStyle: TextStyle(
            color: kDarkCharcoal.withOpacity(0.6),
            fontWeight: FontWeight.w500,
          ),
          floatingLabelStyle: TextStyle(
            color: kElectricBlue,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),

        // Cards with modern glassmorphism effect
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          shadowColor: kDarkCharcoal.withOpacity(0.1),
          margin: const EdgeInsets.all(8),
        ),

        // AppBar with modern transparent style
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white.withOpacity(0.95),
          foregroundColor: kDeepBlue,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: kDeepBlue,
            letterSpacing: -0.3,
          ),
          iconTheme: const IconThemeData(
            color: kDeepBlue,
            size: 26,
          ),
          surfaceTintColor: Colors.transparent,
        ),

        // Floating Action Button with modern style
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: kElectricBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: CircleBorder(),
        ),

        // Bottom Navigation Bar with modern design
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white.withOpacity(0.95),
          selectedItemColor: kElectricBlue,
          unselectedItemColor: kDarkCharcoal.withOpacity(0.6),
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),

        // Chip theme with modern rounded style
        chipTheme: ChipThemeData(
          backgroundColor: kSilver.withOpacity(0.5),
          selectedColor: kElectricBlue,
          secondarySelectedColor: kCyberTeal,
          labelStyle: GoogleFonts.inter(
            color: kDarkCharcoal,
            fontWeight: FontWeight.w500,
          ),
          secondaryLabelStyle: GoogleFonts.inter(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),

        // Divider theme
        dividerTheme: DividerThemeData(
          color: kSilver,
          thickness: 1,
          space: 0,
        ),

        // List tile theme for modern look
        listTileTheme: ListTileThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          tileColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          titleTextStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            color: kDarkCharcoal,
          ),
          subtitleTextStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w400,
            color: kDarkCharcoal.withOpacity(0.6),
          ),
        ),
      ),

      home: const AuthWrapper(),
    );
  }
}