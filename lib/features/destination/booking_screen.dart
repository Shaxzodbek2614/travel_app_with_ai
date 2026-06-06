import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';

import 'package:loyiha/core/utils.dart';
import 'package:loyiha/providers/booking_provider.dart';
import 'package:loyiha/providers/destination_provider.dart';
import 'package:loyiha/widgets/loading_widget.dart';
import 'package:loyiha/widgets/error_widget.dart';

/// Available booking packages
enum _BookingPackage {
  basic(
    title: 'Basic',
    price: 299,
    description: 'Flight + Hotel',
    icon: Icons.flight_takeoff_rounded,
  ),
  premium(
    title: 'Premium',
    price: 499,
    description: 'Flight + Hotel + Tours',
    icon: Icons.star_rounded,
  ),
  luxury(
    title: 'Luxury',
    price: 799,
    description: 'All inclusive',
    icon: Icons.diamond_rounded,
  );

  final String title;
  final int price;
  final String description;
  final IconData icon;

  const _BookingPackage({
    required this.title,
    required this.price,
    required this.description,
    required this.icon,
  });
}

class BookingScreen extends ConsumerStatefulWidget {
  final String destinationId;

  const BookingScreen({
    super.key,
    required this.destinationId,
  });

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  DateTime? _checkInDate;
  DateTime? _checkOutDate;
  int _travelers = 1;
  _BookingPackage _selectedPackage = _BookingPackage.basic;

  final _dateFormat = DateFormat('MMM dd, yyyy');

  Future<void> _selectCheckIn() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _checkInDate = picked;
        // Ensure check-out is after check-in
        if (_checkOutDate != null && _checkOutDate!.isBefore(picked)) {
          _checkOutDate = picked.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _selectCheckOut() async {
    final now = DateTime.now();
    final earliest =
        _checkInDate?.add(const Duration(days: 1)) ??
        now.add(const Duration(days: 2));
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkOutDate ?? earliest,
      firstDate: earliest,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _checkOutDate = picked);
    }
  }

  void _incrementTravelers() {
    if (_travelers < 10) setState(() => _travelers++);
  }

  void _decrementTravelers() {
    if (_travelers > 1) setState(() => _travelers--);
  }

  double get _subtotal => _selectedPackage.price * _travelers.toDouble();
  double get _tax => _subtotal * 0.10;
  double get _grandTotal => _subtotal + _tax;

  Future<void> _confirmBooking() async {
    if (_checkInDate == null || _checkOutDate == null) {
      showAppSnackBar(
        context,
        'Please select check-in and check-out dates.',
        isError: true,
      );
      return;
    }

    try {
      await ref.read(bookingNotifierProvider.notifier).createBooking(
            destinationId: widget.destinationId,
            checkInDate: _checkInDate!,
            checkOutDate: _checkOutDate!,
            travelers: _travelers,
            packageType: _selectedPackage.title.toLowerCase(),
            totalPrice: _grandTotal,
          );
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, e.toString(), isError: true);
      return;
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: Colors.green,
                size: 64,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Booking Confirmed!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your trip has been booked successfully. We\'ll send you a confirmation email shortly.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Great!'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(destinationDetailProvider(widget.destinationId));
    final bookingState = ref.watch(bookingNotifierProvider);
    final isBooking = bookingState is AsyncLoading;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Book Trip',
          style: theme.textTheme.titleLarge?.copyWith(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: detailAsync.when(
        loading: () => const Center(child: LoadingWidget()),
        error: (error, _) => Center(
          child: AppErrorWidget(
            message: error.toString(),
            onRetry: () => ref.invalidate(
                destinationDetailProvider(widget.destinationId)),
          ),
        ),
        data: (destination) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Destination Mini Card ──
              _DestinationMiniCard(destination: destination)
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .slideY(begin: 0.05, end: 0, duration: 400.ms),

              const SizedBox(height: 24),

              // ── Date Selection ──
              Text(
                'Select Dates',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w700,
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 100.ms),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DatePickerCard(
                      label: 'Check-in',
                      date: _checkInDate,
                      dateFormat: _dateFormat,
                      icon: Icons.calendar_today_rounded,
                      onTap: _selectCheckIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DatePickerCard(
                      label: 'Check-out',
                      date: _checkOutDate,
                      dateFormat: _dateFormat,
                      icon: Icons.event_rounded,
                      onTap: _selectCheckOut,
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 150.ms)
                  .slideY(begin: 0.05, end: 0, duration: 400.ms, delay: 150.ms),

              const SizedBox(height: 24),

              // ── Travelers Count ──
              Text(
                'Travelers',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w700,
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 200.ms),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.people_rounded,
                              color: colorScheme.primary),
                          const SizedBox(width: 12),
                          Text(
                            'Number of travelers',
                            style: theme.textTheme.bodyLarge,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _CounterButton(
                            icon: Icons.remove_rounded,
                            onTap: _decrementTravelers,
                            enabled: _travelers > 1,
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              '$_travelers',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Outfit',
                              ),
                            ),
                          ),
                          _CounterButton(
                            icon: Icons.add_rounded,
                            onTap: _incrementTravelers,
                            enabled: _travelers < 10,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 250.ms)
                  .slideY(begin: 0.05, end: 0, duration: 400.ms, delay: 250.ms),

              const SizedBox(height: 24),

              // ── Package Selection ──
              Text(
                'Select Package',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w700,
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 300.ms),
              const SizedBox(height: 12),
              ...List.generate(_BookingPackage.values.length, (index) {
                final pkg = _BookingPackage.values[index];
                final isSelected = _selectedPackage == pkg;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PackageCard(
                    package: pkg,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedPackage = pkg),
                  ),
                )
                    .animate()
                    .fadeIn(
                      duration: 350.ms,
                      delay: (350 + index * 60).ms,
                    )
                    .slideX(
                      begin: 0.05,
                      end: 0,
                      duration: 350.ms,
                      delay: (350 + index * 60).ms,
                    );
              }),

              const SizedBox(height: 24),

              // ── Price Summary ──
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Price Summary',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _PriceRow(
                        label:
                            '${_selectedPackage.title} × $_travelers traveler${_travelers > 1 ? 's' : ''}',
                        amount: _subtotal,
                      ),
                      const SizedBox(height: 8),
                      _PriceRow(label: 'Tax (10%)', amount: _tax),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(),
                      ),
                      _PriceRow(
                        label: 'Grand Total',
                        amount: _grandTotal,
                        isBold: true,
                        isPrimary: true,
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 550.ms)
                  .slideY(begin: 0.05, end: 0, duration: 400.ms, delay: 550.ms),

              const SizedBox(height: 24),

              // ── Confirm Button ──
              FilledButton(
                onPressed: isBooking ? null : _confirmBooking,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                child: isBooking
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colorScheme.onPrimary,
                          ),
                        ),
                      )
                    : const Text('Confirm Booking'),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 650.ms)
                  .slideY(begin: 0.1, end: 0, duration: 400.ms, delay: 650.ms),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

/// Mini destination card shown at the top of the booking screen
class _DestinationMiniCard extends StatelessWidget {
  final dynamic destination;

  const _DestinationMiniCard({required this.destination});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: destination.imageUrl,
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 70,
                  height: 70,
                  color: colorScheme.surfaceContainerHighest,
                ),
                errorWidget: (context, url, error) => Container(
                  width: 70,
                  height: 70,
                  color: colorScheme.surfaceContainerHighest,
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 14, color: colorScheme.onSurfaceVariant),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          '${destination.city}, ${destination.country}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        destination.rating.toStringAsFixed(1),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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

/// Date picker card with label and formatted date
class _DatePickerCard extends StatelessWidget {
  final String label;
  final DateTime? date;
  final DateFormat dateFormat;
  final IconData icon;
  final VoidCallback onTap;

  const _DatePickerCard({
    required this.label,
    required this.date,
    required this.dateFormat,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                date != null ? dateFormat.format(date!) : 'Select date',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: date != null ? FontWeight.w600 : FontWeight.w400,
                  color: date != null
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small circular increment/decrement button
class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const _CounterButton({
    required this.icon,
    required this.onTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled
              ? colorScheme.onPrimaryContainer
              : colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

/// Package selection card with radio-style selection
class _PackageCard extends StatelessWidget {
  final _BookingPackage package;
  final bool isSelected;
  final VoidCallback onTap;

  const _PackageCard({
    required this.package,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isSelected
              ? colorScheme.primaryContainer.withValues(alpha: 0.4)
              : colorScheme.surfaceContainerLow,
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outlineVariant.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary.withValues(alpha: 0.15)
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                package.icon,
                color:
                    isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    package.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Outfit',
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    package.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '\$${package.price}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFamily: 'Outfit',
                color: isSelected ? colorScheme.primary : colorScheme.onSurface,
              ),
            ),
            Text(
              '/person',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Price summary row
class _PriceRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isBold;
  final bool isPrimary;

  const _PriceRow({
    required this.label,
    required this.amount,
    this.isBold = false,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: (isBold ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium)
              ?.copyWith(
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
            color: isBold ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: (isBold ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium)
              ?.copyWith(
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            fontFamily: 'Outfit',
            color: isPrimary ? colorScheme.primary : colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
