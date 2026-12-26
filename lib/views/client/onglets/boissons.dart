import 'package:material_ui/material_ui.dart';

import '../../../data/api_exception.dart';
import '../../../data/catalog_api.dart';
import '../../../data/catalog_models.dart';
import '../../../state/auth_controller.dart';
import '../../../theme/app_colors.dart';

class Boissons extends StatefulWidget {
  const Boissons({super.key});

  @override
  State<Boissons> createState() => _BoissonsState();
}

class _BoissonsState extends State<Boissons> {
  final CatalogApi _api = CatalogApi();
  late Future<List<Drink>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Drink>> _load() async {
    final token = await AuthController.instance.validAccessToken();
    if (token == null) throw const ApiException('Session expirée. Veuillez vous reconnecter.');
    return _api.listDrinks(token: token);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future.catchError((_) => <Drink>[]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boissons'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.green,
        elevation: 0,
      ),
      body: FutureBuilder<List<Drink>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.green));
          }
          if (snapshot.hasError) {
            final msg = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : 'Impossible de charger les boissons.';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(msg, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    TextButton(onPressed: _refresh, child: const Text('Réessayer')),
                  ],
                ),
              ),
            );
          }
          final drinks = snapshot.data ?? const [];
          if (drinks.isEmpty) {
            return const Center(child: Text('Aucune boisson disponible.'));
          }
          return RefreshIndicator(
            color: AppColors.green,
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: drinks.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final d = drinks[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_drink_outlined, color: AppColors.green),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(d.typeLabel,
                                style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${d.price.toStringAsFixed(0)} FCFA',
                              style: const TextStyle(
                                  color: AppColors.green, fontWeight: FontWeight.w700)),
                          Text(d.isAvailable ? 'Disponible' : 'Indisponible',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: d.isAvailable ? AppColors.muted : AppColors.danger)),
                        ],
                      ),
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
