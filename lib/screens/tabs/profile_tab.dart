import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/student_user.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/student_api_service.dart';
import '../../widgets/student_ui_components.dart';

class ProfileTab extends StatefulWidget {
  final AuthService authService;
  final StudentApiService studentApi;
  final StudentUser user;
  final VoidCallback onOpenIdCardTab;
  final VoidCallback onLogout;

  const ProfileTab({
    super.key,
    required this.authService,
    required this.studentApi,
    required this.user,
    required this.onOpenIdCardTab,
    required this.onLogout,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  Map<String, dynamic>? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final data = await widget.studentApi.getProfile();
      if (!mounted) return;
      setState(() {
        _profile = data;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        widget.onLogout();
        return;
      }
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _openChangePasswordDialog() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool saving = false;
    String? errorMsg;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text(
                'Change Password',
                style: AppTheme.serifHeading(fontSize: 20),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (errorMsg != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.errorBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.errorBorder),
                          ),
                          child: Text(
                            errorMsg!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.errorText,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: currentCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Current Password',
                          prefixIcon: Icon(Icons.lock_outline_rounded, size: 18),
                        ),
                        validator: (v) => (v ?? '').isEmpty
                            ? 'Enter your current password.'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: newCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'New Password',
                          prefixIcon: Icon(Icons.key_outlined, size: 18),
                        ),
                        validator: (v) {
                          if ((v ?? '').length < 8) {
                            return 'Must be at least 8 characters.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: confirmCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm New Password',
                          prefixIcon: Icon(Icons.check_circle_outline, size: 18),
                        ),
                        validator: (v) => v != newCtrl.text
                            ? 'Passwords do not match.'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          setDialogState(() {
                            saving = true;
                            errorMsg = null;
                          });
                          try {
                            await widget.authService.changePassword(
                              currentPassword: currentCtrl.text,
                              newPassword: newCtrl.text,
                              confirmPassword: confirmCtrl.text,
                            );
                            if (!ctx.mounted) return;
                            Navigator.of(ctx).pop();
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Password updated successfully.'),
                                backgroundColor: AppColors.brand600,
                              ),
                            );
                          } on ApiException catch (e) {
                            setDialogState(() {
                              errorMsg = e.message;
                              saving = false;
                            });
                          } catch (_) {
                            setDialogState(() {
                              errorMsg = 'Failed to update password.';
                              saving = false;
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brand500,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(saving ? 'Saving...' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );

    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Sign Out',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.darkForest,
          ),
        ),
        content: const Text(
          'Are you sure you want to sign out of your Instivra student account?',
          style: TextStyle(fontSize: 13.5, color: AppColors.darkMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorText,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _profile ?? {};
    final institute = (p['institute'] as Map<String, dynamic>?) ?? {};
    final enrollments = (p['enrollments'] as List?) ?? const [];

    final fullName = (p['full_name'] ?? widget.user.name).toString();
    final studentCode = p['student_code']?.toString();
    final avatarUrl = p['avatar_url']?.toString();
    final email = (p['email'] ?? widget.user.email).toString();
    final nicNo = p['nic_no']?.toString() ?? widget.user.nicNo;
    final contactNo = p['contact_no']?.toString() ?? widget.user.contactNo;
    final instituteName =
        (institute['name'] ?? widget.user.institute?.name ?? 'Instivra')
            .toString();
    final instituteCategory =
        institute['category']?.toString() ?? widget.user.institute?.category;
    final instituteDistrict =
        institute['district']?.toString() ?? widget.user.institute?.district;
    final instituteLogo =
        institute['logo_url']?.toString() ?? widget.user.institute?.logoUrl;

    return RefreshIndicator(
      color: AppColors.brand500,
      onRefresh: _loadProfile,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
        children: [
          // Dark Forest Profile Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.darkForest, Color(0xFF123C32)],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.darkForest.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                StudentAvatar(
                  avatarUrl: avatarUrl,
                  fullName: fullName,
                  size: 74,
                  borderColor: AppColors.brand400,
                ),
                const SizedBox(height: 12),
                Text(
                  fullName,
                  textAlign: TextAlign.center,
                  style: AppTheme.serifHeading(
                    fontSize: 22,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    if (studentCode != null && studentCode.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          studentCode,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brand200,
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brand500.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.brand400.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        _loading
                            ? 'Student Account'
                            : '${enrollments.length} Active ${enrollments.length == 1 ? 'Class' : 'Classes'}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brand200,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Institute Details Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.inputBorder.withValues(alpha: 0.8),
              ),
            ),
            child: Row(
              children: [
                InstituteLogoBadge(logoUrl: instituteLogo, size: 48),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'YOUR INSTITUTE',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: AppColors.brand700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        instituteName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkForest,
                        ),
                      ),
                      if (instituteCategory != null ||
                          instituteDistrict != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          [instituteCategory, instituteDistrict]
                              .where((s) => s != null && s.isNotEmpty)
                              .join(' · '),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.darkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Personal Information Card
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
                const Text(
                  'Account Details',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkForest,
                  ),
                ),
                const SizedBox(height: 12),
                _DetailTile(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email Address',
                  value: email,
                ),
                _DetailTile(
                  icon: Icons.phone_outlined,
                  label: 'Contact Number',
                  value: (contactNo != null && contactNo.isNotEmpty)
                      ? contactNo
                      : 'Not provided',
                ),
                _DetailTile(
                  icon: Icons.credit_card_outlined,
                  label: 'NIC Number',
                  value: (nicNo != null && nicNo.isNotEmpty)
                      ? nicNo
                      : 'Not provided',
                ),
                if (widget.user.lastLoginAt != null)
                  _DetailTile(
                    icon: Icons.access_time_rounded,
                    label: 'Last Sign-In',
                    value: Formatters.formatDateTime(widget.user.lastLoginAt),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action Menu Items
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.inputBorder.withValues(alpha: 0.8),
              ),
            ),
            child: Column(
              children: [
                _ActionRow(
                  icon: Icons.badge_outlined,
                  iconBg: AppColors.brand50,
                  iconColor: AppColors.brand600,
                  title: 'View Digital Student ID Card',
                  subtitle: 'Show your official ID card & barcode',
                  onTap: widget.onOpenIdCardTab,
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                _ActionRow(
                  icon: Icons.lock_reset_rounded,
                  iconBg: AppColors.surfaceBlue,
                  iconColor: const Color(0xFF1D4ED8),
                  title: 'Change Password',
                  subtitle: 'Update your account login password',
                  onTap: _openChangePasswordDialog,
                ),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                _ActionRow(
                  icon: Icons.language_rounded,
                  iconBg: AppColors.surfaceMint,
                  iconColor: AppColors.brand700,
                  title: 'About Instivra',
                  subtitle: 'instivra.vercel.app',
                  onTap: () => launchUrl(
                    Uri.parse('https://instivra.vercel.app/'),
                    mode: LaunchMode.externalApplication,
                    webOnlyWindowName: '_blank',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Sign Out Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _confirmSignOut,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.errorText,
                backgroundColor: AppColors.errorBg,
                side: const BorderSide(color: AppColors.errorBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: const Text(
                'Sign Out',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: Image.asset(
              'assets/images/instivra-logo.png',
              height: 36,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: AppColors.brand600),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.darkMuted,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkForest,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 19, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkForest,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.darkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.inputIcon,
            ),
          ],
        ),
      ),
    );
  }
}
