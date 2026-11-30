import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_navigator.dart';
import '../core/formatters.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../providers/main_shell_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/profile_provider.dart';
import '../widgets/app_button.dart';
import '../widgets/app_containers.dart';
import '../widgets/app_feedback.dart';
import '../widgets/order_widgets.dart';
import '../widgets/product_image.dart';

/// Confirmation shown right after an order is placed.
class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final profile = context.watch<ProfileProvider>();
    final shell = context.read<MainShellProvider>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 32),
              const SuccessCheck(),
              const SizedBox(height: 28),
              Text(
                'Order placed!',
                style: textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Asante, ${profile.name}! Order ${order.id} has been received '
                'and is being prepared.',
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              AppCard(
                child: Column(
                  children: [
                    SummaryRow(
                      label: 'Total',
                      value: Formatters.price(order.total),
                      emphasized: true,
                    ),
                    SummaryRow(label: 'Payment', value: order.payment.label),
                    SummaryRow(
                      label: 'Delivery',
                      value: '${order.delivery.label} · ${order.delivery.eta}',
                    ),
                    SummaryRow(
                      label: 'Arriving by',
                      value: Formatters.date(order.estimatedDelivery),
                    ),
                    SummaryRow(
                      label: 'Deliver to',
                      value: order.address.summary,
                      note: order.address.fullName,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              AppButton(
                label: 'Track my order',
                icon: Icons.receipt_long_rounded,
                onPressed: () {
                  AppNavigator.popToRoot(context);
                  shell.setIndex(MainShellProvider.profileIndex);
                  AppNavigator.open(context, const OrdersScreen());
                },
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Continue shopping',
                variant: AppButtonVariant.outline,
                onPressed: () {
                  AppNavigator.popToRoot(context);
                  shell.setIndex(MainShellProvider.homeIndex);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Order history with a status filter.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>().orders;
    final filter = _filter;
    final visible = filter == null
        ? orders
        : orders.where((order) => order.status == filter).toList();
    final shell = context.read<MainShellProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'Orders you place will appear here so you can track them.',
              actionLabel: 'Start shopping',
              onAction: () {
                AppNavigator.popToRoot(context);
                shell.setIndex(MainShellProvider.exploreIndex);
              },
            )
          : Column(
              children: [
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final status in <OrderStatus?>[null, ...OrderStatus.values])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(status?.label ?? 'All'),
                            selected: _filter == status,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _filter = status),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: visible.isEmpty
                      ? EmptyState(
                          icon: Icons.filter_list_off_rounded,
                          title: 'No ${filter?.label.toLowerCase() ?? ''} orders',
                          message: 'Try a different filter.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: visible.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) => OrderCard(
                            order: visible[index],
                            onTap: () => AppNavigator.open(
                              context,
                              OrderDetailScreen(orderId: visible[index].id),
                            ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

/// Full details + tracking timeline for one order.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final order = context.select<OrdersProvider, Order?>(
      (provider) => provider.orderById(orderId),
    );

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order')),
        body: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order not found',
          message: "We couldn't find that order.",
          actionLabel: 'Back to orders',
          onAction: () => AppNavigator.pop(context),
        ),
      );
    }

    final orders = context.read<OrdersProvider>();
    final cart = context.read<CartProvider>();
    final shell = context.read<MainShellProvider>();

    return Scaffold(
      appBar: AppBar(title: Text('Order ${order.id}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: order.status.color.withValues(alpha: 0.12),
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                  ),
                  child: Icon(order.status.icon, color: order.status.color),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.status.label, style: textTheme.titleMedium),
                      Text(
                        order.status == OrderStatus.cancelled
                            ? 'Cancelled on ${Formatters.date(order.placedAt)}'
                            : 'Estimated delivery ${Formatters.date(order.estimatedDelivery)}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tracking', style: textTheme.titleMedium),
                const SizedBox(height: 16),
                OrderTimeline(order: order),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Formatters.count(order.itemCount, 'item'),
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                for (final item in order.items) _OrderItemRow(item: item),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Delivery details', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                InfoTile(
                  icon: Icons.location_on_outlined,
                  title: order.address.fullName,
                  subtitle:
                      '${order.address.fullAddress} · ${order.address.phone}',
                ),
                const SizedBox(height: 12),
                InfoTile(
                  icon: order.delivery.icon,
                  title: order.delivery.label,
                  subtitle: order.delivery.eta,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Payment', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                InfoTile(
                  icon: order.payment.icon,
                  title: order.payment.label,
                  subtitle: order.promoCode == null
                      ? null
                      : 'Promo code ${order.promoCode} applied',
                ),
                const SizedBox(height: 12),
                const Divider(height: 16),
                SummaryRow(
                  label: 'Subtotal',
                  value: Formatters.price(order.subtotal),
                ),
                if (order.discount > 0)
                  SummaryRow(
                    label: 'Discount',
                    value: '- ${Formatters.price(order.discount)}',
                    valueColor: scheme.primary,
                  ),
                SummaryRow(
                  label: 'Delivery',
                  value: order.shipping == 0
                      ? 'Free'
                      : Formatters.price(order.shipping),
                ),
                SummaryRow(
                  label: 'Total',
                  value: Formatters.price(order.total),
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
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Reorder',
                  icon: Icons.replay_rounded,
                  variant: AppButtonVariant.outline,
                  onPressed: () {
                    orders.reorder(order, cart);
                    AppFeedback.snackbar(
                      context,
                      'Items added to your cart',
                      actionLabel: 'View cart',
                      onAction: () {
                        AppNavigator.popToRoot(context);
                        shell.setIndex(MainShellProvider.cartIndex);
                      },
                    );
                  },
                ),
              ),
              if (order.canCancel) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Cancel order',
                    variant: AppButtonVariant.danger,
                    onPressed: () async {
                      final confirmed = await AppFeedback.confirm(
                        context,
                        title: 'Cancel this order?',
                        message:
                            'Order ${order.id} will be cancelled and any payment refunded.',
                        confirmLabel: 'Cancel order',
                        destructive: true,
                      );
                      if (confirmed && context.mounted) {
                        orders.cancelOrder(order.id);
                        AppFeedback.snackbar(
                          context,
                          'Order ${order.id} cancelled',
                        );
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(10)),
            child: SizedBox(
              width: 60,
              height: 60,
              child: ProductImage(imageAsset: item.imageAsset),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.variantLabel != null)
                  Text(item.variantLabel!, style: textTheme.bodySmall),
                Text(
                  '${Formatters.price(item.unitPrice)} × ${item.quantity}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            Formatters.price(item.lineTotal),
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
