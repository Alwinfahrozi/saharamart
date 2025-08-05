import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TestFirebasePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test Firebase')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Firebase Status: ${FirebaseAuth.instance.currentUser?.email ?? "Not signed in"}'),
            ElevatedButton(
              onPressed: () async {
                try {
                  await FirebaseAuth.instance.createUserWithEmailAndPassword(
                    email: 'test@example.com',
                    password: 'password123',
                  );
                  print('Firebase working!');
                } catch (e) {
                  print('Firebase error: $e');
                }
              },
              child: Text('Test Firebase'),
            ),
          ],
        ),
      ),
    );
  }
}