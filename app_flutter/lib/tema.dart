// Visual do app: escuro "premium" (grafite + dourado).
// As cores da barbearia (RF-07) entram como cor de marca (faixas e cabeçalhos)
// e cor de destaque (botões, seleção e abas).

import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/dados/modelos.dart';

const Color corPrimariaPadrao = Color(0xFF1F2937);
const Color corDestaquePadrao = Color(0xFFC9A227);

/// Paleta fixa do tema escuro.
abstract final class Paleta {
  static const fundo = Color(0xFF0E0E10);
  static const superficie = Color(0xFF17171A);
  static const cartao = Color(0xFF1F1F23);
  static const borda = Color(0xFF2E2E34);
  static const texto = Color(0xFFF4F4F5);
  static const textoSecundario = Color(0xFFA1A1AA);
  static const ouro = Color(0xFFC9A227);
  static const sucesso = Color(0xFF4ADE80);
  static const alerta = Color(0xFFFBBF24);
  static const perigo = Color(0xFFF87171);
  static const info = Color(0xFF60A5FA);
}

Color corDeHex(String? hex, Color padrao) {
  if (hex == null || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) return padrao;
  return Color(int.parse('FF${hex.substring(1)}', radix: 16));
}

/// Texto preto ou branco, o que tiver mais contraste com o fundo.
Color textoSobre(Color fundo) => fundo.computeLuminance() > 0.35 ? Colors.black : Colors.white;

/// Cores da barbearia aberta, disponíveis para qualquer tela pelo tema.
@immutable
class CoresMarca extends ThemeExtension<CoresMarca> {
  const CoresMarca({required this.marca, required this.destaque});

  /// Cor principal escolhida pelo dono (faixas, cabeçalhos).
  final Color marca;

  /// Cor de destaque (botões, seleção).
  final Color destaque;

  /// Degradê usado nos cabeçalhos: cor da marca → fundo do app.
  LinearGradient get degrade => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color.lerp(marca, Colors.black, 0.1)!, Color.lerp(marca, Paleta.fundo, 0.75)!],
      );

  static CoresMarca de(BuildContext context) =>
      Theme.of(context).extension<CoresMarca>() ?? const CoresMarca(marca: corPrimariaPadrao, destaque: corDestaquePadrao);

  @override
  CoresMarca copyWith({Color? marca, Color? destaque}) =>
      CoresMarca(marca: marca ?? this.marca, destaque: destaque ?? this.destaque);

  @override
  CoresMarca lerp(CoresMarca? other, double t) => other == null
      ? this
      : CoresMarca(marca: Color.lerp(marca, other.marca, t)!, destaque: Color.lerp(destaque, other.destaque, t)!);
}

/// Tema escuro com as cores da barbearia escolhida (RF-07).
ThemeData criarTema(Barbearia? barbearia) {
  final marca = corDeHex(barbearia?.corPrimaria, corPrimariaPadrao);
  final destaque = corDeHex(barbearia?.corSecundaria, corDestaquePadrao);
  final sobreDestaque = textoSobre(destaque);
  final esquema = ColorScheme.fromSeed(seedColor: destaque, brightness: Brightness.dark).copyWith(
    primary: destaque,
    onPrimary: sobreDestaque,
    secondary: destaque,
    onSecondary: sobreDestaque,
    surface: Paleta.superficie,
    onSurface: Paleta.texto,
    onSurfaceVariant: Paleta.textoSecundario,
    surfaceContainerLowest: Paleta.fundo,
    surfaceContainerLow: Paleta.superficie,
    surfaceContainer: Paleta.cartao,
    surfaceContainerHigh: Paleta.cartao,
    surfaceContainerHighest: const Color(0xFF2A2A30),
    outline: Paleta.borda,
    outlineVariant: Paleta.borda,
    error: Paleta.perigo,
  );
  final borda = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: Paleta.borda),
  );
  final base = ThemeData(colorScheme: esquema, useMaterial3: true, brightness: Brightness.dark);
  return base.copyWith(
    scaffoldBackgroundColor: Paleta.fundo,
    extensions: [CoresMarca(marca: marca, destaque: destaque)],
    textTheme: base.textTheme.apply(bodyColor: Paleta.texto, displayColor: Paleta.texto).copyWith(
          headlineSmall: base.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
          titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Paleta.fundo,
      foregroundColor: Paleta.texto,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Paleta.texto),
    ),
    cardTheme: CardThemeData(
      color: Paleta.cartao,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Paleta.borda),
      ),
    ),
    dividerTheme: const DividerThemeData(color: Paleta.borda, space: 1),
    listTileTheme: const ListTileThemeData(iconColor: Paleta.textoSecundario),
    chipTheme: ChipThemeData(
      backgroundColor: Paleta.cartao,
      selectedColor: destaque,
      checkmarkColor: sobreDestaque,
      labelStyle: const TextStyle(color: Paleta.texto, fontWeight: FontWeight.w600),
      secondaryLabelStyle: TextStyle(color: sobreDestaque, fontWeight: FontWeight.w700),
      side: const BorderSide(color: Paleta.borda),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Paleta.cartao,
      border: borda,
      enabledBorder: borda,
      focusedBorder: borda.copyWith(borderSide: BorderSide(color: destaque, width: 2)),
      prefixIconColor: Paleta.textoSecundario,
      labelStyle: const TextStyle(color: Paleta.textoSecundario),
      hintStyle: const TextStyle(color: Color(0xFF6B6B74)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        backgroundColor: destaque,
        foregroundColor: sobreDestaque,
        disabledBackgroundColor: const Color(0xFF2A2A30),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        foregroundColor: Paleta.texto,
        side: const BorderSide(color: Paleta.borda),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: destaque)),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Paleta.superficie,
      surfaceTintColor: Colors.transparent,
      indicatorColor: destaque.withValues(alpha: 0.18),
      height: 70,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(color: s.contains(WidgetState.selected) ? destaque : Paleta.textoSecundario),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontSize: 12,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          color: s.contains(WidgetState.selected) ? destaque : Paleta.textoSecundario,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: Paleta.cartao,
        foregroundColor: Paleta.textoSecundario,
        selectedBackgroundColor: destaque,
        selectedForegroundColor: sobreDestaque,
        side: const BorderSide(color: Paleta.borda),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF2A2A30),
      contentTextStyle: const TextStyle(color: Paleta.texto),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Paleta.cartao,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      iconColor: Paleta.textoSecundario,
      collapsedIconColor: Paleta.textoSecundario,
      shape: Border(),
      collapsedShape: Border(),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: destaque),
  );
}
