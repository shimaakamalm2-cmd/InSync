import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/project/members/member_preview.dart';

class TopContributors extends StatelessWidget {
  final List<UserModel> users;

  const TopContributors({super.key, required this.users});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Top Contributors',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),

        const SizedBox(height: 24),

        GridView.builder(
          shrinkWrap: true,
          // physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: users.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 35,
            crossAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
            final user = users[index];

            return Column(
              children: [
                user.profileImageUrl != null && user.profileImageUrl!.isNotEmpty
                    ? CircleAvatar(
                        radius: 45,
                        backgroundImage: profileImageProvider(user.profileImageUrl),
                      )
                    : SizedBox(
                        width: 90,
                        height: 90,
                        child: DottedBorder(
                          options: const CircularDottedBorderOptions(
                            color: Colors.white,
                            strokeWidth: 8,
                            dashPattern: [20, 15],
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),

                const SizedBox(height: 12),

                Text(
                  user.name.split(' ').first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
