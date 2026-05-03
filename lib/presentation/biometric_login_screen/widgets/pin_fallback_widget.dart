import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PinFallbackWidget extends StatefulWidget {
  final Function(String) onPinEntered;
  final TextEditingController? employeeIdController;
  final bool isVisible;
  final String? errorMessage;
  final bool isLocked;
  final int lockoutSeconds;

  const PinFallbackWidget({
    Key? key,
    required this.onPinEntered,
    this.employeeIdController,
    this.isVisible = false,
    this.errorMessage,
    this.isLocked = false,
    this.lockoutSeconds = 0,
  }) : super(key: key);

  @override
  State<PinFallbackWidget> createState() => _PinFallbackWidgetState();
}

class _PinFallbackWidgetState extends State<PinFallbackWidget> {
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();
  List<String> _pinDigits = ['', '', '', ''];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pinController.addListener(_onPinChanged);
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  void _onPinChanged() {
    String pin = _pinController.text;
    setState(() {
      for (int i = 0; i < 4; i++) {
        _pinDigits[i] = i < pin.length ? pin[i] : '';
      }
      _currentIndex = pin.length;
    });

    if (pin.length == 4) {
      widget.onPinEntered(pin);
    }
  }

  void _onNumberTap(String number) {
    if (widget.isLocked) return;

    if (_pinController.text.length < 4) {
      _pinController.text += number;
    }
  }

  void _onBackspace() {
    if (widget.isLocked) return;

    if (_pinController.text.isNotEmpty) {
      _pinController.text =
          _pinController.text.substring(0, _pinController.text.length - 1);
    }
  }

  void _clearPin() {
    if (widget.isLocked) return;

    _pinController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: widget.isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: widget.isVisible ? null : 0,
        child: widget.isVisible
            ? Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                child: Column(
                  children: [
                    Text(
                      widget.isLocked
                          ? 'Compte verrouillé'
                          : 'Connexion avec code PIN',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: widget.isLocked || widget.errorMessage != null
                            ? AppTheme.lightTheme.colorScheme.error
                            : AppTheme.lightTheme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 3.h),

                    if (widget.employeeIdController != null)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: TextField(
                          controller: widget.employeeIdController,
                          decoration: InputDecoration(
                            labelText: 'ID Employé',
                            hintText: 'Ex: ADMIN001',
                            prefixIcon: Icon(Icons.badge_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: AppTheme.lightTheme.colorScheme.surface,
                          ),
                          enabled: !widget.isLocked,
                          textCapitalization: TextCapitalization.characters,
                        ),
                      ),

                    if (widget.isLocked) ...[
                      SizedBox(height: 1.h),
                      Text(
                        'Réessayez dans ${widget.lockoutSeconds} secondes',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],

                    if (widget.errorMessage != null && !widget.isLocked) ...[
                      SizedBox(height: 1.h),
                      Text(
                        widget.errorMessage!,
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],

                    SizedBox(height: 4.h),

                    // PIN Display
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) {
                        return Container(
                          margin: EdgeInsets.symmetric(horizontal: 2.w),
                          width: 12.w,
                          height: 12.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: widget.errorMessage != null
                                  ? AppTheme.lightTheme.colorScheme.error
                                  : _pinDigits[index].isNotEmpty
                                      ? AppTheme.lightTheme.colorScheme.primary
                                      : AppTheme.lightTheme.colorScheme.outline,
                              width: 2,
                            ),
                            color: _pinDigits[index].isNotEmpty
                                ? AppTheme.lightTheme.colorScheme.primary
                                : Colors.transparent,
                          ),
                          child: _pinDigits[index].isNotEmpty
                              ? Center(
                                  child: Container(
                                    width: 3.w,
                                    height: 3.w,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppTheme
                                          .lightTheme.colorScheme.onPrimary,
                                    ),
                                  ),
                                )
                              : null,
                        );
                      }),
                    ),

                    SizedBox(height: 4.h),

                    // Number Pad
                    _buildNumberPad(),

                    SizedBox(height: 3.h),

                    // Forgot PIN Button
                    TextButton(
                      onPressed: widget.isLocked
                          ? null
                          : () {
                              // Handle forgot PIN
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Code de réinitialisation envoyé par email'),
                                  backgroundColor:
                                      AppTheme.lightTheme.colorScheme.primary,
                                ),
                              );
                            },
                      child: Text(
                        'Code PIN oublié ?',
                        style:
                            AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                          color: widget.isLocked
                              ? AppTheme.lightTheme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.5)
                              : AppTheme.lightTheme.colorScheme.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  Widget _buildNumberPad() {
    return Container(
      constraints: BoxConstraints(maxWidth: 80.w),
      child: Column(
        children: [
          // Row 1: 1, 2, 3
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumberButton('1'),
              _buildNumberButton('2'),
              _buildNumberButton('3'),
            ],
          ),

          SizedBox(height: 2.h),

          // Row 2: 4, 5, 6
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumberButton('4'),
              _buildNumberButton('5'),
              _buildNumberButton('6'),
            ],
          ),

          SizedBox(height: 2.h),

          // Row 3: 7, 8, 9
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNumberButton('7'),
              _buildNumberButton('8'),
              _buildNumberButton('9'),
            ],
          ),

          SizedBox(height: 2.h),

          // Row 4: Clear, 0, Backspace
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildActionButton(
                icon: 'clear',
                onTap: _clearPin,
              ),
              _buildNumberButton('0'),
              _buildActionButton(
                icon: 'backspace',
                onTap: _onBackspace,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _onNumberTap(number);
      },
      child: Container(
        width: 15.w,
        height: 15.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.isLocked
              ? AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5)
              : AppTheme.lightTheme.colorScheme.surface,
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: widget.isLocked
              ? null
              : [
                  BoxShadow(
                    color: AppTheme.lightTheme.colorScheme.shadow
                        .withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Center(
          child: Text(
            number,
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: widget.isLocked
                  ? AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.5)
                  : AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: widget.isLocked
          ? null
          : () {
              HapticFeedback.lightImpact();
              onTap();
            },
      child: Container(
        width: 15.w,
        height: 15.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.isLocked
              ? AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5)
              : AppTheme.lightTheme.colorScheme.surface,
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: icon,
            size: 6.w,
            color: widget.isLocked
                ? AppTheme.lightTheme.colorScheme.onSurface
                    .withValues(alpha: 0.5)
                : AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
