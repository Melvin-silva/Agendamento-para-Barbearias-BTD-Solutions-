import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:btd_barbearia/app.dart';
import 'package:btd_barbearia/estado.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferencias = await SharedPreferences.getInstance();
  runApp(BtdApp(estado: AppEstado(preferencias: preferencias)));
}
