import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../logic/password_rules.dart';

/// Lista de requisitos de la contraseña que se marcan mientras se escribe.
class PasswordChecklist extends StatelessWidget {
  const PasswordChecklist({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final items = <(String, bool)>[
      ('Mínimo 8 caracteres', PasswordRules.hasMinLength(password)),
      ('Al menos un número', PasswordRules.hasDigit(password)),
      ('Al menos una mayúscula', PasswordRules.hasUpper(password)),
      ('Al menos un carácter especial (! @ # \$ % ...)', PasswordRules.hasSpecial(password)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (text, ok) in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Row(
              children: [
                Icon(ok ? Icons.check_circle : Icons.radio_button_unchecked,
                    size: 15, color: ok ? AppColors.green : AppColors.textLight),
                const SizedBox(width: 6),
                Text(text,
                    style: TextStyle(
                        fontSize: 12,
                        color: ok ? AppColors.green : AppColors.textMuted)),
              ],
            ),
          ),
      ],
    );
  }
}
