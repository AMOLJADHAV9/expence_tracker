import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<IconData> icons;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.icons,
  });

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = Tween<double>(
      begin: _getPosition(widget.currentIndex),
      end: _getPosition(widget.currentIndex),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(CustomBottomNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _animation = Tween<double>(
        begin: _getPosition(oldWidget.currentIndex),
        end: _getPosition(widget.currentIndex),
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _getPosition(int index) {
    // Returns fractional position 0.0 to 1.0 (center of icon)
    return (2 * index + 1) / (2 * widget.icons.length);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    // We want it to be dark even in light mode, based on user image.
    // The user's image shows a very dark grey background regardless of app theme.
    final Color bgColor = const Color(0xFF282828);
    final Color activeColor = const Color(0xFF4C8DFF); // Blue from the image
    final Color inactiveColor = const Color(0xFF8E8E8E);

    return Container(
      height: 90,
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      color: Colors.transparent,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final double dotRadius = 4.0;
              // Center of the active section
              final double centerX = constraints.maxWidth * _animation.value;
              final double leftDotPos = centerX - dotRadius;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  CustomPaint(
                    size: Size(constraints.maxWidth, 70),
                    painter: NavBarPainter(
                      position: _animation.value,
                      color: bgColor,
                    ),
                  ),
                  SizedBox(
                    height: 70,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(widget.icons.length, (index) {
                        final isActive = widget.currentIndex == index;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => widget.onTap(index),
                          child: SizedBox(
                            width: constraints.maxWidth / widget.icons.length,
                            child: Icon(
                              widget.icons[index],
                              color: isActive ? activeColor : inactiveColor,
                              size: 26,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  Positioned(
                    top: -6, // Hovers just above the dip
                    left: leftDotPos,
                    child: Container(
                      width: dotRadius * 2,
                      height: dotRadius * 2,
                      decoration: BoxDecoration(
                        color: activeColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: activeColor.withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class NavBarPainter extends CustomPainter {
  final double position;
  final Color color;

  NavBarPainter({required this.position, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final double radius = 24.0;

    final double centerLoc = size.width * position;

    // Dimensions of the dip
    final double dipRadius = 26.0;
    final double dipDepth = 14.0;

    path.moveTo(radius, 0);

    // Flat line before dip
    path.lineTo(centerLoc - dipRadius * 1.5, 0);

    // Dip cubic bezier
    path.cubicTo(
      centerLoc - dipRadius * 0.5, 0,
      centerLoc - dipRadius, dipDepth,
      centerLoc, dipDepth,
    );
    path.cubicTo(
      centerLoc + dipRadius, dipDepth,
      centerLoc + dipRadius * 0.5, 0,
      centerLoc + dipRadius * 1.5, 0,
    );

    // Flat line after dip
    path.lineTo(size.width - radius, 0);

    // Top Right Corner
    path.arcToPoint(Offset(size.width, radius), radius: Radius.circular(radius));

    // Right Line
    path.lineTo(size.width, size.height - radius);

    // Bottom Right Corner
    path.arcToPoint(Offset(size.width - radius, size.height), radius: Radius.circular(radius));

    // Bottom Line
    path.lineTo(radius, size.height);

    // Bottom Left Corner
    path.arcToPoint(Offset(0, size.height - radius), radius: Radius.circular(radius));

    // Left Line
    path.lineTo(0, radius);

    // Top Left Corner
    path.arcToPoint(Offset(radius, 0), radius: Radius.circular(radius));

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant NavBarPainter oldDelegate) {
    return oldDelegate.position != position || oldDelegate.color != color;
  }
}
