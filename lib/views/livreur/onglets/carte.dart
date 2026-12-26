import 'package:material_ui/material_ui.dart';

import '../../../data/api_exception.dart';
import '../../../data/orders_api.dart';
import '../../../data/orders_models.dart';
import '../../../state/auth_controller.dart';
import '../../../theme/app_colors.dart';

class Historique extends StatefulWidget {
  const Historique({super.key});

  @override
  State<Historique> createState() => _HistoriqueState();
}

class _HistoriqueState extends State<Historique> {
  final OrdersApi _api = OrdersApi();
  late Future<List<Order>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Order>> _load() async {
    final token = await AuthController.instance.validAccessToken();
    if (token == null) throw const ApiException('Session expirée.');
    return _api.myDeliveries(token: token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte / Points de livraison'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.green,
        elevation: 0,
      ),
      body: FutureBuilder<List<Order>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.green));
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Impossible de charger les points de livraison.'));
          }
          final orders = (snapshot.data ?? const [])
              .where((o) => o.status == 'acceptee' || o.status == 'payee')
              .toList();
          if (orders.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('Aucune livraison en cours. Les points de livraison assignés apparaîtront ici.',
                    textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted)),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final o = orders[i];
              return ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: const BorderSide(color: AppColors.border),
                ),
                leading: const Icon(Icons.location_on_outlined, color: AppColors.green),
                title: Text(o.clientName),
                subtitle: Text(o.deliveryAddress.isEmpty ? 'Adresse non renseignée' : o.deliveryAddress),
                trailing: Text('#${o.id}', style: const TextStyle(color: AppColors.muted)),
              );
            },
          );
        },
      ),
    );
  }
}
