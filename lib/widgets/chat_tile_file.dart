// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';

import 'package:fully_chat_app/Models/user_profile.dart';

class ChatTileFile extends StatelessWidget {
  final UserProfile userProfile;
  final Function onTap;

  const ChatTileFile({
    super.key,
    required this.userProfile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () {
        onTap();
      },
      dense: false,
      leading: CircleAvatar(),
      title: Text(userProfile.name),
    );
  }
}
