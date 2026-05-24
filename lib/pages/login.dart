import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:vehicle_inspection_final/features/profile/services/profile_service.dart';
import 'package:vehicle_inspection_final/services/config/enum_colors.dart';
import 'package:vehicle_inspection_final/widgets/forms/input.dart';
import 'package:vehicle_inspection_final/widgets/buttons/base_button.dart';
import 'package:vehicle_inspection_final/widgets/labels/label_body.dart';
import 'package:vehicle_inspection_final/widgets/others/server_settings.dart';
import 'package:vehicle_inspection_final/services/data/validator/input_validator.dart';

class PageLogin extends StatefulWidget {
  const PageLogin({super.key});

  @override
  State<PageLogin> createState() => _PageLoginState();
}

class _PageLoginState extends State<PageLogin> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final ProfileService _profileService = ProfileService();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      await _profileService.login(
        _usernameController.text,
        _passwordController.text,
        context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: EnumColors.surface.color,

        // App Bar with centered app name
        appBar: AppBar(
          title: WDLabelBody(
            label: 'Vehicle Inspection',
            style: Theme.of(context).appBarTheme.titleTextStyle,
          ),
          centerTitle: true,
          actions: const [
            WDServerSettings(),
          ],
        ),

        // Persistent bottom bar with app version
        persistentFooterButtons: [
          Container(
            width: double.infinity,
            alignment: Alignment.center,
            child: WDLabelBody(
              label: 'Version: 1.0.0+1',
              useAutoSize: false,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],

        // Main body with login form
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Gap(40),

                // App Icon/Logo placeholder
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: EnumColors.secondary.color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: EnumColors.secondary.color.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.build_circle,
                    size: 40,
                    color: Colors.white,
                  ),
                ),

                const Gap(32),

                // Welcome text
                WDLabelBody(
                  label: 'Welcome Back!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: EnumColors.secondary.color,
                        fontWeight: FontWeight.w700,
                      ),
                ),

                const Gap(8),

                WDLabelBody(
                  label: 'Please sign in to continue',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: EnumColors.onSurfaceVariant.color,
                      ),
                ),

                const Gap(40),

                // Login Card
                Card(
                  elevation: 8,
                  shadowColor: EnumColors.secondary.color.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Ticket Number field
                        WDInputField(
                          label: 'Ticket Number',
                          hintText: 'Enter ticket number',
                          onChanged: (value) =>
                              _usernameController.text = value,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter ticket number';
                            }
                            return null;
                          },
                          keyboardType: TextInputType.text,
                          controller: _usernameController,
                        ),

                        const Gap(16),

                        // Password field
                        WDInputField(
                          label: 'Password',
                          hintText: 'Enter your password',
                          onChanged: (value) =>
                              _passwordController.text = value,
                          validator: InputValidator.validatePassword,
                          isPassword: true,
                          controller: _passwordController,
                        ),

                        const Gap(24),

                        // Submit button
                        SizedBox(
                          width: double.infinity,
                          child: WDButton(
                            onTap: _handleLogin,
                            buttonType: ButtonTypes.button,
                            label: 'Sign In',
                            padding: const EdgeInsets.all(0),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Gap(40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
