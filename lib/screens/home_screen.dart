import 'dart:developer';

import 'package:chitchat/api/apis.dart';
import 'package:chitchat/helper/dialogs.dart';
import 'package:chitchat/models/chat_user.dart';
import 'package:chitchat/screens/auth/login_screen.dart';
import 'package:chitchat/screens/profile_screen.dart';
import 'package:chitchat/widgets/chat_user_card.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ChatUser> _list = [];
  final List<ChatUser> _searchList = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    APIs.getSelfInfo();
    APIs.updateActiveStatus(true);
    SystemChannels.lifecycle.setMessageHandler((message){
      log('Message: $message');
      if(APIs.createUser()!=null) {
        if (message.toString().contains('resume')) {
          APIs.updateActiveStatus(true);
        }
        if (message.toString().contains('pause')) {
          APIs.updateActiveStatus(false);
        }
      }
      return Future.value(message);
    });
  }

  @override
  Widget build(BuildContext context) {
    //initializing media query (for getting device screen size)
    mq = MediaQuery.sizeOf(context);

    return GestureDetector(
      onTap: ()=>FocusScope.of(context).unfocus(),
      child: WillPopScope(
        onWillPop: (){
          if(_isSearching){
            setState(() {
              _isSearching =!_isSearching;
            });
            return Future.value(false);
          }
          else{
            return Future.value(true);
          }
          return Future.value(false);
        },
        child: Scaffold(
          appBar: AppBar(
            leading: Icon(CupertinoIcons.home),
            title: _isSearching
                ? TextField(
              decoration:const InputDecoration(
                border: InputBorder.none,
                hintText: 'Search',
              ),
              autofocus: true,
              style: TextStyle(fontSize: 16, letterSpacing: 1),
              onChanged: (val){
                //search logic
                _searchList.clear();
                for(var i in _list)
                {
                  if(i.name.toLowerCase().contains(val.toLowerCase()) || i.email.toLowerCase().contains(val.toLowerCase())){
                    _searchList.add(i);
                  }
                  setState(() {
                    _searchList;
                  });
                }
              },
            )
                :const Text("Chit Chat"),
            actions: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                  });
                },
                icon: Icon(
                  _isSearching ? CupertinoIcons.clear_circled_solid : Icons.search,
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ProfileScreen(user: APIs.me)),
                  );
                },
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
          floatingActionButton: Padding(
            padding: const EdgeInsets.only(bottom: 12.0, right: 2.0),
            child: FloatingActionButton(
              onPressed: (){
                _addChatUserDialog();
              },
              child: Icon(Icons.person_add_alt_1_rounded),
            ),
          ),
          body: StreamBuilder(
            stream: APIs.getMyUsersId(),
            builder: (context, snapshot){
              switch (snapshot.connectionState) {
                case ConnectionState.waiting:
                case ConnectionState.none:
                  return const Center(child: CircularProgressIndicator());

              //if some or all data is loaded then show it
                case ConnectionState.active:
                case ConnectionState.done:
                  return StreamBuilder(
                    stream: APIs.getAllUsers(
                        snapshot.data?.docs.map((e)=>e.id).toList()?? []),
                    builder: (context, snapshot) {
                      switch (snapshot.connectionState) {
                        case ConnectionState.waiting:
                        case ConnectionState.none:
                          // return const Center(child: CircularProgressIndicator());

                      //if some or all data is loaded then show it
                        case ConnectionState.active:
                        case ConnectionState.done:
                          final data = snapshot.data?.docs;
                          _list =
                              data?.map((e) => ChatUser.fromJson(e.data())).toList() ?? [];

                          if (_list.isNotEmpty) {
                            return ListView.builder(
                              itemCount:_isSearching?_searchList.length :_list.length,
                              padding: EdgeInsets.only(top: 6.0),
                              physics: BouncingScrollPhysics(),
                              itemBuilder: (context, index) {
                                // return const ChatUserCard();
                                return ChatUserCard(user:_isSearching? _searchList[index] :_list[index]);
                              },
                            );
                          } else {
                            return Center(
                              child: Text(
                                "No Connections found ",
                                style: TextStyle(
                                  fontSize: 30.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }
                      }
                    },
                  );
              }
            },),
        ),
      ),
    );
  }

  void _addChatUserDialog() {
    String email = '';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(20),
        ),
        title: Row(
          children: [
            // Icon(Icons.person_add_alt_1_rounded, color: Colors.blue, size: 28),
            Text('Add a friend!'),
          ],
        ),
        content: TextFormField(

          maxLines: null,
          onChanged: (value) => email = value,
          decoration: InputDecoration(
            hintText: 'Email id',
            prefixIcon: Icon(Icons.email,color: Colors.blue,),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
        actions: [
          MaterialButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child:const Text(
              'Cancel',
              style: TextStyle(color: Colors.blue, fontSize: 16),
            ),
          ),
          MaterialButton(
            onPressed: () async {
              Navigator.pop(context);
              if(email.isNotEmpty)
                await APIs.addChatUser(email).then((value){
                  if(!value){
                    Dialogs.showSnackbar(context, 'User dos not exist');
                  }
                });
            },
            child:const Text(
              'Add',
              style: TextStyle(color: Colors.blue, fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

}
