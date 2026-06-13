//create ui widgets
//import the material design package
import 'package:flutter/material.dart';
// entry point in appllication
void main() {
  //to run the application using class name
  runApp(const MyApp());
}

//to call the widget AS stateless
class MyApp extends StatelessWidget {
  const MyApp({super.key});
// to create the button UI
/* @override
  Widget build(BuildContext context) {
    // create the button on material app
    return MaterialApp(
      home: Scaffold(
        body: Center(
        child: ElevatedButton(

              onPressed:(){




                print("click me");

          },
            child: const Text("Click")),
        ),

      ),

    );
  }*/

//create login button top of UI
/*    body: SafeArea(
          child: Column(
            children: [
              SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  print("Login Button Clicked");
                },
                child: const Text("Login"),
              ),
            ],
          ),
        ),
      ),
    );
}*/
//create input text field for getting input for user
//to create input text field for "Enter Your name"
/*@override
  Widget build(BuildContext context) {
    // TODO: implement build
    return MaterialApp(
     home: Scaffold(
       body: Padding(
         padding: const EdgeInsets.all(50),
         child: TextField(
           decoration: InputDecoration(
             labelText: 'Enter your name',
             border: OutlineInputBorder(),
           ),
         ),
     ),
     ),
    );
    }*/

/*@override
  Widget build(BuildContext context) {
    // TODO: implement build
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('This is my first flutter application'),
        ),
      ),
    );
  }*/
//create list in flutter

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return MaterialApp(
      home: Scaffold(
        body: ListView(
          children:const [
            ListTile(title: Text('Abhinandan')),
            ListTile(title: Text('Harsh')),
            ListTile(title: Text('Khalid')),
            ListTile(title: Text('Zaid')),
          ],
        ),
      ),
    );
  }
  //create diet planner app
}


