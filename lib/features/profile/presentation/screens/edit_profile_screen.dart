import 'package:flutter/widgets.dart';

import 'onboarding_screen.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => const OnboardingScreen(isEditing: true);
}
