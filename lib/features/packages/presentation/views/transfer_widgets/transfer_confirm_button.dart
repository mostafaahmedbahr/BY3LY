import 'package:by3ly/core/shared_widgets/custom_button.dart';
import 'package:flutter/material.dart';

/// The transfer page's confirm button, with a spinner while [loading].
class TransferConfirmButton extends StatelessWidget {
  const TransferConfirmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final bool loading;

  /// Null leaves the button inert.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      btnText: loading
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
          : Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
      onPressed: onPressed ?? () {},
    );
  }
}
