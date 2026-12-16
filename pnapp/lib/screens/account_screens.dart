import 'package:flutter/material.dart';
import '../models/pn_models.dart';
import '../services/pn_store.dart';
import '../theme/pn_theme.dart';

Scaffold _pnSubPage({
  required BuildContext context,
  required String title,
  required Widget body,
  double maxWidth = 640,
  bool showBack = true,
}) {
  return Scaffold(
    backgroundColor: PnColors.bg,
    appBar: AppBar(
      automaticallyImplyLeading: showBack,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.chevron_left_rounded, size: 28),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      title: Text(title),
    ),
    body: PnWebFrame(
      maxWidth: maxWidth,
      child: body,
    ),
  );
}

Widget buildOrderStatusBadge(String status) {
  Color bg = PnColors.shippingBg;
  Color fg = PnColors.shippingText;
  if (status == 'Delivered') {
    bg = PnColors.deliveredBg;
    fg = PnColors.deliveredText;
  } else if (status == 'Pending') {
    bg = PnColors.pendingBg;
    fg = PnColors.pendingText;
  }
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      status,
      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: fg),
    ),
  );
}

Widget buildOrderThumbnailsRow(OrderEntry order) {
  final visible = order.items.take(2).toList();
  final remaining = (order.items.length - visible.length) + order.extraCountDisplay;
  return Row(
    children: [
      ...visible.map(
        (item) => Container(
          width: 78,
          height: 92,
          margin: const EdgeInsets.only(right: 10),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: PnColors.cardGray,
            borderRadius: BorderRadius.circular(14),
          ),
          child: PnAssetImage(path: item.product.imageAsset, fit: BoxFit.contain),
        ),
      ),
      if (remaining > 0)
        Container(
          width: 78,
          height: 92,
          decoration: BoxDecoration(
            color: const Color(0xFFEAEAF0),
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '+$remaining',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: PnColors.dark,
              ),
            ),
          ),
        ),
    ],
  );
}

/// Screen 8 (`223520.png`): My Orders Screen
class MyOrdersScreen extends StatefulWidget {
  final PnStore store;
  const MyOrdersScreen({super.key, required this.store});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  String _tab = 'All';
  static const _tabs = ['All', 'Pending', 'Shipping', 'Delivered'];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final filtered = widget.store.orders.where((o) {
          if (_tab == 'All') return true;
          return o.status == _tab;
        }).toList();

        return _pnSubPage(
          context: context,
          title: 'My Orders',
          maxWidth: 720,
          body: Column(
            children: [
              Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _tabs.map((t) {
                      final active = _tab == t;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = t),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                            decoration: BoxDecoration(
                              color: active ? PnColors.pinkVibrant : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: active ? PnColors.pinkVibrant : PnColors.borderGray,
                              ),
                            ),
                            child: Text(
                              t,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: active ? Colors.white : PnColors.dark,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No orders in this status yet.',
                          style: TextStyle(color: PnColors.muted),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 16),
                        itemBuilder: (context, idx) {
                          final order = filtered[idx];
                          return Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: PnColors.borderGray.withValues(alpha: 0.7)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      order.orderCode,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w800,
                                        color: PnColors.dark,
                                      ),
                                    ),
                                    buildOrderStatusBadge(order.status),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  order.dateText,
                                  style: const TextStyle(fontSize: 13, color: PnColors.muted),
                                ),
                                const SizedBox(height: 14),
                                buildOrderThumbnailsRow(order),
                                const SizedBox(height: 16),
                                Text(
                                  'Total: \$${order.totalAmount.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: PnColors.dark,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  height: 44,
                                  child: OutlinedButton(
                                    onPressed: () {
                                      if (order.status == 'Shipping' || order.status == 'Pending') {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => TrackOrderScreen(order: order),
                                          ),
                                        );
                                      } else {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => OrderDetailsScreen(order: order),
                                          ),
                                        );
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: PnColors.pinkVibrant,
                                      side: const BorderSide(color: PnColors.pinkVibrant, width: 1.2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'View Details',
                                          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                                        ),
                                        SizedBox(width: 6),
                                        Icon(Icons.arrow_forward_rounded, size: 18),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Screen 9 (`223647.png`): Order Details Screen
class OrderDetailsScreen extends StatelessWidget {
  final OrderEntry order;
  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return _pnSubPage(
      context: context,
      title: 'Order Details',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.orderCode,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: PnColors.dark),
                      ),
                      buildOrderStatusBadge(order.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(order.dateText, style: const TextStyle(fontSize: 13.5, color: PnColors.muted)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Items in this order',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: PnColors.dark),
                      ),
                      Text(
                        '${order.totalItemsCount} items',
                        style: const TextStyle(fontSize: 13.5, color: PnColors.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  buildOrderThumbnailsRow(order),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Order total',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: PnColors.dark),
                  ),
                  Text(
                    '\$${order.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: PnColors.dark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: PnColors.dark,
                  side: const BorderSide(color: PnColors.borderGray),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Back to My Orders',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 10 (`223810.png`): Track Order Screen
class TrackOrderScreen extends StatelessWidget {
  final OrderEntry order;
  const TrackOrderScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final isDelivered = order.status == 'Delivered';
    final isShipping = order.status == 'Shipping';

    return _pnSubPage(
      context: context,
      title: 'Track Order',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.orderCode,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: PnColors.dark),
                      ),
                      buildOrderStatusBadge(order.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Ordered ${order.dateText}', style: const TextStyle(fontSize: 13.5, color: PnColors.muted)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Delivery progress',
                    style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: PnColors.dark),
                  ),
                  const SizedBox(height: 16),
                  _stepRow(
                    number: '1',
                    title: 'Order placed',
                    subtitle: order.dateText,
                    isCurrent: order.status == 'Pending',
                  ),
                  const SizedBox(height: 16),
                  _stepRow(
                    number: '2',
                    title: 'Shipping',
                    subtitle: 'Your order is on its way.',
                    isCurrent: isShipping,
                  ),
                  const SizedBox(height: 16),
                  _stepRow(
                    number: '3',
                    title: 'Delivered',
                    subtitle: isDelivered ? 'Package delivered.' : 'Not yet delivered.',
                    isCurrent: isDelivered,
                    muted: !isDelivered,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Items in this order',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: PnColors.dark),
                      ),
                      Text(
                        '${order.totalItemsCount} items',
                        style: const TextStyle(fontSize: 13.5, color: PnColors.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  buildOrderThumbnailsRow(order),
                  const SizedBox(height: 14),
                  Text(
                    'Total: \$${order.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: PnColors.dark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: PnColors.dark,
                  side: const BorderSide(color: PnColors.borderGray),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Back to My Orders',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepRow({
    required String number,
    required String title,
    required String subtitle,
    required bool isCurrent,
    bool muted = false,
  }) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: isCurrent ? PnColors.pinkBadgeBg : PnColors.cardGray,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: isCurrent ? PnColors.pinkDark : PnColors.muted,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: muted ? PnColors.muted : PnColors.dark,
                ),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 13, color: PnColors.muted)),
            ],
          ),
        ),
        if (isCurrent)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
            decoration: BoxDecoration(
              color: PnColors.pinkBadgeBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Current',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: PnColors.pinkDark),
            ),
          ),
      ],
    );
  }
}

/// Screen 18 (`223657.png`): My Address Screen
class MyAddressScreen extends StatelessWidget {
  final PnStore store;
  const MyAddressScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return _pnSubPage(
          context: context,
          title: 'My Address',
          body: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saved addresses',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: PnColors.dark),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Manage the delivery address used at checkout.',
                  style: TextStyle(fontSize: 13.5, color: PnColors.muted),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: ListView.separated(
                    itemCount: store.addresses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, idx) {
                      final addr = store.addresses[idx];
                      return GestureDetector(
                        onTap: () => store.setDefaultAddress(addr.id),
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: addr.isDefault ? PnColors.pinkVibrant.withValues(alpha: 0.4) : PnColors.borderGray,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: PnColors.cardGray,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(Icons.location_on_outlined, color: PnColors.dark),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          addr.fullName,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: PnColors.dark,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        const Text(
                                          'Shipping address',
                                          style: TextStyle(fontSize: 13, color: PnColors.muted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (addr.isDefault)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: PnColors.pinkBadgeBg,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Text(
                                        'Default',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: PnColors.pinkDark,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                addr.address,
                                style: const TextStyle(fontSize: 14.5, color: PnColors.dark),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                addr.phone,
                                style: const TextStyle(fontSize: 13.5, color: PnColors.muted),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(height: 1, color: PnColors.borderGray),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddOrEditAddressScreen(
                                        store: store,
                                        existing: addr,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Edit address',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: PnColors.pinkDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddOrEditAddressScreen(store: store),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PnColors.pinkVibrant,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                    ),
                    child: const Text(
                      'Add New Address',
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Screens 19 & 20 (`223749.png` & `223801.png`): Add New Address / Edit Address
class AddOrEditAddressScreen extends StatefulWidget {
  final PnStore store;
  final AddressModel? existing;

  const AddOrEditAddressScreen({super.key, required this.store, this.existing});

  @override
  State<AddOrEditAddressScreen> createState() => _AddOrEditAddressScreenState();
}

class _AddOrEditAddressScreenState extends State<AddOrEditAddressScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _addrCtrl;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.fullName ?? '');
    _phoneCtrl = TextEditingController(text: widget.existing?.phone ?? '');
    _addrCtrl = TextEditingController(text: widget.existing?.address ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addrCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _pnSubPage(
      context: context,
      title: _isEdit ? 'Edit Address' : 'Add New Address',
      maxWidth: 560,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEdit ? 'Update delivery details' : 'Delivery details',
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: PnColors.dark),
            ),
            const SizedBox(height: 6),
            Text(
              _isEdit
                  ? 'Review the address used for your deliveries.'
                  : 'Enter the recipient and where you’d like orders delivered.',
              style: const TextStyle(fontSize: 13.5, color: PnColors.muted),
            ),
            const SizedBox(height: 20),
            _fieldLabel('Full name'),
            _textBox(_nameCtrl, 'Enter recipient name'),
            const SizedBox(height: 16),
            _fieldLabel('Phone number'),
            _textBox(_phoneCtrl, '+855'),
            const SizedBox(height: 16),
            _fieldLabel('Address'),
            _textBox(_addrCtrl, 'Street, district, city or province'),
            const SizedBox(height: 16),
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on_outlined, size: 20, color: PnColors.dark),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Use an address where the recipient can receive the package.',
                    style: TextStyle(fontSize: 13, color: PnColors.muted, height: 1.4),
                  ),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  final name = _nameCtrl.text.trim().isEmpty ? 'Von Panha' : _nameCtrl.text.trim();
                  final phone = _phoneCtrl.text.trim().isEmpty ? '+855 12 345 678' : _phoneCtrl.text.trim();
                  final addr = _addrCtrl.text.trim().isEmpty
                      ? 'Kour Srov, Siem Reap, Cambodia'
                      : _addrCtrl.text.trim();
                  if (_isEdit) {
                    widget.store.updateAddress(widget.existing!.id, name, phone, addr);
                  } else {
                    widget.store.addAddress(name, phone, addr);
                  }
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: PnColors.pinkVibrant,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                child: Text(
                  _isEdit ? 'Save Changes' : 'Save Address',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: PnColors.dark),
      ),
    );
  }

  Widget _textBox(TextEditingController ctrl, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PnColors.borderGray),
      ),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: PnColors.muted, fontSize: 14),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }
}

/// Screen 21 (`223707.png`): Payment Methods Screen
class PaymentMethodsScreen extends StatelessWidget {
  final PnStore store;
  const PaymentMethodsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final methods = [
          ('ABA Pay', 'Digital payment'),
          ('Wing Pay', 'Digital payment'),
          ('Cash on Delivery', 'Pay when your order arrives'),
        ];

        return _pnSubPage(
          context: context,
          title: 'Payment Methods',
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Available methods',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: PnColors.dark),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose one of these payment options at checkout.',
                  style: TextStyle(fontSize: 13.5, color: PnColors.muted),
                ),
                const SizedBox(height: 18),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PnColors.borderGray),
                  ),
                  child: Column(
                    children: List.generate(methods.length, (i) {
                      final (title, sub) = methods[i];
                      final selected = store.selectedPaymentMethod == title;
                      return Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => store.selectPayment(title),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  PnPaymentBadge(method: title),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          title,
                                          style: const TextStyle(
                                            fontSize: 15.5,
                                            fontWeight: FontWeight.w800,
                                            color: PnColors.dark,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(sub, style: const TextStyle(fontSize: 13, color: PnColors.muted)),
                                      ],
                                    ),
                                  ),
                                  if (selected)
                                    const Icon(Icons.check_circle_rounded, color: PnColors.pinkVibrant, size: 22),
                                ],
                              ),
                            ),
                          ),
                          if (i < methods.length - 1)
                            const Divider(height: 1, indent: 16, endIndent: 16, color: PnColors.borderGray),
                        ],
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: PnColors.borderGray),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: PnColors.cardGray,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.info_outline_rounded, color: PnColors.dark),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Choose at checkout',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: PnColors.dark),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Review your payment method before placing your order.',
                              style: TextStyle(fontSize: 13, color: PnColors.muted, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Screen 22 (`223722.png`): Notifications Screen
class NotificationsScreen extends StatelessWidget {
  final PnStore store;
  const NotificationsScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final unread = store.notifications.where((n) => n.isUnread).toList();
        final earlier = store.notifications.where((n) => !n.isUnread).toList();

        return _pnSubPage(
          context: context,
          title: 'Notifications',
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Unread',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: PnColors.dark),
                    ),
                    if (unread.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: PnColors.pinkBadgeBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${unread.length} new',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: PnColors.pinkDark,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ...unread.map((n) => _notifCard(context, n, isUnread: true)),
                if (earlier.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Text(
                    'Earlier',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: PnColors.dark),
                  ),
                  const SizedBox(height: 12),
                  ...earlier.map((n) => _notifCard(context, n, isUnread: false)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _notifCard(BuildContext context, NotificationItem n, {required bool isUnread}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PnColors.borderGray),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isUnread ? PnColors.pinkSoft : PnColors.cardGray,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isUnread ? Icons.assignment_outlined : Icons.notifications_none_rounded,
              color: PnColors.dark,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n.title,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: PnColors.dark),
                ),
                const SizedBox(height: 4),
                Text(
                  n.message,
                  style: const TextStyle(fontSize: 13.5, color: PnColors.muted, height: 1.35),
                ),
                const SizedBox(height: 8),
                if (isUnread)
                  GestureDetector(
                    onTap: () {
                      store.markNotificationRead(n.id);
                      final order = store.findOrderByCode(n.orderCode);
                      if (order != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => order.status == 'Shipping'
                                ? TrackOrderScreen(order: order)
                                : OrderDetailsScreen(order: order),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      'View order details',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: PnColors.pinkDark),
                    ),
                  )
                else if (n.dateLabel != null)
                  Text(n.dateLabel!, style: const TextStyle(fontSize: 12.5, color: PnColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen 23 (`223734.png`): Help & Support Screen
class HelpSupportScreen extends StatefulWidget {
  final PnStore store;
  const HelpSupportScreen({super.key, required this.store});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  int _expandedIndex = 0;

  static const _faqs = [
    (
      'Where can I see my order status?',
      'Open My Orders and select an order to see its current status and details.'
    ),
    (
      'How do I change my shipping address?',
      'Go to Profile > My Address (or tap Manage at Checkout) to edit or add a delivery address.'
    ),
    (
      'Which payment methods can I use?',
      'PN Fashion supports ABA Pay, Wing Pay, and Cash on Delivery across Cambodia.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _pnSubPage(
      context: context,
      title: 'Help & Support',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: PnColors.pinkSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.help_outline_rounded, color: PnColors.dark),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How can I help?',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: PnColors.dark),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Find answers about your orders, delivery, and payment.',
                          style: TextStyle(fontSize: 13.5, color: PnColors.muted, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Frequently asked questions',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: PnColors.dark),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Column(
                children: List.generate(_faqs.length, (i) {
                  final (q, a) = _faqs[i];
                  final open = _expandedIndex == i;
                  return Column(
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => setState(() => _expandedIndex = open ? -1 : i),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      q,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: PnColors.dark,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    open ? Icons.keyboard_arrow_up_rounded : Icons.chevron_right_rounded,
                                    color: PnColors.muted,
                                  ),
                                ],
                              ),
                              if (open) ...[
                                const SizedBox(height: 8),
                                Text(
                                  a,
                                  style: const TextStyle(fontSize: 13.5, color: PnColors.muted, height: 1.4),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (i < _faqs.length - 1)
                        const Divider(height: 1, indent: 16, endIndent: 16, color: PnColors.borderGray),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => MyOrdersScreen(store: widget.store)),
                  );
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: PnColors.dark,
                  side: const BorderSide(color: PnColors.borderGray),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Go to My Orders',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 24 (`223819.png`): About PN Fashion Screen
class AboutPnFashionScreen extends StatelessWidget {
  final PnStore store;
  final VoidCallback? onShopByCategory;

  const AboutPnFashionScreen({
    super.key,
    required this.store,
    this.onShopByCategory,
  });

  @override
  Widget build(BuildContext context) {
    return _pnSubPage(
      context: context,
      title: 'About PN Fashion',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const PnBrandBannerCard(),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wear Your Style',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: PnColors.dark),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'PN Fashion brings T-shirts, hoodies, dresses, pants, and accessories together in one place. Browse the collections, save your favorites, and follow your orders.',
                    style: TextStyle(fontSize: 14, color: PnColors.muted, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Explore PN Fashion',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: PnColors.dark),
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      onShopByCategory?.call();
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Shop by category',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: PnColors.dark),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Discover clothing and accessories',
                                  style: TextStyle(fontSize: 13, color: PnColors.muted),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: PnColors.muted),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 18, color: PnColors.borderGray),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => HelpSupportScreen(store: store)),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Help & Support',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: PnColors.dark),
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Find answers about orders and payments',
                                  style: TextStyle(fontSize: 13, color: PnColors.muted),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: PnColors.muted),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 14 (`223541.png`): Login Screen
class LoginScreen extends StatefulWidget {
  final PnStore store;
  final bool isAuthGate;

  const LoginScreen({
    super.key,
    required this.store,
    this.isAuthGate = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _pnSubPage(
      context: context,
      title: 'Login',
      maxWidth: 480,
      showBack: !widget.isAuthGate,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PnBrandBannerCard(),
            const SizedBox(height: 26),
            const Text(
              'Welcome back',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: PnColors.dark),
            ),
            const SizedBox(height: 6),
            const Text(
              'Sign in to find your favorites and view your orders.',
              style: TextStyle(fontSize: 13.5, color: PnColors.muted),
            ),
            const SizedBox(height: 22),
            const Text('Email address', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            _authInput(
              controller: _emailCtrl,
              hint: 'you@example.com',
              icon: Icons.mail_outline_rounded,
            ),
            const SizedBox(height: 18),
            const Text('Password', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            _authInput(
              controller: _passCtrl,
              hint: 'Enter your password',
              icon: Icons.lock_outline_rounded,
              obscure: _obscure,
              trailing: IconButton(
                icon: Icon(
                  _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: PnColors.muted,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ForgotPasswordScreen(
                        store: widget.store,
                        prefillEmail: _emailCtrl.text.trim(),
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: PnColors.dark,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter your email and password.'),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }
                  final err = widget.store.signIn(_emailCtrl.text, _passCtrl.text);
                  if (err != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(err),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }
                  if (!widget.isAuthGate && Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: PnColors.pinkVibrant,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Sign In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 22),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('New to PN Fashion? ', style: TextStyle(fontSize: 13.5, color: PnColors.muted)),
                  GestureDetector(
                    onTap: () {
                      if (widget.isAuthGate) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => CreateAccountScreen(store: widget.store)),
                        );
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => CreateAccountScreen(store: widget.store)),
                        );
                      }
                    },
                    child: const Text(
                      'Create an account',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: PnColors.dark,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 15 (`223550.png`): Create Account Screen
class CreateAccountScreen extends StatefulWidget {
  final PnStore store;
  const CreateAccountScreen({super.key, required this.store});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _pnSubPage(
      context: context,
      title: 'Create Account',
      maxWidth: 480,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PnBrandBannerCard(),
            const SizedBox(height: 24),
            const Text(
              'Join PN Fashion',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: PnColors.dark),
            ),
            const SizedBox(height: 6),
            const Text(
              'Create an account to save styles and keep track of your orders.',
              style: TextStyle(fontSize: 13.5, color: PnColors.muted, height: 1.4),
            ),
            const SizedBox(height: 20),
            const Text('Full name', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            _authInput(
              controller: _nameCtrl,
              hint: 'Enter your name',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 16),
            const Text('Email address', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            _authInput(
              controller: _emailCtrl,
              hint: 'you@example.com',
              icon: Icons.mail_outline_rounded,
            ),
            const SizedBox(height: 16),
            const Text('Password', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            _authInput(
              controller: _passCtrl,
              hint: 'Create a password',
              icon: Icons.lock_outline_rounded,
              obscure: _obscure,
              trailing: IconButton(
                icon: Icon(
                  _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: PnColors.muted,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  final err = widget.store.registerAccount(
                    _nameCtrl.text,
                    _emailCtrl.text,
                    _passCtrl.text,
                  );
                  if (err != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(err),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: PnColors.pinkVibrant,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Create Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Already have an account? ', style: TextStyle(fontSize: 13.5, color: PnColors.muted)),
                GestureDetector(
                  onTap: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => LoginScreen(store: widget.store)),
                      );
                    }
                  },
                  child: const Text(
                    'Sign in',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: PnColors.dark,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 16 (`223600.png`): Forgot Password Screen (Real Email Verification + Reset)
class ForgotPasswordScreen extends StatefulWidget {
  final PnStore? store;
  final String? prefillEmail;

  const ForgotPasswordScreen({super.key, this.store, this.prefillEmail});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final TextEditingController _emailCtrl;
  final _codeCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _codeSent = false;
  String? _demoCode;
  String? _errorText;
  bool _obscureNew = true;

  @override
  void initState() {
    super.initState();
    _emailCtrl = TextEditingController(text: widget.prefillEmail ?? '');
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  void _sendCode() {
    final store = widget.store;
    if (store == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ResetPasswordInboxScreen()),
      );
      return;
    }
    final code = store.requestPasswordResetCode(_emailCtrl.text);
    if (code == null) {
      setState(() {
        _errorText = 'No registered account found for "${_emailCtrl.text.trim()}".';
        _codeSent = false;
      });
      return;
    }
    setState(() {
      _errorText = null;
      _codeSent = true;
      _demoCode = code;
    });
  }

  void _submitReset() {
    final store = widget.store;
    if (store == null) return;
    if (_newPassCtrl.text != _confirmPassCtrl.text) {
      setState(() => _errorText = 'New password and confirm password do not match.');
      return;
    }
    final err = store.resetPasswordWithEmail(
      email: _emailCtrl.text,
      code: _codeCtrl.text,
      newPassword: _newPassCtrl.text,
    );
    if (err != null) {
      setState(() => _errorText = err);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password reset successfully! You can now sign in with your new password.'),
        backgroundColor: PnColors.deliveredText,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return _pnSubPage(
      context: context,
      title: 'Reset Password',
      maxWidth: 480,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: PnColors.pinkSoft,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.lock_reset_rounded, size: 36, color: PnColors.pinkVibrant),
            ),
            const SizedBox(height: 18),
            Text(
              _codeSent ? 'Verify Email & Set Password' : 'Forgot your password?',
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: PnColors.dark),
            ),
            const SizedBox(height: 8),
            Text(
              _codeSent
                  ? 'Enter the 6-digit verification code sent to ${_emailCtrl.text.trim()} and choose a new password.'
                  : 'Enter the registered email address for your PN-Fashion account to verify and reset your password.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, color: PnColors.muted, height: 1.45),
            ),
            const SizedBox(height: 20),
            if (_errorText != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4)),
                ),
                child: Text(
                  _errorText!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (_codeSent && _demoCode != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PnColors.pinkSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: PnColors.pinkVibrant.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.mark_email_read_rounded, color: PnColors.pinkVibrant, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Verification Code: $_demoCode',
                        style: const TextStyle(
                          color: PnColors.dark,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Registered Email', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 8),
            _authInput(
              controller: _emailCtrl,
              hint: 'you@example.com',
              icon: Icons.mail_outline_rounded,
            ),
            if (_codeSent) ...[
              const SizedBox(height: 14),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('6-Digit Verification Code', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 8),
              _authInput(
                controller: _codeCtrl,
                hint: 'Enter 6-digit code',
                icon: Icons.verified_outlined,
              ),
              const SizedBox(height: 14),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('New Password', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 8),
              _authInput(
                controller: _newPassCtrl,
                hint: 'Minimum 6 characters',
                icon: Icons.lock_outline_rounded,
                obscure: _obscureNew,
                trailing: IconButton(
                  icon: Icon(
                    _obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    color: PnColors.muted,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscureNew = !_obscureNew),
                ),
              ),
              const SizedBox(height: 14),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Confirm New Password', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 8),
              _authInput(
                controller: _confirmPassCtrl,
                hint: 'Re-enter new password',
                icon: Icons.lock_outline_rounded,
                obscure: _obscureNew,
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _codeSent ? _submitReset : _sendCode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: PnColors.pinkVibrant,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  _codeSent ? 'Reset Password' : 'Verify Email & Send Code',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 18),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Text(
                'Back',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: PnColors.dark,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Edit Profile Name & Change Password Screen (Works for BOTH Customer & Admin)
class EditProfilePasswordScreen extends StatefulWidget {
  final PnStore store;

  const EditProfilePasswordScreen({super.key, required this.store});

  @override
  State<EditProfilePasswordScreen> createState() => _EditProfilePasswordScreenState();
}

class _EditProfilePasswordScreenState extends State<EditProfilePasswordScreen> {
  late final TextEditingController _nameCtrl;
  final _oldPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscure = true;
  String? _passError;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.store.userName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _oldPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  void _saveName() {
    final err = widget.store.updateProfileName(_nameCtrl.text);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: Colors.redAccent),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Display name updated!'),
        backgroundColor: PnColors.deliveredText,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _savePassword() {
    if (_newPassCtrl.text != _confirmPassCtrl.text) {
      setState(() => _passError = 'New password and confirm password do not match.');
      return;
    }
    final err = widget.store.changePassword(
      oldPassword: _oldPassCtrl.text,
      newPassword: _newPassCtrl.text,
    );
    if (err != null) {
      setState(() => _passError = err);
      return;
    }
    setState(() => _passError = null);
    _oldPassCtrl.clear();
    _newPassCtrl.clear();
    _confirmPassCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password changed successfully!'),
        backgroundColor: PnColors.deliveredText,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store;
    return _pnSubPage(
      context: context,
      title: 'Edit Profile & Password',
      maxWidth: 520,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card 1: Change Name
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person_rounded, color: PnColors.pinkVibrant, size: 22),
                      const SizedBox(width: 8),
                      const Text(
                        'Account Name',
                        style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: PnColors.dark),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: s.isAdmin ? PnColors.pinkVibrant : PnColors.pinkSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          s.isAdmin ? 'ADMIN' : 'USER',
                          style: TextStyle(
                            color: s.isAdmin ? Colors.white : PnColors.pinkVibrant,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Email: ${s.userEmail}',
                    style: const TextStyle(fontSize: 12.5, color: PnColors.muted),
                  ),
                  const SizedBox(height: 14),
                  _authInput(
                    controller: _nameCtrl,
                    hint: 'Full name',
                    icon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _saveName,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PnColors.pinkVibrant,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Save Name', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Card 2: Change Password (Requires Current Password or Forgot via Email)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.lock_rounded, color: PnColors.pinkVibrant, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Change Password',
                        style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: PnColors.dark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Verify your current password to set a new one.',
                    style: TextStyle(fontSize: 12.5, color: PnColors.muted),
                  ),
                  if (_passError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _passError!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  const Text('Current (Old) Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  _authInput(
                    controller: _oldPassCtrl,
                    hint: 'Enter current password',
                    icon: Icons.key_outlined,
                    obscure: _obscure,
                    trailing: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: PnColors.muted,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('New Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  _authInput(
                    controller: _newPassCtrl,
                    hint: 'Minimum 6 characters',
                    icon: Icons.lock_outline_rounded,
                    obscure: _obscure,
                  ),
                  const SizedBox(height: 12),
                  const Text('Confirm New Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  _authInput(
                    controller: _confirmPassCtrl,
                    hint: 'Re-enter new password',
                    icon: Icons.lock_outline_rounded,
                    obscure: _obscure,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _savePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PnColors.dark,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Update Password', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ForgotPasswordScreen(
                              store: s,
                              prefillEmail: s.userEmail,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.mail_outline_rounded, size: 17, color: PnColors.pinkVibrant),
                      label: const Text(
                        'Forgot current password? Verify with Email',
                        style: TextStyle(
                          color: PnColors.pinkVibrant,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Screen 17 (`223610.png`): Reset Password / Check your inbox Screen
class ResetPasswordInboxScreen extends StatelessWidget {
  const ResetPasswordInboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _pnSubPage(
      context: context,
      title: 'Reset Password',
      maxWidth: 480,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: PnColors.pinkSoft,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.mail_outline_rounded, size: 34, color: PnColors.pinkVibrant),
            ),
            const SizedBox(height: 22),
            const Text(
              'Check your inbox',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: PnColors.dark),
            ),
            const SizedBox(height: 10),
            const Text(
              'If an account exists for that email address, you’ll receive a link to reset your password.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: PnColors.muted, height: 1.45),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: PnColors.borderGray),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Can’t find the email?',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: PnColors.dark),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Check your spam folder or try entering your email address again.',
                    style: TextStyle(fontSize: 13.5, color: PnColors.muted, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: PnColors.pinkVibrant,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Back to Sign In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                );
              },
              child: const Text(
                'Try another email',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: PnColors.dark,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _authInput({
  required TextEditingController controller,
  required String hint,
  required IconData icon,
  bool obscure = false,
  Widget? trailing,
}) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: PnColors.borderGray),
    ),
    child: TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: PnColors.muted, fontSize: 14),
        prefixIcon: Icon(icon, color: PnColors.muted, size: 20),
        suffixIcon: trailing,
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
      ),
    ),
  );
}
