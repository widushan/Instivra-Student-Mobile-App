import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../services/api_client.dart';
import '../../services/student_api_service.dart';
import '../../widgets/student_ui_components.dart';

class PaymentsTab extends StatefulWidget {
  final StudentApiService studentApi;
  final VoidCallback onUnauthorized;

  const PaymentsTab({
    super.key,
    required this.studentApi,
    required this.onUnauthorized,
  });

  @override
  State<PaymentsTab> createState() => _PaymentsTabState();
}

class _PaymentsTabState extends State<PaymentsTab> {
  int _year = DateTime.now().year;
  int _segment = 0; // 0 = 12-Month Tracker, 1 = Receipts History

  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await widget.studentApi.getPayments(year: _year);
      if (!mounted) return;
      setState(() {
        _data = res;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        widget.onUnauthorized();
        return;
      }
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load fee payment records.';
        _loading = false;
      });
    }
  }

  void _shiftYear(int delta) {
    setState(() => _year += delta);
    _loadPayments();
  }

  void _showReceiptBottomSheet(
    String className,
    Map<String, dynamic> payment,
  ) {
    final currency = (payment['currency'] ?? 'LKR').toString();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.inputBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.brand50,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.verified_rounded,
                        color: AppColors.brand600,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Payment Receipt Verified',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkForest,
                            ),
                          ),
                          Text(
                            className,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.darkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 12),
                _ReceiptRow(
                  label: 'Receipt No',
                  value: (payment['receipt_no'] ?? '—').toString(),
                  mono: true,
                ),
                _ReceiptRow(
                  label: 'Billing Month',
                  value: Formatters.formatBillingMonthLabel(
                    (payment['billing_month'] ?? '').toString(),
                  ),
                ),
                _ReceiptRow(
                  label: 'Card Type',
                  value: Formatters.formatPaymentType(
                    payment['payment_type']?.toString(),
                  ),
                ),
                _ReceiptRow(
                  label: 'Payment Method',
                  value: Formatters.formatPaymentMethod(
                    payment['payment_method']?.toString(),
                  ),
                ),
                _ReceiptRow(
                  label: 'Paid On',
                  value: Formatters.formatDateTime(
                    payment['paid_at']?.toString(),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.brand50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.brand200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Amount Paid',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brand800,
                        ),
                      ),
                      Text(
                        Formatters.formatMoney(
                          payment['amount'],
                          currency: currency,
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brand700,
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

  @override
  Widget build(BuildContext context) {
    final summary = (_data?['summary'] as Map<String, dynamic>?) ?? {};
    final classSchedules = (_data?['class_schedules'] as List?) ?? const [];
    final payments = (_data?['payments'] as List?) ?? const [];
    final currency = (summary['currency'] ?? 'LKR').toString();
    final totalPaid = summary['total_amount_paid'];
    final totalReceipts = Formatters.toInt(summary['total_payments_count']);
    final enrolledClassesCount =
        Formatters.toInt(summary['enrolled_classes_count']);

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadPayments,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
        children: [
          // Title & Year Switcher
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fee Payments',
                      style: AppTheme.serifHeading(fontSize: 24),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Track 12-month class fees and view official payment receipts.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.darkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              YearSwitcherPill(
                year: _year,
                onPrevious: () => _shiftYear(-1),
                onNext: () => _shiftYear(1),
              ),
            ],
          ),

          const SizedBox(height: 16),

          if (_loading && _data == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brand500),
              ),
            )
          else if (_error != null && _data == null)
            ErrorRetryCard(message: _error!, onRetry: _loadPayments)
          else ...[
            // Dark Forest Summary Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.darkForest, Color(0xFF123C32)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkForest.withValues(alpha: 0.18),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL FEES PAID (ALL TIME)',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: AppColors.brand200.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            Formatters.formatMoney(
                              totalPaid,
                              currency: currency,
                            ),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$totalReceipts receipts across $enrolledClassesCount classes',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.brand500.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: AppColors.brand400.withValues(alpha: 0.4),
                      ),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: AppColors.brand400,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Segmented Switcher (12-Month Tracker vs Receipts History)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentButton(
                      label: '$_year Tracker',
                      icon: Icons.calendar_month_rounded,
                      selected: _segment == 0,
                      onTap: () => setState(() => _segment = 0),
                    ),
                  ),
                  Expanded(
                    child: _SegmentButton(
                      label: 'Receipts (${payments.length})',
                      icon: Icons.receipt_long_rounded,
                      selected: _segment == 1,
                      onTap: () => setState(() => _segment = 1),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            if (_segment == 0) ...[
              // ── 12-MONTH PAYMENT STATUS GRID PER CLASS ──
              if (classSchedules.isEmpty)
                const EmptyStateCard(
                  icon: Icons.calendar_today_outlined,
                  title: 'No Enrolled Classes Found',
                  subtitle:
                      'Your 12-month fee tracker will appear here once you are enrolled in a class.',
                )
              else
                ...classSchedules.map((raw) {
                  final sched = raw as Map<String, dynamic>;
                  final cls =
                      (sched['school_class'] as Map<String, dynamic>?) ?? {};
                  final className = (cls['name'] ?? 'Class').toString();
                  final cardType = sched['payment_type']?.toString();
                  final monthlyFee = sched['monthly_fee'];
                  final clsCurrency =
                      (sched['currency'] ?? currency).toString();
                  final paidMonthsInYear =
                      Formatters.toInt(sched['paid_months_in_year']);
                  final months = (sched['months'] as List?) ?? const [];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.inputBorder.withValues(alpha: 0.8),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    className,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.darkForest,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      CardTypeBadge(paymentType: cardType),
                                      Text(
                                        '${Formatters.formatMoney(monthlyFee, currency: clsCurrency)} / mo',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.darkMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brand50,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.brand200),
                              ),
                              child: Text(
                                '$paidMonthsInYear / 12 Paid',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brand700,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // 4x3 Grid for Jan - Dec
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: months.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                            childAspectRatio: 1.05,
                          ),
                          itemBuilder: (_, idx) {
                            final cell = months[idx] as Map<String, dynamic>;
                            final mNum = Formatters.toInt(cell['month']);
                            final isPaid = cell['is_paid'] == true;
                            final payment =
                                cell['payment'] as Map<String, dynamic>?;

                            return InkWell(
                              onTap: isPaid && payment != null
                                  ? () => _showReceiptBottomSheet(
                                        className,
                                        payment,
                                      )
                                  : null,
                              borderRadius: BorderRadius.circular(13),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isPaid
                                      ? AppColors.brand50
                                      : AppColors.inputFill,
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: isPaid
                                        ? AppColors.brand300
                                        : AppColors.inputBorder,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      Formatters.shortMonthName(mNum),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: isPaid
                                            ? AppColors.brand800
                                            : AppColors.darkMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Icon(
                                      isPaid
                                          ? Icons.check_circle_rounded
                                          : Icons.schedule_rounded,
                                      size: 16,
                                      color: isPaid
                                          ? AppColors.brand600
                                          : AppColors.inputIcon,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isPaid ? 'Paid' : 'Unpaid',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: isPaid
                                            ? AppColors.brand700
                                            : AppColors.inputIcon,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        if (paidMonthsInYear > 0) ...[
                          const SizedBox(height: 10),
                          const Row(
                            children: [
                              Icon(
                                Icons.touch_app_outlined,
                                size: 13,
                                color: AppColors.darkMuted,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Tap any paid month to view full receipt details.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.darkMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                }),
            ] else ...[
              // ── FULL RECEIPTS HISTORY ──
              if (payments.isEmpty)
                const EmptyStateCard(
                  icon: Icons.receipt_long_outlined,
                  title: 'No Receipts Recorded Yet',
                  subtitle:
                      'Once your monthly class fees are recorded by the institute, every receipt will appear here.',
                )
              else
                ...payments.map((raw) {
                  final p = raw as Map<String, dynamic>;
                  final cls =
                      (p['school_class'] as Map<String, dynamic>?) ?? {};
                  final className = (cls['name'] ?? 'Class Fee').toString();
                  final receiptNo = (p['receipt_no'] ?? '—').toString();
                  final billingMonth = (p['billing_month'] ?? '').toString();
                  final cardType = p['payment_type']?.toString();
                  final method = p['payment_method']?.toString();
                  final pCurrency = (p['currency'] ?? currency).toString();
                  final amount = p['amount'];
                  final paidAt = p['paid_at']?.toString();

                  return InkWell(
                    onTap: () => _showReceiptBottomSheet(className, p),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppColors.inputBorder.withValues(alpha: 0.8),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  receiptNo,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkForest,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brand50,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  Formatters.formatMoney(
                                    amount,
                                    currency: pCurrency,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brand700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            className,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkForest,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              CardTypeBadge(paymentType: cardType),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.inputFill,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.inputBorder,
                                  ),
                                ),
                                child: Text(
                                  Formatters.formatBillingMonthLabel(
                                    billingMonth,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkMuted,
                                  ),
                                ),
                              ),
                              Text(
                                '${Formatters.formatPaymentMethod(method)} · ${Formatters.formatShortDate(paidAt)}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.darkMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ],
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.darkForest : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? AppColors.brand400 : AppColors.darkMuted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.darkMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.darkMuted,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: mono ? 'monospace' : null,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.darkForest,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
