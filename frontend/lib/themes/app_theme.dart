
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

const Color primaryColor = Color(0xFF088044);
const Color backgroundColor = Colors.white;
const Color textColor = Color(0xFF1A1A1A);
const Color secondaryTextColor = Color(0xFF757575);
const Color borderColor = Color(0xFFE0E0E0);
const Color surfaceColor = Color(0xFFF8FAF9);
const Color errorColor = Color(0xFFB3261E);

final TextTheme appTextTheme = GoogleFonts.comfortaaTextTheme(
  ThemeData.light().textTheme,
).apply(
  bodyColor: textColor,
  displayColor: textColor,
);

final BorderRadius defaultRadius = BorderRadius.circular(12);

final ThemeData lightTheme = ThemeData(
  useMaterial3: true,

  colorScheme: const ColorScheme.light(
    primary: primaryColor,
    onPrimary: Colors.white,
    secondary: Color(0xFF4C9B73),
    onSecondary: Colors.white,
    surface: backgroundColor,
    onSurface: textColor,
    error: errorColor,
    onError: Colors.white,
  ),

  scaffoldBackgroundColor: backgroundColor,
  textTheme: appTextTheme,
  dividerColor: borderColor,

  appBarTheme: AppBarTheme(
    backgroundColor: primaryColor,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: GoogleFonts.comfortaa(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: Colors.white,
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      disabledBackgroundColor: primaryColor.withValues(alpha: 0.4),
      disabledForegroundColor: Colors.white,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 14,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: defaultRadius,
      ),
      textStyle: GoogleFonts.comfortaa(
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: primaryColor,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 14,
      ),
      side: const BorderSide(color: primaryColor),
      shape: RoundedRectangleBorder(
        borderRadius: defaultRadius,
      ),
      textStyle: GoogleFonts.comfortaa(
        fontWeight: FontWeight.w700,
        fontSize: 14,
      ),
    ),
  ),

  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: primaryColor,
      textStyle: GoogleFonts.comfortaa(
        fontWeight: FontWeight.w700,
      ),
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 16,
    ),
    labelStyle: const TextStyle(color: secondaryTextColor),
    hintStyle: const TextStyle(color: secondaryTextColor),
    errorStyle: const TextStyle(color: errorColor),
    border: OutlineInputBorder(
      borderRadius: defaultRadius,
      borderSide: const BorderSide(color: borderColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: defaultRadius,
      borderSide: const BorderSide(color: borderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: defaultRadius,
      borderSide: const BorderSide(
        color: primaryColor,
        width: 1.5,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: defaultRadius,
      borderSide: const BorderSide(color: errorColor),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: defaultRadius,
      borderSide: const BorderSide(
        color: errorColor,
        width: 1.5,
      ),
    ),
  ),

  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: defaultRadius,
      side: const BorderSide(color: borderColor),
    ),
  ),

  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: textColor,
    contentTextStyle: GoogleFonts.comfortaa(
      color: Colors.white,
      fontSize: 13,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  ),

  progressIndicatorTheme: const ProgressIndicatorThemeData(
    color: primaryColor,
  ),
);
