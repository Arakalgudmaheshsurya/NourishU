import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:nourishu_ai/main.dart';
import 'package:nourishu_ai/utils/validators.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChangePassword extends HookWidget {
  static String path = '/change_password';

  const ChangePassword({super.key});
  @override
  Widget build(BuildContext context) {
    final password = useTextEditingController();
    final newPassword = useTextEditingController();
    final confirmNewPassword = useTextEditingController();
    final formKey = useMemoized(GlobalKey<FormState>.new);

    return Scaffold(
      appBar: AppBar(title: Text('Change Password')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: password,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                decoration: const InputDecoration(
                  labelText: 'Your current password',
                ),
                validator: FormValidator.validateNotEmpty,
              ),
              const SizedBox(height: 14),

              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    supabase.auth.updateUser(
                      UserAttributes(password: newPassword.text),
                    );
                  }
                },
                child: Text("Change Password"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
