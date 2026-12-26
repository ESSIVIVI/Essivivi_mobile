import 'package:material_ui/material_ui.dart';

import '../../../data/api_exception.dart';
import '../../../data/catalog_api.dart';
import '../../../data/catalog_models.dart';
import '../../../data/clients_api.dart';
import '../../../data/clients_models.dart';
import '../../../data/orders_api.dart';
import '../../../state/auth_controller.dart';
import '../../../theme/app_colors.dart';

class Commande extends StatefulWidget {
  const Commande({super.key});

  @override
  State<Commande> createState() => _CommandeState();
}

class _CommandeState extends State<Commande> {
  final CatalogApi _catalogApi = CatalogApi();
  final ClientsApi _clientsApi = ClientsApi();
  final OrdersApi _ordersApi = OrdersApi();

  bool _loading = true;
  String? _error;
  List<Drink> _drinks = const [];
  List<DeliveryPoint> _points = const [];
  final Map<int, int> _qty = {};
  int? _selectedPointId;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final token = await AuthController.instance.validAccessToken();
      if (token == null) throw const ApiException('Session expirée. Veuillez vous reconnecter.');
      final results = await Future.wait([
        _catalogApi.listDrinks(token: token),
        _clientsApi.myProfile(token: token),
      ]);
      final drinks = results[0] as List<Drink>;
      final profile = results[1] as ClientProfile?;
      setState(() {
        _drinks = drinks.where((d) => d.isAvailable).toList();
        _points = profile?.deliveryPoints ?? const [];
        _selectedPointId = profile?.defaultPoint?.id;
      });
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Impossible de charger les données.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double get _total {
    double t = 0;
    for (final d in _drinks) {
      final q = _qty[d.id] ?? 0;
      t += q * d.price;
    }
    return t;
  }

  List<Map<String, int>> get _items {
    final items = <Map<String, int>>[];
    for (final entry in _qty.entries) {
      if (entry.value > 0) {
        items.add({'drink_id': entry.key, 'quantity': entry.value});
      }
    }
    return items;
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final items = _items;
    if (items.isEmpty) {
      _snack('Choisissez au moins une boisson.');
      return;
    }
    if (_selectedPointId == null) {
      _snack('Ajoutez ou choisissez un point de livraison.');
      return;
    }
    setState(() => _submitting = true);
    try {
      final token = await AuthController.instance.validAccessToken();
      if (token == null) throw const ApiException('Session expirée. Veuillez vous reconnecter.');
      final order = await _ordersApi.createOrder(
        token: token,
        deliveryPointId: _selectedPointId!,
        items: items,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Commande envoyée'),
          content: Text(
            'Commande #${order.id} créée.\nTotal : ${order.total.toStringAsFixed(0)} FCFA\n'
            '${order.deliveryCode != null ? "Code livraison : ${order.deliveryCode}" : ""}\n\n'
            'Déclarez ensuite votre paiement selon les instructions de votre gestionnaire.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Une erreur est survenue lors de la commande.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle commande'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.green,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.green))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        TextButton(onPressed: _load, child: const Text('Réessayer')),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: [
                          const Text('Point de livraison',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 8),
                          if (_points.isEmpty)
                            const Text(
                              "Aucun point de livraison trouvé. Demandez à votre gestionnaire d'en ajouter un.",
                              style: TextStyle(color: AppColors.textMuted),
                            )
                          else
                            DropdownButtonFormField<int>(
                              initialValue: _selectedPointId,
                              items: _points
                                  .map((p) => DropdownMenuItem<int>(
                                        value: p.id,
                                        child: Text(p.label.isEmpty ? p.address : p.label),
                                      ))
                                  .toList(),
                              onChanged: (v) => setState(() => _selectedPointId = v),
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                          const SizedBox(height: 20),
                          const Text('Boissons',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          const SizedBox(height: 8),
                          for (final drink in _drinks) _drinkRow(drink),
                          if (_drinks.isEmpty)
                            const Text('Aucune boisson disponible.',
                                style: TextStyle(color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(top: BorderSide(color: AppColors.border)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('Total : ${_total.toStringAsFixed(0)} FCFA',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: _submitting ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: _submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text('Commander'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _drinkRow(Drink drink) {
    final q = _qty[drink.id] ?? 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(drink.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('${drink.price.toStringAsFixed(0)} FCFA • ${drink.typeLabel}',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            onPressed: q > 0 ? () => setState(() => _qty[drink.id] = q - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
            color: AppColors.green,
          ),
          Text('$q', style: const TextStyle(fontWeight: FontWeight.w700)),
          IconButton(
            onPressed: () => setState(() => _qty[drink.id] = q + 1),
            icon: const Icon(Icons.add_circle_outline),
            color: AppColors.green,
          ),
        ],
      ),
    );
  }
}
