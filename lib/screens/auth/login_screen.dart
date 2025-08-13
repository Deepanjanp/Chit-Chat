import 'package:chitchat/api/apis.dart';
import 'package:chitchat/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:chitchat/screens/auth/services/google_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../main.dart';

final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  bool _isAnimate = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _googleSignIn.onCurrentUserChanged.listen((account){
      if(mounted){
        setState(() {});
      }
    });
    Future.delayed(const Duration(microseconds: 500),(){
      setState(() {
        _isAnimate = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("Welcome to Chit Chat"),
      ),
      body: Stack(
        children: [
          AnimatedPositioned(
            duration:const Duration(seconds: 1),
            top: mq.height * .15,
            width: mq.width * .5,
            left:_isAnimate? mq.width * .25:mq.width * .5,
            child: Image.asset('images/applogo.png'),
          ),
          Positioned(
            bottom: mq.height * .15,
            width: mq.width * .9,
            left: mq.width * .05,
            height: mq.height * .07,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightGreen.shade300,
                shape: StadiumBorder(),
                elevation: 1,
              ),
              // [[[ optimize this for best use ]]]
              onPressed: () async{
                bool result = await FirebaseServices().signInWithGoogle();
                if(result) {
                  if ((await APIs.userExists())) {
                    Navigator.pushReplacement(context,
                        MaterialPageRoute(builder: (_) => HomeScreen()));
                  }
                  else {
                    await APIs.createUser().then((value) {
                      Navigator.pushReplacement(
                          context, MaterialPageRoute(builder: (_) =>
                          HomeScreen()));
                    });
                  }
                }
              },
              icon: Image.asset('images/google.png',height: mq.height*.05,),
              label: RichText(
                text:const TextSpan(
                    style: TextStyle(color: Colors.black,fontSize: 19.0),
                    children: [TextSpan(text: 'Signin with '),TextSpan(text: 'Google',style: TextStyle(fontWeight: FontWeight.w500))]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
