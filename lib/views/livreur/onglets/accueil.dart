import 'package:material_ui/material_ui.dart';

import '../../../data/agent_api.dart';
import '../../../data/api_exception.dart';
import '../../../state/auth_controller.dart';
import '../../../theme/app_colors.dart';
import '../../common/logout_confirm.dart';

class Accueil extends StatefulWidget {
  const Accueil({super.key});

  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  final AgentApi _api = AgentApi();
  AgentStats? _stats;
  String _availability = 'hors_service';
  bool _loading = true;
  String? _error;

  static const String _onDuty = 'dispo';
  static const String _offDuty = 'hors_service';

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
      if (token == null) throw const ApiException('Session expirée.');
      final userId = AuthController.instance.user?.id ?? 0;
      final results = await Future.wait([
        _api.myStats(token: token),
        _api.myServiceStatus(token: token, userId: userId),
      ]);
      if (!mounted) return;
      setState(() {
        _stats = results[0] as AgentStats;
        _availability = results[1] as String;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Impossible de charger les données.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleStatus(bool value) async {
    final next = value ? _onDuty : _offDuty;
    setState(() => _availability = next);
    try {
      final token = await AuthController.instance.validAccessToken();
      if (token == null) return;
      final saved = await _api.setServiceStatus(token: token, availability: next);
      if (mounted) setState(() => _availability = saved);
    } catch (_) {
      if (mounted) {
        setState(() => _availability = value ? _offDuty : _onDuty);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de mettre à jour le statut.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthController.instance.user;
    final isOn = _availability == _onDuty;

    return Scaffold(
      appBar: AppBar(
        title: Text(user?.fullName ?? 'Accueil'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.green,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: () => confirmLogout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.green))
          : RefreshIndicator(
              color: AppColors.green,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(_error!, style: const TextStyle(color: AppColors.danger)),
                    ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Statut de service',
                                  style: TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(isOn ? 'En service' : 'Hors service',
                                  style: TextStyle(
                                    color: isOn ? AppColors.green : AppColors.textMuted,
                                  )),
                            ],
                          ),
                        ),
                        Switch(
                          value: isOn,
                          activeThumbColor: AppColors.green,
                          onChanged: _toggleStatus,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _StatCard(label: 'Livraisons', value: '${_stats?.deliveriesCount ?? 0}')),
                      const SizedBox(width: 12),
                      Expanded(child: _StatCard(label: 'Livrées', value: '${_stats?.delivered ?? 0}')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _StatCard(label: 'En cours', value: '${_stats?.inProgress ?? 0}')),
                      const SizedBox(width: 12),
                      Expanded(child: _StatCard(label: 'Ventes livrées', value: '${(_stats?.amountCollected ?? 0).toStringAsFixed(0)} F')),
                    ],
                  ),
                  if (_stats != null && _stats!.payoutAmount > 0) ...[
                    const SizedBox(height: 12),
                    _StatCard(
                      label: 'Rémunération (${_stats!.payoutStatus})',
                      value: '${_stats!.payoutAmount.toStringAsFixed(0)} FCFA',
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.green)),
        ],
      ),
    );
  }
}
