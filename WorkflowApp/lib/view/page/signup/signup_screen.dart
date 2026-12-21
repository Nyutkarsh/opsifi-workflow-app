import 'package:opsifi_flutter/controller/signup/signup_controller.dart';
import 'package:opsifi_flutter/routes/app_routes.dart';
import 'package:opsifi_flutter/utils/enums.dart';
import 'package:opsifi_flutter/utils/images.dart';
import 'package:opsifi_flutter/utils/styles.dart';
import 'package:opsifi_flutter/utils/svg.dart';
import 'package:opsifi_flutter/utils/validator.dart';
import 'package:opsifi_flutter/view/widget/custom_text_form_field_with_label.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  SignupController signupController = Get.isRegistered<SignupController>()
      ? Get.find<SignupController>()
      : Get.put(SignupController());

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutCubic));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return GetBuilder<SignupController>(builder: (controller) {
      return Material(
        child: Scaffold(
          backgroundColor: const Color(0xFFFDF7F4),
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),

                // Logo Section
                Hero(
                  tag: 'app_logo',
                  child: Image.asset(
                    MyImages.opsifiLogo,
                    width: screenWidth * 0.28,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 32),

                // Progress Indicator
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: _buildProgressIndicator(controller.currentStep),
                ),

                const SizedBox(height: 24),

                // Form Section
                Expanded(
                  child: SingleChildScrollView(
                    child: Form(
                      key: controller.signupFormKey,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: Container(
                              padding: const EdgeInsets.all(32),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Header
                                  _buildStepHeader(controller.currentStep),

                                  const SizedBox(height: 32),

                                  // Step Content
                                  _buildStepContent(controller),

                                  const SizedBox(height: 32),

                                  // Navigation Buttons
                                  _buildNavigationButtons(controller),

                                  const SizedBox(height: 24),

                                  // Already have an account
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "Already have an account? ",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          Get.offNamed(AppRoutes.loginScreen);
                                        },
                                        child: Text(
                                          "Sign In",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFFD946EF),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF475569),
      ),
    );
  }

  Widget _buildProgressIndicator(int currentStep) {
    return Row(
      children: [
        _buildProgressStep(0, currentStep, "User Info"),
        Expanded(
          child: Container(
            height: 2,
            color: currentStep > 0
                ? const Color(0xFFD946EF)
                : const Color(0xFFE2E8F0),
          ),
        ),
        _buildProgressStep(1, currentStep, "Business"),
        Expanded(
          child: Container(
            height: 2,
            color: currentStep > 1
                ? const Color(0xFFD946EF)
                : const Color(0xFFE2E8F0),
          ),
        ),
        _buildProgressStep(2, currentStep, "Password"),
      ],
    );
  }

  Widget _buildProgressStep(int stepIndex, int currentStep, String label) {
    final isCompleted = currentStep > stepIndex;
    final isActive = currentStep == stepIndex;

    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted || isActive
                ? const Color(0xFFD946EF)
                : const Color(0xFFE2E8F0),
            border: Border.all(
              color: isActive
                  ? const Color(0xFFD946EF)
                  : isCompleted
                      ? const Color(0xFFD946EF)
                      : const Color(0xFFE2E8F0),
              width: 2,
            ),
          ),
          child: Center(
            child: isCompleted
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : Text(
                    '${stepIndex + 1}',
                    style: TextStyle(
                      color: isActive ? Colors.white : const Color(0xFF94A3B8),
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isActive || isCompleted
                ? const Color(0xFF475569)
                : const Color(0xFF94A3B8),
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildStepHeader(int currentStep) {
    String title;
    String subtitle;

    switch (currentStep) {
      case 0:
        title = "User Information";
        subtitle = "Tell us about yourself";
        break;
      case 1:
        title = "Business Information";
        subtitle = "Tell us about your business";
        break;
      case 2:
        title = "Security";
        subtitle = "Create a secure password";
        break;
      default:
        title = "Create Account";
        subtitle = "";
    }

    return Column(
      children: [
        Text(
          title,
          style: MyStyles.semiBold28.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF475569),
            letterSpacing: -0.4,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF64748B),
            letterSpacing: 0.1,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStepContent(SignupController controller) {
    switch (controller.currentStep) {
      case 0:
        return _buildUserInformationStep(controller);
      case 1:
        return _buildBusinessInformationStep(controller);
      case 2:
        return _buildPasswordStep(controller);
      default:
        return Container();
    }
  }

  Widget _buildUserInformationStep(SignupController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextFormFieldWithLabel(
          controller: controller.usernameController,
          label: "Username",
          hintText: "Enter your username",
          prefixSvg: MySvg.username,
          focusNode: controller.usernameFocus,
          validator: (value) => Validator.validateNull("Username", value),
        ),
        const SizedBox(height: 16),
        CustomTextFormFieldWithLabel(
          controller: controller.userEmailController,
          label: "Email",
          hintText: "Enter your email",
          prefixSvg: MySvg.username,
          focusNode: controller.userEmailFocus,
          validator: (value) => Validator.validateNull("Email", value),
        ),
        const SizedBox(height: 16),
        CustomTextFormFieldWithLabel(
          controller: controller.userMobileController,
          label: "Mobile Number",
          hintText: "Enter your mobile number",
          prefixSvg: MySvg.username,
          focusNode: controller.userMobileFocus,
          validator: (value) => Validator.validateNull("Mobile Number", value),
        ),
      ],
    );
  }

  Widget _buildBusinessInformationStep(SignupController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextFormFieldWithLabel(
          controller: controller.businessNameController,
          label: "Business Name",
          hintText: "Enter your business name",
          prefixSvg: MySvg.username,
          focusNode: controller.businessNameFocus,
          validator: (value) => Validator.validateNull("Business Name", value),
        ),
        const SizedBox(height: 16),
        CustomTextFormFieldWithLabel(
          controller: controller.businessAddressController,
          label: "Business Address",
          hintText: "Enter your business address",
          prefixSvg: MySvg.username,
          focusNode: controller.businessAddressFocus,
          validator: (value) =>
              Validator.validateNull("Business Address", value),
        ),
        const SizedBox(height: 16),
        _buildDropdownField(
          label: "Business Type",
          value: controller.selectedBusinessType,
          items: BusinessTypes.options
              .map((option) => DropdownMenuItem(
                    value: option.value,
                    child: Text(option.label),
                  ))
              .toList(),
          onChanged: (value) => controller.setBusinessType(value),
          hint: "Select business type",
        ),
        const SizedBox(height: 16),
        _buildDropdownField(
          label: "Business SubType",
          value: controller.selectedBusinessSubType,
          items: BusinessSubTypes.options
              .map((option) => DropdownMenuItem(
                    value: option.value,
                    child: Text(option.label),
                  ))
              .toList(),
          onChanged: (value) => controller.setBusinessSubType(value),
          hint: "Select business subtype",
        ),
        const SizedBox(height: 16),
        _buildDropdownField(
          label: "Country",
          value: controller.selectedBusinessCountry,
          items: Countries.options
              .map((option) => DropdownMenuItem(
                    value: option.value,
                    child: Text(option.label),
                  ))
              .toList(),
          onChanged: (value) => controller.setBusinessCountry(value),
          hint: "Select country",
        ),
      ],
    );
  }

  Widget _buildPasswordStep(SignupController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomTextFormFieldWithLabel(
          controller: controller.passwordController,
          label: "Password",
          hintText: "Enter your password",
          isPassword: true,
          prefixSvg: MySvg.password,
          focusNode: controller.passwordFocus,
          validator: (value) => Validator.validatePassword(value),
        ),
        const SizedBox(height: 8),
        Text(
          "Password must contain:\n• At least 8 characters\n• One uppercase letter\n• One number\n• One special character",
          style: TextStyle(
            fontSize: 12,
            color: const Color(0xFF64748B),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        CustomTextFormFieldWithLabel(
          controller: controller.confirmPasswordController,
          label: "Confirm Password",
          hintText: "Re-enter your password",
          isPassword: true,
          prefixSvg: MySvg.password,
          focusNode: controller.confirmPasswordFocus,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Confirm Password is required";
            }
            if (value != controller.passwordController.text) {
              return "Passwords do not match";
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildNavigationButtons(SignupController controller) {
    return Row(
      children: [
        // Back Button
        if (controller.currentStep > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: () => controller.previousStep(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xFFD946EF)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Back",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFD946EF),
                ),
              ),
            ),
          ),
        if (controller.currentStep > 0) const SizedBox(width: 16),

        // Next/Submit Button
        Expanded(
          flex: controller.currentStep > 0 ? 1 : 1,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment(0.707, -0.707),
                end: Alignment(-0.707, 0.707),
                colors: [
                  Color(0xFFD946EF),
                  Color(0xFFEC4899),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD946EF).withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: controller.loading
                    ? null
                    : () async {
                        if (controller.currentStep < 2) {
                          // Validate current step before proceeding
                          if (controller.signupFormKey.currentState!
                              .validate()) {
                            controller.nextStep();
                          }
                        } else {
                          // Final step - submit form
                          if (controller.signupFormKey.currentState!
                              .validate()) {
                            await controller.signup(() {
                              Get.offNamed(AppRoutes.loginScreen);
                            });
                          }
                        }
                      },
                child: Container(
                  width: double.infinity,
                  height: 48,
                  alignment: Alignment.center,
                  child: controller.loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          controller.currentStep < 2 ? "Next" : "Sign Up",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required Function(String?) onChanged,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: const Color(0xFF94A3B8),
              fontSize: 14,
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: const Color(0xFFE2E8F0),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: const Color(0xFFD946EF),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Colors.red,
              ),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          items: items,
          onChanged: onChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "$label is required";
            }
            return null;
          },
        ),
      ],
    );
  }
}
