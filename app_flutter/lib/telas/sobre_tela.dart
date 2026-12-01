import 'package:material_ui/material_ui.dart';

import 'package:btd_barbearia/estado.dart';
import 'package:btd_barbearia/tema.dart';
import 'package:btd_barbearia/widgets/componentes.dart';

const integrantes = ['Diego Henrique', 'Melvin Silva', 'Adriano Augusto'];

class SobreTela extends StatelessWidget {
  const SobreTela({super.key});

  @override
  Widget build(BuildContext context) {
    final estado = EstadoEscopo.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sobre o app')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const Center(child: LogoBtd(tamanho: 80)),
          const SizedBox(height: 14),
          const Text('BTD Barbearia',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const Text('Sistema de Agendamento para Barbearias · versão 2.0',
              textAlign: TextAlign.center, style: TextStyle(color: Paleta.textoSecundario)),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: Icon(estado.offline ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
                  color: estado.offline ? Paleta.alerta : Paleta.sucesso),
              title: Text(estado.offline ? 'Modo demonstração' : 'Conectado ao servidor'),
              subtitle: Text(estado.offline ? 'Dados de exemplo, só neste aparelho' : estado.servidor),
            ),
          ),
          const TituloSecao('Equipe'),
          Card(
            child: Column(children: [
              for (final nome in integrantes)
                ListTile(leading: AvatarNome(nome, raio: 18), title: Text(nome)),
            ]),
          ),
          const TituloSecao('Projeto'),
          const Card(
            child: Column(children: [
              ListTile(
                leading: Icon(Icons.school_rounded),
                title: Text('Projeto Integrador · ADS · 4º período'),
                subtitle: Text('BTD Solutions'),
              ),
              ListTile(
                leading: Icon(Icons.phone_android_rounded),
                title: Text('Programação para Dispositivos Móveis'),
                subtitle: Text('Flutter e Dart'),
              ),
              ListTile(
                leading: Icon(Icons.hub_rounded),
                title: Text('Disciplinas integradas'),
                subtitle: Text('Redes de Computadores (Cloud Computing) · Engenharia e Qualidade de Software'),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
