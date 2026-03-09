import 'package:flutter/material.dart';

class LoginStyles {
  // Layout
  static const double maxFormWidth = 360;
  static const double formPX = 24;
  static const double formPY = 16;
  static const double buttonHeight = 48;
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(20));
  static const BorderRadius buttonRadius = BorderRadius.all(Radius.circular(18));
  static const BorderRadius iconButtonRadius = BorderRadius.all(Radius.circular(12));

  // Colors
  static const Color divider = Color(0xFFDDDDDD);
  static const Color border = Colors.black87;
  static const Color textPrimary = Colors.black;
  static const Color textSecondary = Colors.black87;

  // Text
  static const TextStyle title = TextStyle(fontSize: 22, fontWeight: FontWeight.w700);
  static const TextStyle link = TextStyle(
    decoration: TextDecoration.underline,
    fontWeight: FontWeight.w700,
  );

  // โลโก้
  static BoxDecoration logoBoxDecoration() => BoxDecoration(
        borderRadius: cardRadius,
        color: Colors.black,
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 8)),
        ],
        image: const DecorationImage(
          image: AssetImage('assets/logo.png'),
          fit: BoxFit.cover,
        ),
      );

  // Input
  static const InputDecoration emailInput = InputDecoration(hintText: 'อีเมล');

  static InputDecoration passwordInput({
    required bool show,
    required VoidCallback onToggle,
  }) =>
      InputDecoration(
        hintText: 'รหัสผ่าน',
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(show ? Icons.visibility_off : Icons.visibility),
        ),
      );

  // Buttons
  static ButtonStyle primaryFilledButton() => FilledButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        side: const BorderSide(color: border, width: 1.2),
        shape: const RoundedRectangleBorder(borderRadius: buttonRadius),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        minimumSize: const Size.fromHeight(buttonHeight),
      );

  static ButtonStyle textBtn() =>
      TextButton.styleFrom(padding: const EdgeInsets.only(top: 8), foregroundColor: textSecondary);

  static BoxDecoration socialIconBox() => BoxDecoration(
        borderRadius: iconButtonRadius,
        border: Border.all(color: divider),
      );

  // Widgets ช่วย
  static Widget orDivider() => Row(
        children: const [
          Expanded(child: Divider(color: divider)),
          Padding(padding: EdgeInsets.symmetric(horizontal: 8.0), child: Text('หรือ')),
          Expanded(child: Divider(color: divider)),
        ],
      );
}
