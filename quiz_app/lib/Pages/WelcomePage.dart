import 'package:flutter/material.dart';
import 'package:quiz_app/services/main_ui.dart';
import 'SigninPage.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return OrangeScaffold(
      title:"",
          child: Column(
              children: [
                const SizedBox(
                  height: 80,
                ),
                Text(
                  "Welcome To",
                  style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  ),
                   textAlign:TextAlign.center,
                ),
                 SizedBox(
                  height: 20,
                ),
                Text(
                  "QuizManic",
                  style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  ),
                   textAlign:TextAlign.center,
                ),
                SizedBox(
                  height: 60,
                ),
          
                ElevatedButton(
                  style:ElevatedButton.styleFrom(
                    backgroundColor:Colors.white,
                    foregroundColor: Colors.orange,
                    minimumSize: Size(200, 50),
                    shape:RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
          
                  ),
                  onPressed:(){
                    Navigator.push(context,MaterialPageRoute(builder:(context) =>const SigninPage()),
                    );
                  }, 
                  child: Text("Get Started"),
                  ),
              ],
            ),
          );
  }
} 