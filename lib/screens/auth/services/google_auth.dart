import 'package:chitchat/api/apis.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseServices{

  // final googleSignIn = GoogleSignIn();

  Future<bool> signInWithGoogle() async {
    try{
      final GoogleSignInAccount? googleSignInAccount = await APIs.googleSignIn.signIn();

      if(googleSignInAccount == null)
      {
        return false;
      }

      final GoogleSignInAuthentication googleSignInAuthentication = await googleSignInAccount.authentication;

      final AuthCredential authCredential = GoogleAuthProvider.credential(
        accessToken: googleSignInAuthentication.accessToken,
        idToken: googleSignInAuthentication.idToken,
      );

      await APIs.auth.signInWithCredential(authCredential);
      return true;
    } on FirebaseAuthException catch(e){
      print(e.toString());
      return false;
    }
  }


}