import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../screens/home.dart';

class Newpage extends StatefulWidget {
  @override
  final String name;
  Newpage({required this.name});
  State<Newpage> createState() => _NewpageState();
}

class _NewpageState extends State<Newpage> {
  final TextEditingController _namecontroller = TextEditingController();
  final TextEditingController _phonecontroller = TextEditingController();
  late CollectionReference<Map<String, dynamic>> collection;

  @override
  void initState() {
    collection = FirebaseFirestore.instance.collection('users');
    super.initState();
  }

  Future<void> savedata() async {
    final userData = {
      'name': _namecontroller.text,
      'phone': _phonecontroller.text
    };

    try {
      await collection.add(userData);
      print('added');
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => HomePage()));
    } catch (e) {
      print("failed to add");
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(
              children: [
                Text(
                  "WELCOME BACK !",
                  style: TextStyle(
                      color: Colors.purple,
                      fontSize: 30,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 30,
                ),
                Text(
                  widget.name,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 20,
                ),
                TextField(
                  controller: _namecontroller,
                  style: TextStyle(color: Colors.white, fontSize: 15),
                  decoration: InputDecoration(
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white)),
                      labelText: "Name",
                      labelStyle: TextStyle(color: Colors.white, fontSize: 15)),
                ),
                SizedBox(
                  height: 20,
                ),
                TextField(
                  controller: _phonecontroller,
                  style: TextStyle(color: Colors.white, fontSize: 15),
                  decoration: InputDecoration(
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.white)),
                      labelText: "Phone",
                      labelStyle: TextStyle(color: Colors.white, fontSize: 15)),
                ),
                SizedBox(
                  height: 20,
                ),
                ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        minimumSize: Size(200, 40)),
                    onPressed: () async {
                      await savedata();
                      _namecontroller.clear();
                      _phonecontroller.clear();
                    },
                    child: Text(
                      "Save",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ))
              ],
            ),
          ),
        ),
      ),
    );
  }
}
