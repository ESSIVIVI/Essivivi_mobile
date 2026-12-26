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
    if (token == null) throw const ApiException('Session expirée. Veuillez vous reconnecter.');
    return _api.listOrders(token: token);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future.catchError((_) => <Order>[]);
  }

  Future<void> _declarePayment(Order order) async {
    final amountCtrl = TextEditingController(text: order.remaining.toStringAsFixed(0));
    final refCtrl = TextEditingController();
    String method = 'mobile_money';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: Text('Payer commande #${order.id}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Montant (FCFA)'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: method,
                items: const [
                  DropdownMenuItem(value: 'mobile_money', child: Text('Mobile Money')),
                  DropdownMenuItem(value: 'especes', child: Text('Espèces')),
                ],
                onChanged: (v) => setLocal(() => method = v ?? 'mobile_money'),
                decoration: const InputDecoration(labelText: 'Méthode'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: refCtrl,
                decoration: const InputDecoration(labelText: 'Référence (optionnel)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Déclarer')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    try {
      final token = await AuthController.instance.validAccessToken();
      if (token == null) throw const ApiException('Session expirée.');
      final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;
      await _api.declarePayment(
        token: token,
        orderId: order.id,
        amount: amount,
        method: method,
        reference: refCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paiement déclaré. En attente de confirmation.')),
      );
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
        title: const Text('Mes commandes'),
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
            return _ErrorState(
              message: snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : 'Impossible de charger les commandes.',
              onRetry: _refresh,
            );
          }
          final orders = snapshot.data ?? const [];
          if (orders.isEmpty) {
            return _ErrorState(
              message: 'Aucune commande pour le moment.',
              onRetry: _refresh,
              icon: Icons.receipt_long_outlined,
            );
          }
          return RefreshIndicator(
            color: AppColors.green,
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _OrderCard(
                order: orders[index],
                onPay: orders[index].status == 'en_attente' ? () => _declarePayment(orders[index]) : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, this.onPay});
  final Order order;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              Text('Commande #${order.id}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const Spacer(),
              _StatusChip(label: order.statusLabel, status: order.status),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            order.items.map((i) => '${i.drinkName} x${i.quantity}').join(' • '),
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('${order.total.toStringAsFixed(0)} FCFA',
                  style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w700)),
              const SizedBox(width: 10),
              Text(order.paymentStatusLabel,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              const Spacer(),
              if (order.createdAt != null)
                Text(
                  '${order.createdAt!.day.toString().padLeft(2, '0')}/${order.createdAt!.month.toString().padLeft(2, '0')}/${order.createdAt!.year}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
            ],
          ),
          if (order.deliveryCode != null) ...[
            const SizedBox(height: 8),
            Text('Code livraison : ${order.deliveryCode}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
          if (onPay != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onPay,
                icon: const Icon(Icons.payments_outlined, size: 18),
                label: const Text('Déclarer un paiement'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.status});
  final String label;
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'livree' || 'terminee' => AppColors.green,
      'annulee' => AppColors.danger,
      _ => const Color(0xFFB26A00),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry, this.icon = Icons.error_outline});
  final String message;
  final VoidCallback onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.muted, size: 40),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Actualiser')),
          ],
        ),
      ),
    );
  }
}
