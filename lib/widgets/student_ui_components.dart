import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';

/// Compact `< December 2026 >` billing month selector matching Instivra Web.
class MonthSwitcherPill extends StatelessWidget {
  final String billingMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const MonthSwitcherPill({
    super.key,
    required this.billingMonth,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.brand200.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkForest.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onPrevious,
            tooltip: 'Previous Month',
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: const Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: AppColors.darkForest,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 13,
                color: AppColors.brand600,
              ),
              const SizedBox(width: 6),
              Text(
                Formatters.formatBillingMonthLabel(billingMonth),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkForest,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: onNext,
            tooltip: 'Next Month',
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.darkForest,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact `< 2026 >` year switcher for the 12-month fee tracker.
class YearSwitcherPill extends StatelessWidget {
  final int year;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const YearSwitcherPill({
    super.key,
    required this.year,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.brand200.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkForest.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onPrevious,
            tooltip: 'Previous Year',
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: const Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: AppColors.darkForest,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.date_range_rounded,
                size: 14,
                color: AppColors.brand600,
              ),
              const SizedBox(width: 6),
              Text(
                year.toString(),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkForest,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: onNext,
            tooltip: 'Next Year',
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
            icon: const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.darkForest,
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular fee completion progress ring for the Student Dashboard hero banner.
class FeeProgressRing extends StatelessWidget {
  final int percentage;
  final double size;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;
  final Color textColor;

  const FeeProgressRing({
    super.key,
    required this.percentage,
    this.size = 72,
    this.strokeWidth = 7.5,
    this.activeColor = AppColors.brand400,
    this.trackColor = const Color(0x33FFFFFF),
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0, 100);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: clamped / 100.0,
          strokeWidth: strokeWidth,
          activeColor: activeColor,
          trackColor: trackColor,
        ),
        child: Center(
          child: Text(
            '$clamped%',
            style: TextStyle(
              fontSize: size * 0.23,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color activeColor;
  final Color trackColor;

  _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.activeColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor;
  }
}

/// Payment card pill badge (`Full Card`, `Half Card`, `Free Card`).
class CardTypeBadge extends StatelessWidget {
  final String? paymentType;

  const CardTypeBadge({super.key, required this.paymentType});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (paymentType) {
      case 'half_card':
        bg = AppColors.surfaceAmber;
        fg = AppColors.amberText;
      case 'free_card':
        bg = AppColors.surfaceBlue;
        fg = const Color(0xFF1D4ED8);
      default:
        bg = AppColors.brand50;
        fg = AppColors.brand700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        Formatters.formatPaymentType(paymentType),
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

/// Paid / Unpaid pill badge matching Instivra Web Student Portal.
class PaymentStatusBadge extends StatelessWidget {
  final bool isPaid;

  const PaymentStatusBadge({super.key, required this.isPaid});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPaid ? AppColors.brand50 : AppColors.surfaceAmber,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isPaid ? AppColors.brand200 : AppColors.amberBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPaid ? Icons.check_circle_outline_rounded : Icons.schedule_rounded,
            size: 13,
            color: isPaid ? AppColors.brand600 : AppColors.amberText,
          ),
          const SizedBox(width: 4),
          Text(
            isPaid ? 'Paid' : 'Unpaid',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isPaid ? AppColors.brand700 : AppColors.amberText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Student avatar with Cloudinary network image (`Alignment.topCenter`) + initials fallback.
class StudentAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String fullName;
  final double size;
  final Color? borderColor;

  const StudentAvatar({
    super.key,
    required this.avatarUrl,
    required this.fullName,
    this.size = 48,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final hasUrl = avatarUrl != null && avatarUrl!.trim().isNotEmpty;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.brand100,
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(
          color: borderColor ?? AppColors.brand200.withValues(alpha: 0.8),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasUrl
          ? Image.network(
              avatarUrl!,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              errorBuilder: (_, _, _) => _initials(),
            )
          : _initials(),
    );
  }

  Widget _initials() {
    return Center(
      child: Text(
        Formatters.initials(fullName),
        style: TextStyle(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          color: AppColors.brand700,
        ),
      ),
    );
  }
}

/// Institute logo with crisp rounded container + graceful icon fallback.
class InstituteLogoBadge extends StatelessWidget {
  final String? logoUrl;
  final double size;

  const InstituteLogoBadge({
    super.key,
    required this.logoUrl,
    this.size = 38,
  });

  @override
  Widget build(BuildContext context) {
    final hasUrl = logoUrl != null && logoUrl!.trim().isNotEmpty;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.brand200.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkForest.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: hasUrl
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                logoUrl!,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => _fallback(),
              ),
            )
          : _fallback(),
    );
  }

  Widget _fallback() {
    return Icon(
      Icons.apartment_rounded,
      size: size * 0.52,
      color: AppColors.brand600,
    );
  }
}

/// Clean error card with retry action.
class ErrorRetryCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorRetryCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.errorBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.error_outline_rounded,
                color: AppColors.errorText,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Unable to load data',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.errorText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.errorText,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkForest,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}

/// Clean empty state card.
class EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.inputBorder.withValues(alpha: 0.7)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.surfaceMint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, size: 26, color: AppColors.brand600),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.darkForest,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.darkMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
