import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_navigator.dart';
import '../core/formatters.dart';
import '../core/pricing.dart';
import '../core/theme/app_colors.dart';
import '../models/address.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_containers.dart';
import '../widgets/app_feedback.dart';
import '../widgets/product_image.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String? _selectedAddressId;
  DeliveryMethod _delivery = DeliveryMethod.standard;
  PaymentMethod _payment = PaymentMethod.momo;
  bool _phoneError = false;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    _phoneController.text = profile.phone;
    _selectedAddressId = profile.defaultAddress?.id;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _addAddress() {
    unawaited(AppFeedback.showSheet<void>(
      context,
      (sheetContext) => _AddressFormSheet(
        onSaved: (address) {
          context.read<ProfileProvider>().addAddress(address);
          setState(() => _selectedAddressId = address.id);
        },
      ),
    ));
  }

  static final RegExp _phonePattern = RegExp(r'^(\+?256|0)\d{9}$');

  bool _validate(Address? address) {
    if (address == null) {
      AppFeedback.snackbar(context, 'Please add a delivery address');
      return false;
    }
    if (_payment.requiresPhone) {
      final normalized = _phoneController.text.replaceAll(RegExp(r'[\s()-]'), '');
      if (!_phonePattern.hasMatch(normalized)) {
        setState(() => _phoneError = true);
        AppFeedback.snackbar(
          context,
          'Enter a valid mobile money number, e.g. +256 7XX XXX XXX',
        );
        return false;
      }
    }
    return true;
  }

  Future<void> _placeOrder() async {
    final profile = context.read<ProfileProvider>();
    final cart = context.read<CartProvider>();
    final orders = context.read<OrdersProvider>();
    final address =
        profile.addressById(_selectedAddressId ?? '') ?? profile.defaultAddress;
    if (!_validate(address)) {
      return;
    }

    setState(() => _placing = true);
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => PopScope(
          canPop: false,
          child: Center(
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Placing your order…'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) {
      return;
    }
    final order = orders.placeOrder(
      cart: cart,
      address: address,
      payment: _payment,
      delivery: _delivery,
    );
    Navigator.of(context, rootNavigator: true).pop();
    if (!mounted) {
      return;
    }
    AppNavigator.popToRoot(context);
    AppNavigator.open(context, OrderSuccessScreen(order: order));
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final cart = context.watch<CartProvider>();
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: EmptyState(
          icon: Icons.shopping_cart_checkout_outlined,
          title: 'Nothing to check out',
          message: 'Your cart is empty. Add a few products first.',
          actionLabel: 'Back to shopping',
          onAction: () => AppNavigator.pop(context),
        ),
      );
    }

    final totals = PricingCalculator.totals(
      subtotal: cart.subtotal,
      promo: cart.promo,
      delivery: _delivery,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const _SectionTitle('1 · Delivery address'),
          if (profile.addresses.isEmpty)
            AppCard(
              child: Column(
                children: [
                  const Icon(Icons.add_location_alt_outlined, size: 32),
                  const SizedBox(height: 8),
                  Text('No saved addresses yet', style: textTheme.titleSmall),
                  const SizedBox(height: 12),
                  AppButton(
                    label: 'Add delivery address',
                    icon: Icons.add_rounded,
                    variant: AppButtonVariant.outline,
                    onPressed: _addAddress,
                  ),
                ],
              ),
            )
          else ...[
            for (final address in profile.addresses)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _SelectableCard(
                  selected: _selectedAddressId == address.id,
                  onTap: () => setState(() => _selectedAddressId = address.id),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: scheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    address.fullName,
                                    style: textTheme.titleSmall,
                                  ),
                                ),
                                Text(address.phone, style: textTheme.bodySmall),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              address.fullAddress,
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addAddress,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add new address'),
              ),
            ),
          ],
          const _SectionTitle('2 · Delivery method'),
          Row(
            children: [
              for (final method in DeliveryMethod.values)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: method == DeliveryMethod.standard ? 8 : 0,
                    ),
                    child: _SelectableCard(
                      selected: _delivery == method,
                      onTap: () => setState(() => _delivery = method),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            method == DeliveryMethod.standard
                                ? Icons.local_shipping_outlined
                                : Icons.bolt_rounded,
                            color: scheme.onPrimaryContainer,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            method.label,
                            style: textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            method.eta,
                            style: textTheme.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            method.fee == 0
                                ? 'Free'
                                : Formatters.price(method.fee),
                            style: textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const _SectionTitle('3 · Payment method'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Column(
              children: [
                for (final method in PaymentMethod.values)
                  _PaymentTile(
                    method: method,
                    selected: _payment == method,
                    onTap: () => setState(() {
                      _payment = method;
                      _phoneError = false;
                    }),
                  ),
              ],
            ),
          ),
          if (_payment.requiresPhone)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                onChanged: (_) {
                  if (_phoneError) {
                    setState(() => _phoneError = false);
                  }
                },
                decoration: InputDecoration(
                  labelText: '${_payment.label} number',
                  hintText: '+256 7XX XXX XXX',
                  prefixIcon: const Icon(Icons.phone_android_rounded),
                  errorText: _phoneError
                      ? 'Enter a valid number, e.g. +256 7XX XXX XXX'
                      : null,
                ),
              ),
            ),
          const _SectionTitle('4 · Order summary'),
          AppCard(
            child: Column(
              children: [
                for (final item in cart.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.circular(8),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: ProductImage(
                              imageAsset: item.product.imageAsset,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.name,
                                style: textTheme.bodyMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (item.variantLabel != null)
                                Text(
                                  item.variantLabel!,
                                  style: textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        Text('× ${item.quantity}', style: textTheme.bodySmall),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.price(item.lineTotal),
                          style: textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 24),
                SummaryRow(
                  label: 'Subtotal',
                  value: Formatters.price(totals.subtotal),
                ),
                if (totals.discount > 0)
                  SummaryRow(
                    label: 'Discount (${cart.promo?.code ?? ''})',
                    value: '- ${Formatters.price(totals.discount)}',
                    valueColor: AppColors.success,
                  ),
                SummaryRow(
                  label: 'Delivery (${_delivery.label})',
                  value: totals.shipping == 0
                      ? 'Free'
                      : Formatters.price(totals.shipping),
                ),
                const Divider(height: 16),
                SummaryRow(
                  label: 'Total',
                  value: Formatters.price(totals.total),
                  emphasized: true,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: AppButton(
            label: 'Place order · ${Formatters.price(totals.total)}',
            icon: Icons.lock_rounded,
            loading: _placing,
            onPressed: profile.addresses.isEmpty ? null : _placeOrder,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
      child: Text(
        title,
        style: textTheme.titleMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _SelectableCard extends StatelessWidget {
  const _SelectableCard({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer.withValues(alpha: 0.5) : scheme.surface,
          borderRadius: const BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(child: child),
            const SizedBox(width: 8),
            Icon(
              selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(method.icon, color: scheme.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                method.label,
                style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressFormSheet extends StatefulWidget {
  const _AddressFormSheet({required this.onSaved});

  final ValueChanged<Address> onSaved;

  @override
  State<_AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<_AddressFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    _nameController.text = profile.name;
    _phoneController.text = profile.phone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _noteController.dispose();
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
    widget.onSaved(
      Address(
        id: 'addr-${DateTime.now().microsecondsSinceEpoch}',
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        street: _streetController.text.trim(),
        city: _cityController.text.trim(),
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      ),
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
              Text('New address', style: textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) => _required(value, 'your full name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) => _required(value, 'a phone number'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _streetController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Street address',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                validator: (value) => _required(value, 'a street address'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cityController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'City / town',
                  prefixIcon: Icon(Icons.location_city_outlined),
                ),
                validator: (value) => _required(value, 'a city or town'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Delivery note (optional)',
                  hintText: 'e.g. Gate colour, landmark',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Save address',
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
