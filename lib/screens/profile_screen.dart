import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_navigator.dart';
import '../core/formatters.dart';
import '../core/theme/app_colors.dart';
import '../data/local_stores.dart';
import '../models/address.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/main_shell_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_containers.dart';
import '../widgets/app_feedback.dart';
import 'order_screens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _editProfile(BuildContext context, ProfileProvider profile) {
    unawaited(
      AppFeedback.showSheet<void>(
        context,
        (sheetContext) => _EditProfileSheet(profile: profile),
      ),
    );
  }

  void _pickTheme(BuildContext context, ThemeProvider theme) {
    unawaited(AppFeedback.showSheet<void>(
      context,
      (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final mode in ThemeMode.values)
            ListTile(
              leading: Icon(_themeIcon(mode)),
              title: Text(_themeLabel(mode)),
              trailing: Icon(
                theme.mode == mode
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: theme.mode == mode
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
              onTap: () {
                theme.setMode(mode);
                Navigator.of(context).pop();
              },
            ),
          const SizedBox(height: 12),
        ],
      ),
    ));
  }

  static IconData _themeIcon(ThemeMode mode) => switch (mode) {
    ThemeMode.system => Icons.brightness_auto_outlined,
    ThemeMode.light => Icons.light_mode_rounded,
    ThemeMode.dark => Icons.dark_mode_rounded,
  };

  static String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'System default',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  void _savedAddresses(BuildContext context, ProfileProvider profile) {
    unawaited(
      AppFeedback.showSheet<void>(
        context,
        (sheetContext) => _SavedAddressesSheet(profile: profile),
      ),
    );
  }

  void _help(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    unawaited(AppFeedback.showSheet<void>(
      context,
      (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Help & support', style: textTheme.headlineSmall),
            const SizedBox(height: 12),
            const AppCard(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Faq(
                    question: 'How long does delivery take?',
                    answer:
                        'Standard delivery arrives in 2–3 business days. Express '
                        'orders placed before 2 PM arrive the same day within Kampala.',
                  ),
                  SizedBox(height: 12),
                  _Faq(
                    question: 'Which payment methods are supported?',
                    answer:
                        'MTN Mobile Money, Airtel Money, debit/credit cards and cash '
                        'on delivery.',
                  ),
                  SizedBox(height: 12),
                  _Faq(
                    question: 'Can I return an item?',
                    answer:
                        'Yes — unused items in their original packaging can be returned '
                        'within 7 days for a full refund.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Email support',
              icon: Icons.mail_outline_rounded,
              variant: AppButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    ));
  }

  void _about(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Duka',
      applicationVersion: '1.0.0',
      applicationIcon: const SizedBox(
        width: 56,
        height: 56,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          child: Center(
            child: Icon(
              Icons.shopping_bag_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
        ),
      ),
      applicationLegalese: 'A demo e-commerce app built with Flutter.',
      children: const [
        SizedBox(height: 12),
        Text(
          'Duka showcases a complete shopping flow — browsing, search, product '
          'variants, cart, promo codes, checkout with mobile money, order '
          'tracking and favourites — with offline-first local persistence.',
        ),
      ],
    );
  }

  Future<void> _resetDemoData(BuildContext context) async {
    final confirmed = await AppFeedback.confirm(
      context,
      title: 'Reset demo data?',
      message:
          'Your cart, favorites, profile changes and placed orders will be '
          'cleared and the sample data restored.',
      confirmLabel: 'Reset',
      destructive: true,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (!context.mounted) {
      return;
    }
    await AppPreferences.clearAll(prefs);
    if (!context.mounted) {
      return;
    }
    context.read<CartProvider>().clear();
    context.read<FavoritesProvider>().clear();
    context.read<ProfileProvider>().resetProfile();
    context.read<ThemeProvider>().setMode(ThemeMode.system);
    await context.read<OrdersProvider>().reseed();
    if (!context.mounted) {
      return;
    }
    AppFeedback.snackbar(context, 'Demo data has been reset');
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final theme = context.watch<ThemeProvider>();
    final orderCount = context.watch<OrdersProvider>().orders.length;
    final shell = context.read<MainShellProvider>();
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _ProfileHeader(
            name: profile.name,
            email: profile.email,
            phone: profile.phone,
            onEdit: () => _editProfile(context, profile),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'My orders',
                  trailingText: orderCount == 0 ? null : '$orderCount',
                  onTap: () => AppNavigator.open(context, const OrdersScreen()),
                ),
                _MenuTile(
                  icon: Icons.location_on_outlined,
                  title: 'Saved addresses',
                  trailingText: '${profile.addresses.length}',
                  onTap: () => _savedAddresses(context, profile),
                ),
                _MenuTile(
                  icon: Icons.favorite_border_rounded,
                  title: 'Favorites',
                  onTap: () =>
                      shell.setIndex(MainShellProvider.favoritesIndex),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _MenuTile(
                  icon: _themeIcon(theme.mode),
                  title: 'Appearance',
                  trailingText: _themeLabel(theme.mode),
                  onTap: () => _pickTheme(context, theme),
                ),
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  secondary: Icon(Icons.notifications_none_rounded, color: scheme.primary),
                  title: const Text('Order updates'),
                  subtitle: const Text('Delivery status notifications'),
                  value: profile.notificationsEnabled,
                  onChanged: profile.setNotificationsEnabled,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & support',
                  onTap: () => _help(context),
                ),
                _MenuTile(
                  icon: Icons.info_outline_rounded,
                  title: 'About Duka',
                  onTap: () => _about(context),
                ),
                _MenuTile(
                  icon: Icons.restart_alt_rounded,
                  title: 'Reset demo data',
                  onTap: () => unawaited(_resetDemoData(context)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Duka v1.0.0 · Built with Flutter',
              style: textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.phone,
    required this.onEdit,
  });

  final String name;
  final String email;
  final String phone;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withValues(alpha: 0.18),
            child: Text(
              Formatters.initials(name),
              style: textTheme.headlineSmall?.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: textTheme.headlineSmall?.copyWith(color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  email,
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.phone_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      phone,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit profile',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: Icon(icon, color: scheme.primary),
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(trailingText!, style: textTheme.bodySmall),
          Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _Faq extends StatelessWidget {
  const _Faq({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: textTheme.titleSmall),
        const SizedBox(height: 2),
        Text(
          answer,
          style: textTheme.bodySmall?.copyWith(height: 1.4),
        ),
      ],
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profile});

  final ProfileProvider profile;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.profile.name;
    _emailController.text = widget.profile.email;
    _phoneController.text = widget.profile.phone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  static String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Enter $label';
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    widget.profile.updateProfile(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Edit profile', style: textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) => _required(value, 'your name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: (value) => _required(value, 'your email'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) => _required(value, 'a phone number'),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Save changes',
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedAddressesSheet extends StatelessWidget {
  const _SavedAddressesSheet({required this.profile});

  final ProfileProvider profile;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final addresses = profile.addresses;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Saved addresses', style: textTheme.headlineSmall),
          const SizedBox(height: 12),
          if (addresses.isEmpty)
            Text(
              'No saved addresses yet. Add one during checkout.',
              style: textTheme.bodyMedium,
            )
          else
            for (final Address address in addresses)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(address.fullName, style: textTheme.titleSmall),
                            Text(address.fullAddress, style: textTheme.bodySmall),
                            Text(address.phone, style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove address',
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => profile.removeAddress(address.id),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
