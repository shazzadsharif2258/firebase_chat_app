import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_apps/widgets/message_bubble.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatMessages extends StatelessWidget {
  const ChatMessages({super.key});

  @override
  Widget build(BuildContext context) {
    final authUser = FirebaseAuth.instance.currentUser!;
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('chat')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return Center(child: Text('No messages found.'));
        }
        if (snapshot.hasError) {
          return Center(child: Text('An error occurred!'));
        }
        final chatDoc = snapshot.data!.docs;
        return ListView.builder(
          padding: EdgeInsets.only(
            top: 10,
            left: 13,
            right: 13,
            bottom: 40,
          ),
          reverse: true,
          itemCount: chatDoc.length,
          itemBuilder: (context, index) {
            final msg = chatDoc[index].data();
            final nextChatMsg = index + 1 < chatDoc.length
                ? chatDoc[index + 1].data()
                : null;
            final currentUser = msg['userId'];
            final nextuser = nextChatMsg != null
                ? nextChatMsg['userId']
                : null;
            final nextUserIsSame = nextuser == currentUser;

            if (nextUserIsSame) {
              return MessageBubble.next(
                message: msg['text'],
                isMe: authUser.uid == currentUser,
              );
            } else {
              return MessageBubble.first(
                userImage: msg['userImage'],
                username: msg['username'],
                message: msg['text'],
                isMe: authUser.uid == currentUser,
              );
            }
          },
        );
      },
    );
  }
}
