import 'package:cached_network_image/cached_network_image.dart';
import 'package:chitchat/api/apis.dart';
import 'package:chitchat/helper/my_date_util.dart';
import 'package:chitchat/models/chat_user.dart';
import 'package:chitchat/models/message.dart';
import 'package:chitchat/screens/chat_screen.dart';
import 'package:chitchat/widgets/dialogs/profile_dialogs.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../main.dart';

class ChatUserCard extends StatefulWidget {
  final ChatUser user;
  const ChatUserCard({super.key, required this.user});

  @override
  State<ChatUserCard> createState() => _ChatUserCardState();
}

class _ChatUserCardState extends State<ChatUserCard> {
  Message? _message;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 2, horizontal: 4),
      // color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ChatScreen(user: widget.user)),
          );
        },
        child: StreamBuilder(
          stream: APIs.getLastMessage(widget.user),
          builder: (context, snapShot) {
            final data = snapShot.data?.docs;
            final list =
                data?.map((e) => Message.fromJson(e.data())).toList() ?? [];
            if (list.isNotEmpty) _message = list[0];

            return ListTile(
              // leading:const ,
              leading: InkWell(
                onTap: (){
                  showDialog(context: context, builder: (_)=>ProfileDialog(user: widget.user));
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(mq.height * .5),
                  child: CachedNetworkImage(
                    height: mq.height * .048,
                    width: mq.height * .048,
                    // color: Colors.yellow,
                    imageUrl: widget.user.image,
                    errorWidget: (context, url, error) =>
                        const CircleAvatar(child: Icon(CupertinoIcons.person)),
                  ),
                ),
              ),
              title: Text(widget.user.name),
              subtitle: Text(
                _message != null ? _message!.msg : widget.user.about,
                maxLines: 1,
              ),
              trailing: _message == null
                  ? null
                  : _message!.read.isEmpty && _message!.fromId != APIs.user.uid
                  ? Container(
                      margin: EdgeInsets.only(right: 9),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(30),
                      ),
                    )
                  : Text(
                      MyDateUtil.getLastMessageTime(context: context, time: _message!.sent),
                      style:const TextStyle(color: Colors.black54),
                    ),
            );
          },
        ),
      ),
    );
  }
}
