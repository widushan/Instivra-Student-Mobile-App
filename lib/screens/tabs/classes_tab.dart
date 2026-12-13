import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../services/api_client.dart';
import '../../services/student_api_service.dart';
import '../../widgets/student_ui_components.dart';

class ClassesTab extends StatefulWidget {
  final StudentApiService studentApi;
  final VoidCallback onUnauthorized;

  const ClassesTab({
    super.key,
    required this.studentApi,
    required this.onUnauthorized,
  });

  @override
  State<ClassesTab> createState() => _ClassesTabState();
}

class _ClassesTabState extends State<ClassesTab> {
  String _billingMonth = Formatters.currentBillingMonth();
  String _statusFilter = 'all'; // 'all' | 'paid' | 'unpaid'
  String _searchQuery = '';
  final _searchController = TextEditingController();

  List<dynamic> _classes = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClasses() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.studentApi.getClasses(
        billingMonth: _billingMonth,
      );
      if (!mounted) return;
      setState(() {
        _classes = (result['classes'] as List?) ?? const [];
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
        _error = 'Failed to load enrolled classes.';
        _loading = false;
      });
    }
  }

  void _shiftMonth(int delta) {
    setState(() {
      _billingMonth = Formatters.shiftMonth(_billingMonth, delta);
    });
    _loadClasses();
  }

  Future<void> _callTeacher(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleaned.isEmpty) return;
    await launchUrl(Uri(scheme: 'tel', path: cleaned));
  }

  List<Map<String, dynamic>> get _filteredClasses {
    final q = _searchQuery.trim().toLowerCase();
    return _classes.whereType<Map<String, dynamic>>().where((item) {
      final isPaid = item['is_paid_for_month'] == true;
      if (_statusFilter == 'paid' && !isPaid) return false;
      if (_statusFilter == 'unpaid' && isPaid) return false;

      if (q.isNotEmpty) {
        final cls = (item['school_class'] as Map<String, dynamic>?) ?? {};
        final teacher = (cls['teacher'] as Map<String, dynamic>?) ?? {};
        final grade = (cls['grade'] as Map<String, dynamic>?) ?? {};
        final subject = (cls['subject'] as Map<String, dynamic>?) ?? {};
        final haystack = [
          cls['name'],
          teacher['full_name'],
          grade['name'],
          subject['name'],
        ].whereType<Object>().join(' ').toLowerCase();
        return haystack.contains(q);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredClasses;
    final paidCount = _classes
        .whereType<Map<String, dynamic>>()
        .where((c) => c['is_paid_for_month'] == true)
        .length;
    final unpaidCount = _classes.length - paidCount;

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadClasses,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
        children: [
          // Header
          Text(
            'My Classes',
            style: AppTheme.serifHeading(fontSize: 24),
          ),
          const SizedBox(height: 4),
          const Text(
            'Your enrolled classes, delivering teachers, and monthly fee status.',
            style: TextStyle(fontSize: 12.5, color: AppColors.darkMuted),
          ),
          const SizedBox(height: 14),

          // Month Switcher Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_classes.length} Enrolled ${_classes.length == 1 ? 'Class' : 'Classes'}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkForest,
                ),
              ),
              MonthSwitcherPill(
                billingMonth: _billingMonth,
                onPrevious: () => _shiftMonth(-1),
                onNext: () => _shiftMonth(1),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Search Box
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            style: const TextStyle(fontSize: 13.5, color: AppColors.darkForest),
            decoration: InputDecoration(
              hintText: 'Search by class, subject, grade or teacher...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.inputIcon,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.inputIcon,
                      ),
                    )
                  : null,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Status Filter Chips
          Row(
            children: [
              _FilterChip(
                label: 'All (${_classes.length})',
                selected: _statusFilter == 'all',
                onTap: () => setState(() => _statusFilter = 'all'),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Paid ($paidCount)',
                selected: _statusFilter == 'paid',
                onTap: () => setState(() => _statusFilter = 'paid'),
              ),
              const SizedBox(width: 8),
              _FilterChip(
                label: 'Unpaid ($unpaidCount)',
                selected: _statusFilter == 'unpaid',
                onTap: () => setState(() => _statusFilter = 'unpaid'),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (_loading && _classes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 56),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brand500),
              ),
            )
          else if (_error != null && _classes.isEmpty)
            ErrorRetryCard(message: _error!, onRetry: _loadClasses)
          else if (filtered.isEmpty)
            EmptyStateCard(
              icon: Icons.school_outlined,
              title: _classes.isEmpty
                  ? 'No Enrolled Classes'
                  : 'No Matching Classes',
              subtitle: _classes.isEmpty
                  ? 'You are not enrolled in any classes yet.'
                  : 'Try adjusting your search or filter selection.',
            )
          else
            ...filtered.map((item) {
              final cls = (item['school_class'] as Map<String, dynamic>?) ?? {};
              final grade = (cls['grade'] as Map<String, dynamic>?) ?? {};
              final subject = (cls['subject'] as Map<String, dynamic>?) ?? {};
              final teacher = (cls['teacher'] as Map<String, dynamic>?) ?? {};
              final payment = item['month_payment'] as Map<String, dynamic>?;

              final className = (cls['name'] ?? 'Class').toString();
              final gradeName = grade['name']?.toString();
              final subjectName = subject['name']?.toString();
              final teacherFullName = teacher['full_name'] != null
                  ? '${teacher['title'] ?? ''}. ${teacher['full_name']}'.trim()
                  : 'Not Assigned';
              final teacherContact = teacher['contact_no']?.toString();
              final cardType = item['payment_type']?.toString();
              final monthlyFee = item['monthly_fee'];
              final currency = (item['currency'] ?? 'LKR').toString();
              final isPaid = item['is_paid_for_month'] == true;
              final receiptNo = payment?['receipt_no']?.toString();
              final enrolledAt = item['enrolled_at']?.toString();

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.inputBorder.withValues(alpha: 0.8),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkForest.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title & Paid/Unpaid Badge
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            className,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkForest,
                              height: 1.25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        PaymentStatusBadge(isPaid: isPaid),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Grade & Subject Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (gradeName != null && gradeName.isNotEmpty)
                          _MetaTag(
                            icon: Icons.layers_outlined,
                            text: gradeName,
                          ),
                        if (subjectName != null && subjectName.isNotEmpty)
                          _MetaTag(
                            icon: Icons.menu_book_outlined,
                            text: subjectName,
                          ),
                        if (enrolledAt != null && enrolledAt.isNotEmpty)
                          _MetaTag(
                            icon: Icons.event_available_outlined,
                            text: 'Joined ${Formatters.formatShortDate(enrolledAt)}',
                          ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Highlighted Delivering Teacher Sub-Card (matching Web StudentClassesPage)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMint.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.brand100),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: AppColors.brand200),
                            ),
                            child: const Icon(
                              Icons.person_outline_rounded,
                              size: 19,
                              color: AppColors.brand600,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'DELIVERING TEACHER',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                    color: AppColors.brand800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  teacherFullName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.darkForest,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (teacherContact != null &&
                              teacherContact.isNotEmpty)
                            InkWell(
                              onTap: () => _callTeacher(teacherContact),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.brand200),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.phone_outlined,
                                      size: 14,
                                      color: AppColors.brand600,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      teacherContact,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.darkForest,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 11),

                    // Fee & Receipt Footer
                    Row(
                      children: [
                        CardTypeBadge(paymentType: cardType),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${Formatters.formatMoney(monthlyFee, currency: currency)} / mo',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkForest,
                            ),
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
                          ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.darkForest : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.darkForest
                : AppColors.inputBorder.withValues(alpha: 0.9),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.darkMuted,
          ),
        ),
      ),
    );
  }
}

class _MetaTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.brand600),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.darkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
