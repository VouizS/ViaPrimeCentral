import 'package:flutter/material.dart';

import 'core/via_prime_central_backend.dart';
import 'core/via_prime_central_models.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ViaPrimeCentralBackend.initialize();
  runApp(const ViaPrimeCentralApp());
}

const _gold = Color(0xFFD8A84E);
const _goldSoft = Color(0xFFE9C879);
const _black = Color(0xFF050505);
const _panel = Color(0xFF101010);
const _panelSoft = Color(0xFF181818);
const _line = Color(0x33D8A84E);
const _muted = Color(0xFFB8B8B8);

class ViaPrimeCentralApp extends StatelessWidget {
  const ViaPrimeCentralApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Via Prime Central',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _black,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _gold,
          brightness: Brightness.dark,
          surface: _panel,
        ),
        useMaterial3: true,
      ),
      home: const CentralShell(),
    );
  }
}

class CentralShell extends StatefulWidget {
  const CentralShell({super.key});

  @override
  State<CentralShell> createState() => _CentralShellState();
}

class _CentralShellState extends State<CentralShell> {
  int _index = 0;

  final _pages = const [
    DashboardPage(),
    DriversPage(),
    RidesPage(),
    WalletPage(),
    ReportsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: _pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        backgroundColor: _panel,
        indicatorColor: const Color(0x33D8A84E),
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Geral',
          ),
          NavigationDestination(
            icon: Icon(Icons.badge_outlined),
            selectedIcon: Icon(Icons.badge),
            label: 'Motoristas',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Corridas',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Carteira',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Relatórios',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune),
            selectedIcon: Icon(Icons.tune),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}

class CentralHeader extends StatelessWidget {
  const CentralHeader({
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: _panelSoft,
              border: Border.all(color: _line),
            ),
            child: const Icon(Icons.local_taxi, color: _gold),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _muted,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  List<FleetMetric> get metrics => const [
        FleetMetric(
          label: 'Motoristas ativos',
          value: '0',
          description: 'Nenhum motorista disponível agora',
        ),
        FleetMetric(
          label: 'Corridas hoje',
          value: '0',
          description: 'Nenhuma corrida registrada',
        ),
        FleetMetric(
          label: 'Comissões',
          value: 'R\$ 0,00',
          description: 'Sem comissões acumuladas',
        ),
        FleetMetric(
          label: 'Saldo operacional',
          value: 'R\$ 0,00',
          description: 'Aguardando primeira recarga',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return CentralScroll(
      header: const CentralHeader(
        title: 'Via Prime Central',
        subtitle: 'Acompanhe a operação da frota em um só lugar.',
      ),
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 132,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) => MetricCard(metric: metrics[index]),
        ),
        const SizedBox(height: 18),
        const SectionTitle(
          title: 'Resumo operacional',
          subtitle: 'Os dados aparecerão conforme a frota começar a operar.',
        ),
        const SizedBox(height: 12),
        const EmptyPanel(
          icon: Icons.timeline,
          title: 'Nenhuma atividade registrada',
          message: 'Corridas, motoristas e valores serão exibidos aqui.',
        ),
      ],
    );
  }
}

class DriversPage extends StatelessWidget {
  const DriversPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CentralScroll(
      header: CentralHeader(
        title: 'Motoristas',
        subtitle: 'Gerencie cadastro, veículo, status e saldo operacional.',
      ),
      children: [
        ActionRow(
          actions: [
            CentralAction(icon: Icons.check_circle_outline, label: 'Aprovar'),
            CentralAction(icon: Icons.block, label: 'Bloquear'),
            CentralAction(icon: Icons.add_card, label: 'Crédito'),
          ],
        ),
        SizedBox(height: 18),
        EmptyPanel(
          icon: Icons.badge_outlined,
          title: 'Nenhum motorista cadastrado',
          message: 'Os motoristas aprovados pela frota aparecerão nesta área.',
        ),
      ],
    );
  }
}

class RidesPage extends StatelessWidget {
  const RidesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CentralScroll(
      header: CentralHeader(
        title: 'Corridas',
        subtitle: 'Acompanhe solicitações, atendimentos e histórico.',
      ),
      children: [
        EmptyPanel(
          icon: Icons.route_outlined,
          title: 'Nenhuma corrida registrada',
          message: 'As corridas concluídas e em andamento aparecerão aqui.',
        ),
      ],
    );
  }
}

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CentralScroll(
      header: CentralHeader(
        title: 'Carteira da frota',
        subtitle: 'Controle saldo operacional, recargas e comissões.',
      ),
      children: [
        WalletSummaryCard(),
        SizedBox(height: 18),
        ActionRow(
          actions: [
            CentralAction(icon: Icons.add, label: 'Adicionar crédito'),
            CentralAction(icon: Icons.receipt_long, label: 'Extrato'),
            CentralAction(icon: Icons.percent, label: 'Comissão'),
          ],
        ),
        SizedBox(height: 18),
        EmptyPanel(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Aguardando primeira recarga',
          message: 'As movimentações de saldo aparecerão no histórico.',
        ),
      ],
    );
  }
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CentralScroll(
      header: CentralHeader(
        title: 'Relatórios',
        subtitle: 'Veja desempenho da frota, motoristas e corridas.',
      ),
      children: [
        EmptyPanel(
          icon: Icons.bar_chart_outlined,
          title: 'Nenhum relatório disponível',
          message: 'Gráficos e estatísticas serão exibidos após as primeiras corridas.',
        ),
      ],
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CentralScroll(
      header: CentralHeader(
        title: 'Ajustes da frota',
        subtitle: 'Defina tarifas, comissão e preferências de operação.',
      ),
      children: [
        SettingTile(
          title: 'Tarifa inicial',
          value: 'R\$ 20,00',
          icon: Icons.payments_outlined,
        ),
        SettingTile(
          title: 'Distância incluída',
          value: 'Até 5 km',
          icon: Icons.straighten,
        ),
        SettingTile(
          title: 'Espera gratuita',
          value: '10 minutos',
          icon: Icons.timer_outlined,
        ),
        SettingTile(
          title: 'Comissão da frota',
          value: '10%',
          icon: Icons.percent,
        ),
        SettingTile(
          title: 'Viagem para outra cidade',
          value: 'Valor confirmado pela frota',
          icon: Icons.location_city,
        ),
      ],
    );
  }
}

class CentralScroll extends StatelessWidget {
  const CentralScroll({
    required this.header,
    required this.children,
    super.key,
  });

  final Widget header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        header,
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({required this.metric, super.key});

  final FleetMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(metric.label, style: const TextStyle(color: _muted, fontSize: 12)),
          const Spacer(),
          Text(
            metric.value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(metric.description, style: const TextStyle(color: _muted, fontSize: 11)),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({required this.title, required this.subtitle, super.key});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: _muted)),
      ],
    );
  }
}

class EmptyPanel extends StatelessWidget {
  const EmptyPanel({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Icon(icon, color: _gold, size: 38),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17),
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: _muted)),
        ],
      ),
    );
  }
}

class ActionRow extends StatelessWidget {
  const ActionRow({required this.actions, super.key});

  final List<CentralAction> actions;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final action in actions)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: action,
            ),
          ),
      ],
    );
  }
}

class CentralAction extends StatelessWidget {
  const CentralAction({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: () {},
      icon: Icon(icon, size: 18),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0x22D8A84E),
        foregroundColor: _goldSoft,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      ),
    );
  }
}

class WalletSummaryCard extends StatelessWidget {
  const WalletSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      padding: const EdgeInsets.all(18),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saldo operacional', style: TextStyle(color: _muted)),
          SizedBox(height: 8),
          Text(
            'R\$ 0,00',
            style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 10),
          Text(
            'O saldo dos motoristas será administrado pela frota.',
            style: TextStyle(color: _muted),
          ),
        ],
      ),
    );
  }
}

class SettingTile extends StatelessWidget {
  const SettingTile({required this.title, required this.value, required this.icon, super.key});

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: _cardDecoration(),
      child: ListTile(
        leading: Icon(icon, color: _gold),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        subtitle: Text(value, style: const TextStyle(color: _muted)),
        trailing: const Icon(Icons.chevron_right, color: _muted),
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: _panel,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: _line),
    boxShadow: const [
      BoxShadow(
        color: Color(0x66000000),
        blurRadius: 18,
        offset: Offset(0, 10),
      ),
    ],
  );
}
