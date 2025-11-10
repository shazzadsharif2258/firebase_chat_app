import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_apps/widgets/image_upload.dart';
import 'package:firebase_apps/widgets/user_image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';

final _firbase = FirebaseAuth.instance;

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formkey = GlobalKey<FormState>();
  var _isLogin = true;
  var email = TextEditingController();
  var pass = TextEditingController();
  var isAuthenticating = false;
  var username = TextEditingController();

  File? _selecteImage;

  void _submit() async {
    final isValid = _formkey.currentState!.validate();
    if (!isValid || !_isLogin && _selecteImage == null) {
      return;
    }

    _formkey.currentState!.save();
    try {
      setState(() {
        isAuthenticating = true;
      });
      if (_isLogin) {
        final userC = await _firbase
            .signInWithEmailAndPassword(
              email: email.text.toString(),
              password: pass.text.toString(),
            );
        print(userC);
      } else {
        final userCred = await _firbase
            .createUserWithEmailAndPassword(
              email: email.text.toString(),
              password: pass.text.toString(),
            );

        if (!_isLogin) {
          if (_selecteImage != null) {
            final imageUrl = await ImageUpload()
                .uploadImagenew(_selecteImage!);
            if (imageUrl != null) {
              await userCred.user!.updatePhotoURL(imageUrl);
              //firestore
              FirebaseFirestore.instance
                  .collection('users')
                  .doc(userCred.user!.uid)
                  .set({
                    'username': username.text,
                    'email': email.text,
                    'image_url': imageUrl,
                  });
            } else {
              print('Image upload failed');
            }
          }
        }
      }
    } on FirebaseAuthException catch (error) {
      if (error.code == 'email=already-in-use') {}
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message ?? 'Authentication Failed',
          ),
        ),
      );
      setState(() {
        isAuthenticating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(
        context,
      ).colorScheme.primary,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: EdgeInsets.only(
                  top: 30,
                  bottom: 40,
                  left: 20,
                  right: 20,
                ),
                width: 200,
                child: Image.asset(
                  'assets/images/chat.png',
                ),
              ),
              Card(
                margin: EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Form(
                      key: _formkey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!_isLogin)
                            UserImagePicker(
                              onPickImage: (pickedImage) {
                                _selecteImage = pickedImage;
                              },
                            ),
                          TextFormField(
                            controller: email,
                            decoration: InputDecoration(
                              labelText: 'Email Adress',
                            ),
                            keyboardType:
                                TextInputType.emailAddress,
                            autocorrect: false,
                            textCapitalization:
                                TextCapitalization.none,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty ||
                                  !value.contains('@')) {
                                return 'Please Enter a valid email address';
                              }
                              return null;
                            },
                            onSaved: (value) {
                              // email = value.to;
                            },
                          ),
                          if (!_isLogin)
                            TextFormField(
                              controller: username,
                              decoration: InputDecoration(
                                labelText: 'Username',
                              ),
                              enableSuggestions: false,
                              validator: (value) {
                                if (value == null ||
                                    value.trim().isEmpty ||
                                    value.trim().length <
                                        4) {
                                  return 'Please enter at least 4 character long';
                                }
                                return null;
                              },
                              onSaved: (value) {},
                            ),
                          TextFormField(
                            controller: pass,
                            decoration: InputDecoration(
                              labelText: 'Password',
                            ),

                            autocorrect: false,
                            obscureText: true,
                            validator: (value) {
                              if (value == null ||
                                  value.trim().length < 6) {
                                return 'Enter 6 digit';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 12),
                          if (isAuthenticating)
                            CircularProgressIndicator(),
                          if (!isAuthenticating)
                            ElevatedButton(
                              onPressed: _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    Theme.of(context)
                                        .colorScheme
                                        .primaryContainer,
                              ),
                              child: Text(
                                _isLogin
                                    ? 'Login'
                                    : 'Sign Up',
                              ),
                            ),
                          if (!isAuthenticating)
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isLogin = !_isLogin;
                                });
                              },
                              child: Text(
                                _isLogin
                                    ? 'Create an account'
                                    : 'I already have and account. Login',
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
