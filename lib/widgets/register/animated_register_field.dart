import 'package:flutter/material.dart';

/// Modern styled input field with focus micro-animations:
/// - Inactive: crisp white surface, #E4EAE5 subtle border, muted gray icon.
/// - Focused: pale mint (#F0F9F2) background, emerald (#0D631B) border & icon, soft glow.
/// - Safely handles internal vs external FocusNode lifecycle to prevent memory leaks.
/// - Smooth animated password visibility toggle.
class AnimatedRegisterField extends StatefulWidget {
  final String label;
  final IconData prefixIcon;
  final String hintText;
  final TextEditingController controller;
  final bool isPassword;
  final bool obscureText;
  final VoidCallback? onTogglePassword;
  final bool isNumber;
  final TextInputType? keyboardType;
  final FocusNode? focusNode;
  final Widget? suffix;
  final VoidCallback? onTap;
  final bool readOnly;

  const AnimatedRegisterField({
    super.key,
    required this.label,
    required this.prefixIcon,
    required this.hintText,
    required this.controller,
    this.isPassword = false,
    this.obscureText = false,
    this.onTogglePassword,
    this.isNumber = false,
    this.keyboardType,
    this.focusNode,
    this.suffix,
    this.onTap,
    this.readOnly = false,
  });

  @override
  State<AnimatedRegisterField> createState() => _AnimatedRegisterFieldState();
}

class _AnimatedRegisterFieldState extends State<AnimatedRegisterField> {
  FocusNode? _internalFocusNode;
  bool _isFocused = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant AnimatedRegisterField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_handleFocusChanged);
      widget.focusNode?.addListener(_handleFocusChanged);
    }
  }

  void _handleFocusChanged() {
    if (mounted) {
      final hasFocus = _effectiveFocusNode.hasFocus;
      if (_isFocused != hasFocus) {
        setState(() {
          _isFocused = hasFocus;
        });
      }
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    // Only dispose if created internally
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryEmerald = Color(0xFF0D631B);
    const mutedGray = Color(0xFF68746B);
    const darkText = Color(0xFF142018);
    const neutralBorder = Color(0xFFD2DAD3);
    const focusedMint = Color(0xFFEDF8EF);
    const inactiveFieldBg = Color(0xFFF3F5F3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Field Label (High-contrast soft white/mint on dark emerald card)
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 6.0),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: Colors.white,
              letterSpacing: 0.1,
            ),
          ),
        ),

        // Animated Input Container (Light surface matching LoginScreen)
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: _isFocused ? focusedMint : inactiveFieldBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isFocused ? primaryEmerald : neutralBorder,
              width: _isFocused ? 1.5 : 1.0,
            ),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: primaryEmerald.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: Row(
            children: [
              // Prefix Icon with focus tint transition
              Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 12.0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: Icon(
                    widget.prefixIcon,
                    key: ValueKey<bool>(_isFocused),
                    color: _isFocused ? primaryEmerald : mutedGray,
                    size: 20,
                  ),
                ),
              ),

              // Text Field
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _effectiveFocusNode,
                  readOnly: widget.readOnly,
                  onTap: widget.onTap,
                  obscureText: widget.isPassword && widget.obscureText,
                  keyboardType: widget.keyboardType ??
                      (widget.isNumber
                          ? const TextInputType.numberWithOptions(decimal: true)
                          : TextInputType.text),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    color: darkText,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: mutedGray.withValues(alpha: 0.65),
                      fontWeight: FontWeight.normal,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 0,
                    ),
                  ),
                ),
              ),

              // Suffix (Password Visibility toggle or custom suffix)
              if (widget.isPassword)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: IconButton(
                    iconSize: 20,
                    splashRadius: 20,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: Icon(
                        widget.obscureText
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        key: ValueKey<bool>(widget.obscureText),
                        color: _isFocused ? primaryEmerald : mutedGray,
                      ),
                    ),
                    onPressed: widget.onTogglePassword,
                  ),
                )
              else if (widget.suffix != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: widget.suffix!,
                )
              else
                const SizedBox(width: 8),
            ],
          ),
        ),
      ],
    );
  }
}
