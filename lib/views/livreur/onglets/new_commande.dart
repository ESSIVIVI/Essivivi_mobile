import 'package:material_ui/material_ui.dart';

import '../../../data/api_exception.dart';
import '../../../data/orders_api.dart';
import '../../../data/orders_models.dart';
import '../../../state/auth_controller.dart';
import '../../../theme/app_colors.dart';

class Commande extends StatefulWidget {
  const Commande({super.key});

  @override
  State<Commande> createState() => _CommandeState();
}

class _CommandeState extends State<Commande> {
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
    final all = await _api.myDeliveries(token: token);
    return all.where((o) => o.status == 'acceptee').toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Livraisons à faire'),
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
          final orders = snapshot.data ?? const [];
          if (orders.isEmpty) {
            return const Center(child: Text('Aucune livraison en attente de validation.'));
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
                title: Text('${o.clientName} — #${o.id}'),
                subtitle: Text('${o.deliveryAddress}\n${o.total.toStringAsFixed(0)} FCFA'),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }
}
