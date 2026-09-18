import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme.dart';
import '../models/category.dart';
import '../services/demo_data.dart';
import '../viewmodels/expense_viewmodel.dart';
import '../core/formatters.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late TextEditingController _budgetController;

  @override
  void initState() {
    super.initState();
    final budget = ref.read(monthlyBudgetProvider);
    _budgetController = TextEditingController(
      text: budget > 0 ? budget.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _saveBudget() async {
    final text =
        _budgetController.text.trim().replaceAll(' ', '').replaceAll(',', '.');
    if (text.isEmpty) {
      await ref.read(monthlyBudgetProvider.notifier).setBudget(0);
      if (mounted) {
        FocusScope.of(context).unfocus();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Budget réinitialisé ✓')),
        );
      }
      return;
    }

    final val = double.tryParse(text);
    if (val != null && val >= 0) {
      await ref.read(monthlyBudgetProvider.notifier).setBudget(val);
      if (mounted) {
        FocusScope.of(context).unfocus();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Budget mis à jour ✓')),
        );
      }
    }
  }

  void _exportCSV() {
    final expenses = ref.read(expenseListProvider);
    final currency = ref.read(currencyProvider);
    if (expenses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucune dépense à exporter')),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln('Date,Titre,Montant,Devise,Catégorie,Note');
    for (final e in expenses) {
      final dateStr = DateFormat('yyyy-MM-dd').format(e.date);
      final cat = DefaultCategories.getById(e.categoryId).name;
      final cleanTitle = e.title.replaceAll(',', ' ');
      final cleanNote = e.note.replaceAll(',', ' ');
      buffer.writeln('$dateStr,$cleanTitle,${e.amount},$currency,$cat,$cleanNote');
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${expenses.length} dépenses exportées et copiées au presse-papier !'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _loadDemoData() async {
    final expenses = generateDemoExpenses();
    for (final e in expenses) {
      await ref.read(expenseListProvider.notifier).addExpense(e);
    }
    await ref.read(monthlyBudgetProvider.notifier).setBudget(200000);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Données de démo rechargées ✓')),
      );
    }
  }

  Future<void> _resetData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Réinitialiser les données'),
        content: const Text(
          'Cette action supprimera toutes vos dépenses définitivement. '
          'Cette opération est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer tout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(expenseListProvider.notifier).clearAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Toutes les données ont été supprimées')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    final budget = ref.watch(monthlyBudgetProvider);
    final themeMode = ref.watch(themeModeProvider);
    final expenseCount = ref.watch(expenseListProvider).length;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final currencies = ['FCFA', 'EUR', 'USD', 'GBP', 'XOF'];

    return Scaffold(
      backgroundColor: isDark ? AppTheme.surface : const Color(0xFFF7F7FB),
      appBar: AppBar(title: const Text('Paramètres')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile Card ────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primary.withValues(alpha: 0.15),
                    AppTheme.secondary.withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border:
                    Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Suivi Dépenses',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$expenseCount dépense${expenseCount > 1 ? 's' : ''} enregistrée${expenseCount > 1 ? 's' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Display Section ─────────────────────────────────────────────
            _SectionTitle('Affichage'),
            const SizedBox(height: 12),

            _SettingsCard(
              isDark: isDark,
              children: [
                _SettingsRow(
                  icon: Icons.palette_rounded,
                  iconColor: AppTheme.secondary,
                  title: 'Thème',
                  subtitle: 'Mode d\'affichage visuel',
                  child: DropdownButton<ThemeMode>(
                    value: themeMode,
                    underline: const SizedBox(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text('Système'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text('Clair'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text('Sombre'),
                      ),
                    ],
                    onChanged: (mode) {
                      if (mode != null) {
                        ref.read(themeModeProvider.notifier).setThemeMode(mode);
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ── Budget Section ──────────────────────────────────────────────
            _SectionTitle('Budget & Devise'),
            const SizedBox(height: 12),

            _SettingsCard(
              isDark: isDark,
              children: [
                // Budget
                _SettingsRow(
                  icon: Icons.savings_rounded,
                  iconColor: AppTheme.success,
                  title: 'Budget mensuel',
                  subtitle: budget > 0
                      ? Formatters.formatAmount(budget, currency: currency)
                      : 'Non défini',
                  child: SizedBox(
                    width: 130,
                    child: TextFormField(
                      controller: _budgetController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                      ],
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primary,
                      ),
                      decoration: InputDecoration(
                        hintText: '0',
                        suffixText: currency,
                        suffixStyle: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                      ),
                      onEditingComplete: _saveBudget,
                      onTapOutside: (_) => _saveBudget(),
                    ),
                  ),
                ),

                Divider(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.grey.shade100),

                // Currency
                _SettingsRow(
                  icon: Icons.currency_exchange_rounded,
                  iconColor: AppTheme.warning,
                  title: 'Devise',
                  subtitle: 'Monnaie d\'affichage',
                  child: DropdownButton<String>(
                    value: currency,
                    underline: const SizedBox(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                    items: currencies
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        ref
                            .read(currencyProvider.notifier)
                            .setCurrency(val);
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ── Data & Backup Section ───────────────────────────────────────
            _SectionTitle('Gestion des données'),
            const SizedBox(height: 12),

            _SettingsCard(
              isDark: isDark,
              children: [
                ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.file_download_rounded,
                        color: AppTheme.primary, size: 18),
                  ),
                  title: const Text(
                    'Exporter en CSV',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Copier toutes les dépenses au format tableur',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                  onTap: _exportCSV,
                ),
                Divider(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.grey.shade100),
                ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.refresh_rounded,
                        color: AppTheme.success, size: 18),
                  ),
                  title: const Text(
                    'Recharger les données de démo',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Insérer un jeu d\'exemples sur plusieurs mois',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                  onTap: _loadDemoData,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ── About Section ───────────────────────────────────────────────
            _SectionTitle('À propos'),
            const SizedBox(height: 12),

            _SettingsCard(
              isDark: isDark,
              children: [
                _SettingsRow(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppTheme.primary,
                  title: 'Version',
                  subtitle: 'Application de suivi de dépenses',
                  child: Text(
                    '1.0.0',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Divider(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.grey.shade100),
                _SettingsRow(
                  icon: Icons.storage_rounded,
                  iconColor: const Color(0xFF4ECDC4),
                  title: 'Stockage',
                  subtitle: 'Données stockées localement sur l\'appareil',
                  child: Text(
                    'Hive DB',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ── Danger Zone ─────────────────────────────────────────────────
            _SectionTitle('Zone dangereuse'),
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _resetData,
                icon: const Icon(Icons.delete_forever_rounded,
                    color: AppTheme.error),
                label: const Text(
                  'Réinitialiser toutes les données',
                  style: TextStyle(color: AppTheme.error),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: AppTheme.error, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),
            Center(
              child: Text(
                'Cette action est irréversible',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade500,
                ),
              ),
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

// ─── Helper Widgets ───────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Colors.grey.shade500,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;

  const _SettingsCard({required this.children, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceLight : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
        ),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget child;

  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }
}
