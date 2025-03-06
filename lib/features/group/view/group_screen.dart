import 'package:flutter/material.dart';
import 'package:office_book_app/utils/constants/app_images.dart';
import 'package:office_book_app/utils/extension/sized_box_extension.dart';
import 'package:office_book_app/utils/widgets/footer_widget.dart';
import 'package:office_book_app/utils/widgets/header_widget.dart';

import '../../../utils/constants/app_colors.dart';
import '../widget/custom_group_card_widget.dart';

class GroupScreen extends StatelessWidget {
  const GroupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const HeaderWidget(),
              40.height,
              GroupCustomWidget(
                title: "Bhanudas Dere English Medium School",
                subtitle: "Karhe Ghat, Sangmaner",
                path: AppImages.akarTextAlignLeft,
                onTap: () {
                  print("Tapped!");
                },
              ),
              const Spacer(),
              const FooterWidget(getStart: true),
            ],
          ),
        ),
      ),
    );
  }
}
