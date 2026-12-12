import 'dart:async';

import 'package:flutter/material.dart';
import 'package:repsync/resources/colors/appcolors.dart';

class NormalButton extends StatefulWidget {
  const NormalButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.btnColor = const Color(0xFFCCFF00),
    this.width = 48,
    this.height = 48,
  });
  final IconData icon;
  final double width;
  final double height;
  final Color btnColor;
  final VoidCallback onTap;
  @override
  State<StatefulWidget> createState() => _NormalButtonState();
}
class _NormalButtonState extends State<NormalButton>{

  Timer? _timer;
  void _startAuto() {
    // Fire immediately once on press start
    widget.onTap();

    // Cancel any existing timer
    _timer?.cancel();

    // Repeat every 100 milliseconds while held down
    _timer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      widget.onTap();
    });
  }
  void _stopAuto() {
    _timer?.cancel();
  }
    @override
  void dispose() {
    _timer?.cancel(); // Always clean up timers in dispose!
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF1E2025),
        borderRadius: BorderRadius.circular(5),
      ),
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPressStart: (_) => _startAuto(),
        onLongPressEnd: (_) => _stopAuto(),
        onLongPressCancel: _stopAuto,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: widget.width,
            height: widget.height,
            alignment: Alignment.center,
            child: Icon(
              widget.icon,
              color: widget.btnColor,
              size: 30,
            ),
          ),
        ),
      ),
    );
  }
}

class ConfirmButton extends StatelessWidget {
  const ConfirmButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.btnColor = const Color(0xFFc3f400),
    this.width = double.infinity,
    this.height = 50,
    this.textColor = AppColors.mainTextColor4,
  });
  final String label;
  final IconData icon;
  final double width;
  final double height;
  final Color btnColor;
  final VoidCallback onTap;
  final Color textColor;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: btnColor,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: btnColor, // Glow color
            blurRadius: 20, // Spread of glow blur
            spreadRadius: 2,
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
                fontSize: 25,
              ),
            ),
            const SizedBox(width: 5,),
            Icon(icon,size: 30,color: textColor,),
          ],
        ),
      ),
    );
  }
}
