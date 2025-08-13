import 'package:cached_network_image/cached_network_image.dart';
import 'package:chitchat/helper/my_date_util.dart';
import 'package:chitchat/models/chat_user.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


import '../main.dart';

class ViewProfileScreen extends StatefulWidget {
  final ChatUser user;
  const ViewProfileScreen({super.key, required this.user});

  @override
  State<ViewProfileScreen> createState() => _ViewProfileScreenState();
}

class _ViewProfileScreenState extends State<ViewProfileScreen> {

  List<ChatUser> list = [];
  @override
  Widget build(BuildContext context) {
    //initializing media query (for getting device screen size)
    mq = MediaQuery.sizeOf(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(title: Text(widget.user.name)),
        floatingActionButton: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Joined : ", style: const TextStyle(color: Colors.black87, fontSize: 20,fontWeight: FontWeight.bold),),
            Text(
              MyDateUtil.getLastMessageTime(context: context, time: widget.user.createdAt,showYear: true),
              style: const TextStyle(color: Colors.black87, fontSize: 20,),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: mq.width * .08),
          child: Column(
            children: [
              SizedBox(height: mq.height * .03, width: mq.height),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(mq.height * .1),
                    child: CachedNetworkImage(
                      height: mq.height * .2,
                      fit: BoxFit.cover,
                      width: mq.height * .2,
                      // color: Colors.yellow,
                      imageUrl: widget.user.image,
                      // progressIndicatorBuilder: (context, url, downloadProgress) =>
                      //     CircularProgressIndicator(value: downloadProgress.progress),
                      errorWidget: (context, url, error) =>
                      const CircleAvatar(
                        child: Icon(CupertinoIcons.person),
                      ),
                    ),
                  ),
              SizedBox(height: mq.height * .03),
              Text(
                widget.user.email,
                style: const TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              // name
              SizedBox(height: mq.height * .02),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("About : ", style: const TextStyle(color: Colors.black87, fontSize: 20,fontWeight: FontWeight.bold),),
                  Text(
                    widget.user.about,
                    style: const TextStyle(color: Colors.black87, fontSize: 20,),
                  ),
                ],
              ),
            ],
          ),
        ),

      ),
    );
  }
}
