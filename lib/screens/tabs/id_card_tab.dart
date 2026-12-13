import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/student_user.dart';
import '../../services/api_client.dart';
import '../../services/student_api_service.dart';
import '../../widgets/student_id_card_widget.dart';
import '../../widgets/student_ui_components.dart';

class IdCardTab extends StatefulWidget {
  final StudentApiService studentApi;
  final StudentUser user;
  final VoidCallback onUnauthorized;

  const IdCardTab({
    super.key,
    required this.studentApi,
    required this.user,
    required this.onUnauthorized,
  });

  @override
  State<IdCardTab> createState() => _IdCardTabState();
}

class _IdCardTabState extends State<IdCardTab> {
  Map<String, dynamic>? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await widget.studentApi.getProfile();
      if (!mounted) return;
      setState(() {
        _profile = data;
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
        _error = 'Failed to load your Student ID Card.';
        _loading = false;
      });
    }
  }

  void _openFullscreenScanner({
    required String studentName,
    required String studentCode,
    required String? studentAvatarUrl,
    required String instituteName,
    required String? instituteLogoUrl,
    required String? createdAt,
  }) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.90),
      builder: (ctx) {
        return Dialog.fullscreen(
          backgroundColor: Colors.transparent,
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 56,
                    ),
                    child: RotatedBox(
                      quarterTurns: 1,
                      child: InteractiveViewer(
                        minScale: 0.9,
                        maxScale: 2.5,
                        child: StudentIdCardWidget(
                          studentName: studentName,
                          studentCode: studentCode,
                          studentAvatarUrl: studentAvatarUrl,
                          instituteName: instituteName,
                          instituteLogoUrl: instituteLogoUrl,
                          createdAtIso: createdAt,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 16,
                  child: IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.close_rounded, size: 22),
                  ),
                ),
                Positioned(
                  bottom: 16,
                  left: 24,
                  right: 24,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Landscape Scanner View · Pinch to Zoom',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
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

  @override
  Widget build(BuildContext context) {
    final p = _profile ?? {};
    final institute = (p['institute'] as Map<String, dynamic>?) ?? {};
    final enrollments = (p['enrollments'] as List?) ?? const [];

    final studentName = (p['full_name'] ?? widget.user.name).toString();
    final studentId = Formatters.toInt(p['id']);
    final studentCode = (p['student_code'] ??
            'STU-${studentId.toString().padLeft(4, '0')}')
        .toString();
    final studentAvatarUrl = p['avatar_url']?.toString();
    final instituteName =
        (institute['name'] ?? widget.user.institute?.name ?? 'Instivra Academy')
            .toString();
    final instituteLogoUrl =
        institute['logo_url']?.toString() ?? widget.user.institute?.logoUrl;
    final district =
        institute['district']?.toString() ?? widget.user.institute?.district;
    final createdAt = p['created_at']?.toString();
    final nicNo = p['nic_no']?.toString() ?? widget.user.nicNo;
    final contactNo = p['contact_no']?.toString() ?? widget.user.contactNo;
    final email = (p['email'] ?? widget.user.email).toString();

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadProfile,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
        children: [
          Text(
            'My Student ID Card',
            style: AppTheme.serifHeading(fontSize: 24),
          ),
          const SizedBox(height: 4),
          const Text(
            'Your official digital Student ID Card with scannable Code 39 barcode.',
            style: TextStyle(fontSize: 12.5, color: AppColors.darkMuted),
          ),
          const SizedBox(height: 18),

          if (_loading && _profile == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 64),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.brand500),
              ),
            )
          else if (_error != null && _profile == null)
            ErrorRetryCard(message: _error!, onRetry: _loadProfile)
          else ...[
            // Live Official Digital Student ID Card
            StudentIdCardWidget(
              studentName: studentName,
              studentCode: studentCode,
              studentAvatarUrl: studentAvatarUrl,
              instituteName: instituteName,
              instituteLogoUrl: instituteLogoUrl,
              createdAtIso: createdAt,
              onTap: () => _openFullscreenScanner(
                studentName: studentName,
                studentCode: studentCode,
                studentAvatarUrl: studentAvatarUrl,
                instituteName: instituteName,
                instituteLogoUrl: instituteLogoUrl,
                createdAt: createdAt,
              ),
            ),

            const SizedBox(height: 14),

            // Fullscreen Landscape Scanner Mode Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => _openFullscreenScanner(
                  studentName: studentName,
                  studentCode: studentCode,
                  studentAvatarUrl: studentAvatarUrl,
                  instituteName: instituteName,
                  instituteLogoUrl: instituteLogoUrl,
                  createdAt: createdAt,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkForest,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 19,
                  color: AppColors.brand400,
                ),
                label: const Text(
                  'Open Fullscreen Barcode Scanner View',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Verified Credentials Summary Card
            Container(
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
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.brand50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.verified_user_rounded,
                          size: 18,
                          color: AppColors.brand600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Verified Student Identity',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkForest,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _InfoRow(label: 'Student Code', value: studentCode, mono: true),
                  _InfoRow(label: 'Full Name', value: studentName),
                  _InfoRow(
                    label: 'Institute',
                    value: district != null && district.isNotEmpty
                        ? '$instituteName ($district)'
                        : instituteName,
                  ),
                  _InfoRow(label: 'Email', value: email),
                  if (contactNo != null && contactNo.isNotEmpty)
                    _InfoRow(label: 'Contact No', value: contactNo),
                  if (nicNo != null && nicNo.isNotEmpty)
                    _InfoRow(label: 'NIC No', value: nicNo),
                  _InfoRow(
                    label: 'Issue Date',
                    value: Formatters.formatShortDate(createdAt),
                  ),

                  if (enrollments.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 12),
                    const Text(
                      'ACTIVE ENROLLED CLASSES',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: AppColors.darkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: enrollments.map((raw) {
                        final en = raw as Map<String, dynamic>;
                        final cls =
                            (en['school_class'] as Map<String, dynamic>?) ?? {};
                        final name = (cls['name'] ?? 'Class').toString();
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMint,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.brand200),
                          ),
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkForest,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;

  const _InfoRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 108,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.darkMuted,
              ),
            ),
          ),
          Expanded(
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
