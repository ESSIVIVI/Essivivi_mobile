import 'package:material_ui/material_ui.dart';

import '../../../data/agent_api.dart';
import '../../../data/api_exception.dart';
import '../../../state/auth_controller.dart';
import '../../../theme/app_colors.dart';

class Activite extends StatefulWidget {
  const Activite({super.key});

  @override
  State<Activite> createState() => _ActiviteState();
}

class _ActiviteState extends State<Activite> {
  final AgentApi _api = AgentApi();
  late Future<AgentStats> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<AgentStats> _load() async {
    final token = await AuthController.instance.validAccessToken();
    if (token == null) throw const ApiException('Session expirée.');
    return _api.myStats(token: token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activité'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.green,
        elevation: 0,
      ),
      body: FutureBuilder<AgentStats>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.green));
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error is ApiException ? (snapshot.error as ApiException).message : 'Erreur de chargement.'));
          }
          final s = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _row('Total livraisons du mois', '${s.deliveriesCount}'),
              _row('Livrées', '${s.delivered}'),
              _row('En cours', '${s.inProgress}'),
              _row('Montant des ventes livrées', '${s.amountCollected.toStringAsFixed(0)} FCFA'),
              if (s.payoutAmount > 0)
                _row('Rémunération (${s.payoutStatus})', '${s.payoutAmount.toStringAsFixed(0)} FCFA'),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.textMuted))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.green)),
        ],
      ),
    );
  }
}
