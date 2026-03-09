// register_view.dart
import 'package:flutter/material.dart';

class RegisterView extends StatelessWidget {
  const RegisterView({
    Key? key,
    // controllers
    required this.firstNameCtrl,
    required this.lastNameCtrl,
    required this.usernameCtrl,
    required this.emailCtrl,
    required this.phoneCtrl,
    required this.passwordCtrl,
    required this.confirmCtrl,
    // state
    required this.formKey,
    required this.loading,
    required this.showPw,
    required this.showConfirm,
    // validators
    required this.vFirst,
    required this.vUsername,
    required this.vEmail,
    required this.vPhone,
    required this.vPassword,
    required this.vConfirm,
    // actions
    required this.onTogglePw,
    required this.onToggleConfirm,
    required this.onSubmit,
  }) : super(key: key);

  // controllers
  final TextEditingController firstNameCtrl;
  final TextEditingController lastNameCtrl;
  final TextEditingController usernameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController phoneCtrl;
  final TextEditingController passwordCtrl;
  final TextEditingController confirmCtrl;

  // state
  final GlobalKey<FormState> formKey;
  final bool loading;
  final bool showPw;
  final bool showConfirm;

  // validators
  final String? Function(String?) vFirst;
  final String? Function(String?) vUsername;
  final String? Function(String?) vEmail;
  final String? Function(String?) vPhone;
  final String? Function(String?) vPassword;
  final String? Function(String?) vConfirm;

  // actions
  final VoidCallback onTogglePw;
  final VoidCallback onToggleConfirm;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Colors.black87, width: 1),
    );
    const inputPad = EdgeInsets.symmetric(horizontal: 16, vertical: 14);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                children: [
                  // โลโก้
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Colors.black,
                      image: const DecorationImage(
                        image: AssetImage('assets/logo.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'สมัครบัญชีผู้ใช้',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),

                  Form(
                    key: formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: firstNameCtrl,
                          decoration: InputDecoration(
                            hintText: 'ชื่อ',
                            enabledBorder: border,
                            focusedBorder: border,
                            contentPadding: inputPad,
                          ),
                          validator: vFirst,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: lastNameCtrl,
                          decoration: InputDecoration(
                            hintText: 'นามสกุล',
                            enabledBorder: border,
                            focusedBorder: border,
                            contentPadding: inputPad,
                          ),
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: usernameCtrl,
                          decoration: InputDecoration(
                            hintText: 'ชื่อผู้ใช้',
                            enabledBorder: border,
                            focusedBorder: border,
                            contentPadding: inputPad,
                          ),
                          validator: vUsername,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'อีเมล',
                            enabledBorder: border,
                            focusedBorder: border,
                            contentPadding: inputPad,
                          ),
                          validator: vEmail,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            hintText: 'เบอร์โทรศัพท์',
                            enabledBorder: border,
                            focusedBorder: border,
                            contentPadding: inputPad,
                          ),
                          validator: vPhone,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: passwordCtrl,
                          obscureText: !showPw,
                          decoration: InputDecoration(
                            hintText: 'รหัสผ่าน',
                            enabledBorder: border,
                            focusedBorder: border,
                            contentPadding: inputPad,
                            suffixIcon: IconButton(
                              onPressed: onTogglePw,
                              icon: Icon(showPw
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                            ),
                          ),
                          validator: vPassword,
                        ),
                        const SizedBox(height: 12),

                        TextFormField(
                          controller: confirmCtrl,
                          obscureText: !showConfirm,
                          decoration: InputDecoration(
                            hintText: 'ยืนยันรหัสผ่าน',
                            enabledBorder: border,
                            focusedBorder: border,
                            contentPadding: inputPad,
                            suffixIcon: IconButton(
                              onPressed: onToggleConfirm,
                              icon: Icon(showConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility),
                            ),
                          ),
                          validator: vConfirm,
                        ),
                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton(
                            onPressed: loading ? null : onSubmit,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              side: const BorderSide(
                                  color: Colors.black87, width: 1.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              textStyle:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            child: loading
                                ? const SizedBox(
                                    width: 20, height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('ลงทะเบียน'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
