import 'package:material_ui/material_ui.dart';

import '../../../data/api_exception.dart';
import '../../../data/orders_api.dart';
import '../../../data/orders_models.dart';
import '../../../state/auth_controller.dart';
import '../../../theme/app_colors.dart';

class Boisson extends StatefulWidget {
  const Boisson({super.key});

  @override
  State<Boisson> createState() => _BoissonState();
}

class _BoissonState extends State<Boisson> {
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

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future.catchError((_) => <Order>[]);
  }

  Future<void> _deliver(Order order) async {
    final codeCtrl = TextEditingController(text: order.deliveryCode ?? '');
    final latCtrl = TextEditingController(
        text: (order.latitude ?? 6.131944).toStringAsFixed(6));
    final lngCtrl = TextEditingController(
        text: (order.longitude ?? 1.222778).toStringAsFixed(6));
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Valider livraison #${order.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: codeCtrl,
              decoration: const InputDecoration(labelText: 'Code livraison'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: latCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Latitude'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: lngCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Longitude'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Saisissez le code du client et votre position GPS.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Valider')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final token = await AuthController.instance.validAccessToken();
      if (token == null) throw const ApiException('Session expirée.');
      await _api.deliverOrder(
        token: token,
        orderId: order.id,
        code: codeCtrl.text.trim(),
        latitude: double.tryParse(latCtrl.text.trim()) ?? 0,
        longitude: double.tryParse(lngCtrl.text.trim()) ?? 0,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Livraison validée.')));
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _fail(Order order) async {
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Signaler un échec #${order.id}'),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(labelText: 'Motif (minimum 5 caractères)'),
          maxLines: 2,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Signaler')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final token = await AuthController.instance.validAccessToken();
      if (token == null) throw const ApiException('Session expirée.');
      await _api.failDelivery(token: token, orderId: order.id, reason: reasonCtrl.text.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Échec signalé.')));
      _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes livraisons'),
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
            final msg = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Impossible de charger les livraisons.';
            return Center(child: Text(msg));
          }
          final orders = snapshot.data ?? const [];
          if (orders.isEmpty) {
            return const Center(child: Text('Aucune livraison attribuée.'));
          }
          return RefreshIndicator(
            color: AppColors.green,
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final o = orders[i];
                final canAct = o.status == 'acceptee';
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${o.clientName} — #${o.id}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(o.deliveryAddress, style: const TextStyle(color: AppColors.textMuted)),
                      const SizedBox(height: 4),
                      Text('${o.total.toStringAsFixed(0)} FCFA • ${o.statusLabel}'),
                      if (canAct) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _fail(o),
                                child: const Text('Échec'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _deliver(o),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.green, foregroundColor: Colors.white),
                                child: const Text('Valider'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
