import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';

import '../../utils/constants/app_colors.dart';
import '../../utils/themes/app_text_style.dart';
import 'security_status_model.dart';

class SecurityWarningScreen extends StatefulWidget {
  final SecurityStatus securityStatus;

  const SecurityWarningScreen({
    super.key,
    required this.securityStatus,
  });

  @override
  State<SecurityWarningScreen> createState() => _SecurityWarningScreenState();
}

class _SecurityWarningScreenState extends State<SecurityWarningScreen> {
  bool _showInstructions = false;

  @override
  Widget build(BuildContext context) {
    if (_showInstructions && widget.securityStatus.isDeveloperMode) {
      return _buildDeveloperModeInstructions();
    }
    return _buildSecurityWarning();
  }

  Widget _buildSecurityWarning() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '⚠️',
                style: AppTextStyle.mediumNormalText.copyWith(fontSize: 80),
              ),
              24.height,
              Text(
                'Security Warning',
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 28,
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              16.height,
              Text(
                _getWarningMessage(),
                textAlign: TextAlign.center,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  height: 1.5,
                  color: AppColors.white,
                ),
              ),
              40.height,
              if (widget.securityStatus.isDeveloperMode)
                _buildHowToDisableButton(),
              _buildExitButton(),
            ],
          ),
        ),
      ),
    );
  }

  String _getWarningMessage() {
    if (widget.securityStatus.isDeveloperMode) {
      return 'Developer mode is enabled on your device.\n\n'
          'Please disable it to continue using the app.';
    } else if (widget.securityStatus.isJailBroken) {
      return 'Your device appears to be jailbroken/rooted.\n\n'
          'This app cannot be used on modified devices.';
    } else {
      return 'Mock location has been detected.\n\n'
          'Please disable mock location to continue.';
    }
  }

  Widget _buildHowToDisableButton() {
    return Column(
      children: [
        ElevatedButton(
          onPressed: () {
            setState(() {
              _showInstructions = true;
            });
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: 40,
              vertical: 16,
            ),
            backgroundColor: Colors.blue,
          ),
          child: Text(
            'How to Disable?',
            style: AppTextStyle.mediumNormalText.copyWith(
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ),
        12.height,
      ],
    );
  }

  Widget _buildExitButton() {
    return ElevatedButton(
      onPressed: SystemNavigator.pop,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 40,
          vertical: 16,
        ),
        backgroundColor: Colors.red,
      ),
      child: Text(
        'Exit App',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 16,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildDeveloperModeInstructions() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to Disable Developer Mode',
                      style: AppTextStyle.mediumNormalText.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                    24.height,
                    ..._buildInstructionSteps(),
                    24.height,
                    _buildInstructionNote(),
                  ],
                ),
              ),
            ),
            24.height,
            _buildBottomButtons(),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildInstructionSteps() {
    const steps = [
      'Go to Settings',
      'Scroll down and tap "About Phone"',
      'Tap "Build Number" exactly 7 times',
      'Go back to main Settings',
      'Find and open "Developer Options"',
      'Toggle OFF "Developer Mode" or "USB Debugging"',
      'Restart your device',
      'Launch this app again',
    ];

    return List.generate(
      steps.length,
      (index) => _buildInstructionStep(index + 1, steps[index]),
    );
  }

  Widget _buildInstructionStep(int number, String instruction) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                '$number',
                style: AppTextStyle.mediumNormalText.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          16.width,
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                instruction,
                style: AppTextStyle.mediumNormalText.copyWith(
                  fontSize: 16,
                  height: 1.4,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildInstructionNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange),
      ),
      child: Text(
        'After disabling Developer Mode and restarting your device, '
        'the app will function normally.',
        style: AppTextStyle.mediumNormalText.copyWith(
          fontSize: 14,
          color: AppColors.white,
        ),
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _showInstructions = false;
              });
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.grey,
            ),
            child: Text(
              'Back',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ),
        12.width,
        Expanded(
          child: ElevatedButton(
            onPressed: SystemNavigator.pop,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: Colors.red,
            ),
            child: Text(
              'Exit App',
              style: AppTextStyle.mediumNormalText.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}