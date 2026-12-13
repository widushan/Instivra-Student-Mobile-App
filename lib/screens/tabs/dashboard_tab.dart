import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/student_user.dart';
import '../../services/api_client.dart';
import '../../services/student_api_service.dart';
import '../../widgets/student_ui_components.dart';

class DashboardTab extends StatefulWidget {
  final StudentApiService studentApi;
  final StudentUser user;
  final VoidCallback onOpenClassesTab;
  final VoidCallback onOpenPaymentsTab;
  final VoidCallback onOpenIdCardTab;
  final VoidCallback onUnauthorized;

  const DashboardTab({
    super.key,
    required this.studentApi,
    required this.user,
    required this.onOpenClassesTab,
    required this.onOpenPaymentsTab,
    required this.onOpenIdCardTab,
    required this.onUnauthorized,
  });

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  String _billingMonth = Formatters.currentBillingMonth();
  Map<String, dynamic>? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.studentApi.getDashboard(
        billingMonth: _billingMonth,
      );
      if (!mounted) return;
      setState(() {
        _data = result;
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
        _error = 'Failed to load student dashboard.';
        _loading = false;
      });
    }
  }

  void _shiftMonth(int delta) {
    setState(() {
      _billingMonth = Formatters.shiftMonth(_billingMonth, delta);
    });
    _loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final student = (_data?['student'] as Map<String, dynamic>?) ?? {};
    final institute = (student['institute'] as Map<String, dynamic>?) ?? {};
    final stats = (_data?['stats'] as Map<String, dynamic>?) ?? {};
    final enrolledClasses = (_data?['enrolled_classes'] as List?) ?? const [];
    final recentPayments = (_data?['recent_payments'] as List?) ?? const [];

    final studentName = (student['full_name'] ?? widget.user.name).toString();
    final studentCode = student['student_code']?.toString();
    final avatarUrl = student['avatar_url']?.toString();
    final instituteName =
        (institute['name'] ?? widget.user.institute?.name ?? 'Instivra')
            .toString();
    final instituteLogo =
        institute['logo_url']?.toString() ?? widget.user.institute?.logoUrl;

    final enrolledCount = Formatters.toInt(stats['enrolled_classes_count']);
    final paidCount = Formatters.toInt(stats['paid_this_month']);
    final unpaidCount = Formatters.toInt(stats['unpaid_this_month']);
    final pendingAmount = stats['pending_this_month'];
    final totalPaidAllTime = stats['total_paid_all_time'];
    final totalReceiptsCount = Formatters.toInt(stats['total_payments_count']);
    final currency = (stats['currency'] ?? 'LKR').toString();

    final paidPct = enrolledCount > 0
        ? ((paidCount / enrolledCount) * 100).round()
        : 0;

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadDashboard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
        children: [
          // ── TOP INSTITUTE HEADER + MONTH SWITCHER ──
          Row(
            children: [
              InstituteLogoBadge(logoUrl: instituteLogo, size: 42),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            instituteName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkForest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceAmber,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.amberBorder,
                            ),
                          ),
                          child: const Text(
                            'Student',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.amberText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 1),
                    Text(
                      widget.user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.darkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Month Switcher Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Student Overview',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkMuted,
                ),
              ),
              MonthSwitcherPill(
                billingMonth: _billingMonth,
                onPrevious: () => _shiftMonth(-1),
                onNext: () => _shiftMonth(1),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (_loading && _data == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brand500),
              ),
            )
          else if (_error != null && _data == null)
            ErrorRetryCard(message: _error!, onRetry: _loadDashboard)
          else ...[
            // ── HERO WELCOME + ID CARD CTA CARD ──
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.darkForest,
                    Color(0xFF123B31),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.darkForest.withValues(alpha: 0.22),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      StudentAvatar(
                        avatarUrl: avatarUrl,
                        fullName: studentName,
                        size: 56,
                        borderColor: AppColors.brand400.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back,',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.brand200.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              studentName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.serifHeading(
                                fontSize: 21,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                            if (studentCode != null &&
                                studentCode.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.brand400
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  studentCode,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.brand200,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      FeeProgressRing(
                        percentage: paidPct,
                        size: 64,
                        strokeWidth: 6.5,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$paidCount of $enrolledCount classes paid for $_billingMonth',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: widget.onOpenIdCardTab,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brand500,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.badge_rounded, size: 16),
                        label: const Text(
                          'My ID Card',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── 4 KPI STAT CARDS (2x2 GRID MATCHING WEB DASHBOARD) ──
            Row(
              children: [
                Expanded(
                  child: _KpiTile(
                    label: 'ENROLLED CLASSES',
                    value: enrolledCount.toString(),
                    subtext: 'Active enrollments',
                    icon: Icons.school_rounded,
                    iconBg: AppColors.darkForest,
                    iconColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiTile(
                    label: 'PAID ($_billingMonth)',
                    value: paidCount.toString(),
                    subtext: 'of $enrolledCount classes',
                    icon: Icons.check_circle_outline_rounded,
                    iconBg: AppColors.brand50,
                    iconColor: AppColors.brand600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _KpiTile(
                    label: 'UNPAID ($_billingMonth)',
                    value: unpaidCount.toString(),
                    subtext:
                        'Pending: ${Formatters.formatWholeMoney(pendingAmount, currency: currency)}',
                    icon: Icons.schedule_rounded,
                    iconBg: AppColors.surfaceAmber,
                    iconColor: AppColors.amberText,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _KpiTile(
                    label: 'TOTAL FEES PAID',
                    value: Formatters.formatWholeMoney(
                      totalPaidAllTime,
                      currency: currency,
                    ),
                    subtext: '$totalReceiptsCount receipts recorded',
                    icon: Icons.account_balance_wallet_outlined,
                    iconBg: AppColors.surfaceBlue,
                    iconColor: const Color(0xFF1D4ED8),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // ── MY ENROLLED CLASSES & FEE STATUS ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'My Enrolled Classes ($_billingMonth)',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkForest,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: widget.onOpenClassesTab,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.brand600,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View all',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(Icons.arrow_forward_rounded, size: 15),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (enrolledClasses.isEmpty)
              const EmptyStateCard(
                icon: Icons.school_outlined,
                title: 'No Enrolled Classes Yet',
                subtitle:
                    'Once your institute enrolls you into classes, they will appear here with your fee status.',
              )
            else
              ...enrolledClasses.map((raw) {
                final item = raw as Map<String, dynamic>;
                final cls =
                    (item['school_class'] as Map<String, dynamic>?) ?? {};
                final grade = (cls['grade'] as Map<String, dynamic>?) ?? {};
                final subject =
                    (cls['subject'] as Map<String, dynamic>?) ?? {};
                final teacher =
                    (cls['teacher'] as Map<String, dynamic>?) ?? {};
                final payment =
                    item['month_payment'] as Map<String, dynamic>?;

                final className = (cls['name'] ?? 'Class').toString();
                final gradeName = grade['name']?.toString() ?? '';
                final subjectName = subject['name']?.toString() ?? '';
                final teacherName = teacher['full_name'] != null
                    ? '${teacher['title'] ?? ''}. ${teacher['full_name']}'
                        .trim()
                    : '—';
                final cardType = item['payment_type']?.toString();
                final monthlyFee = item['monthly_fee'];
                final clsCurrency = (item['currency'] ?? currency).toString();
                final isPaid = item['is_paid_for_month'] == true;
                final receiptNo = payment?['receipt_no']?.toString();

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.inputBorder.withValues(alpha: 0.75),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkForest.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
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
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkForest,
                                  ),
                                ),
                                if (gradeName.isNotEmpty ||
                                    subjectName.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    [gradeName, subjectName]
                                        .where((s) => s.isNotEmpty)
                                        .join(' · '),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.darkMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          PaymentStatusBadge(isPaid: isPaid),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 15,
                            color: AppColors.brand600,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              teacherName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkForest,
                              ),
                            ),
                          ),
                          CardTypeBadge(paymentType: cardType),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      const SizedBox(height: 9),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            Formatters.formatMoney(
                              monthlyFee,
                              currency: clsCurrency,
                            ),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkForest,
                            ),
                          ),
                          if (receiptNo != null && receiptNo.isNotEmpty)
                            Text(
                              receiptNo,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkMuted,
                              ),
                            )
                          else
                            Text(
                              isPaid ? 'Fee recorded' : 'Monthly fee pending',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.darkMuted,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 16),

            // ── RECENT FEE PAYMENT RECEIPTS ──
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Fee Payment Receipts',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkForest,
                  ),
                ),
                TextButton(
                  onPressed: widget.onOpenPaymentsTab,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.brand600,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Full History',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 3),
                      Icon(Icons.arrow_forward_rounded, size: 15),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (recentPayments.isEmpty)
              const EmptyStateCard(
                icon: Icons.receipt_long_outlined,
                title: 'No Payment Receipts Yet',
                subtitle:
                    'Your recorded monthly fee receipts will appear here as soon as your institute marks a payment.',
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.inputBorder.withValues(alpha: 0.75),
                  ),
                ),
                child: Column(
                  children: List.generate(recentPayments.length, (i) {
                    final p = recentPayments[i] as Map<String, dynamic>;
                    final cls =
                        (p['school_class'] as Map<String, dynamic>?) ?? {};
                    final className = (cls['name'] ?? 'Class Fee').toString();
                    final billingMonth = (p['billing_month'] ?? '').toString();
                    final receiptNo = (p['receipt_no'] ?? '—').toString();
                    final paidAt = p['paid_at']?.toString();
                    final amount = p['amount'];
                    final pCurrency = (p['currency'] ?? currency).toString();

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.brand50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.receipt_rounded,
                                  size: 19,
                                  color: AppColors.brand600,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      className,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.darkForest,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$billingMonth · $receiptNo · ${Formatters.formatShortDate(paidAt)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.darkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4.5,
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
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brand700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < recentPayments.length - 1)
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      ],
                    );
                  }),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final String subtext;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.subtext,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.inputBorder.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkForest.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: AppColors.darkMuted,
                  ),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.darkForest,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtext,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.darkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
