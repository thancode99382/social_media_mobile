import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:social_media_mobile/core/extension/context_extensions.dart';
import 'package:social_media_mobile/core/theme/app_colors.dart';

class StoryItem extends StatelessWidget {
  final String name;
  final String? profileImage; // allow null for add-new
  final bool isAddNew;

  StoryItem({
    required this.name,
    this.profileImage, // not required anymore
    this.isAddNew = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double gradientRing = 3.w; // gradient border thickness
    final double gapRing = 0.w; // transparent ring thickness
    final double imageInset = 4.w; // extra padding to make image smaller

    return Column(
      children: [
        Container(
          width: 75.w,
          height: 75.h,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Draw only the gradient stroke (ring), not a filled circle.
              CustomPaint(
                size: Size(75.w, 75.h),
                painter: _GradientRingPainter(
                  gradient: AppColors.primaryGradient,
                  strokeWidth: gradientRing,
                ),
              ),

              if (isAddNew)
                Padding(
                  padding: EdgeInsets.all(gradientRing + gapRing),
                  child: Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle, // inner fill for add button
                    ),
                    alignment: Alignment.center,
                    child: ShaderMask(
                      shaderCallback: (bounds) =>
                          AppColors.primaryGradient.createShader(
                        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
                      ),
                      blendMode: BlendMode.srcIn,
                      child: Icon(
                        Icons.add,
                        size: 22.w,
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.all(gradientRing + gapRing + imageInset),
                  child: ClipOval(
                    child: profileImage != null
                        ? Image.network(
                            profileImage!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppColors.gray300,
                                child: Icon(
                                  Icons.person,
                                  color: AppColors.gray300,
                                  size: 26.w,
                                ),
                              );
                            },
                          )
                        : Icon(
                            Icons.person,
                            color: AppColors.gray600,
                            size: 26.w,
                          ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          name,
          style: context.tt.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// Paints a stroked circular gradient ring.
class _GradientRingPainter extends CustomPainter {
  final Gradient gradient;
  final double strokeWidth;

  _GradientRingPainter({
    required this.gradient,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true;

    final radius = (size.shortestSide / 2) - strokeWidth / 2;
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientRingPainter oldDelegate) {
    return oldDelegate.gradient != gradient ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
