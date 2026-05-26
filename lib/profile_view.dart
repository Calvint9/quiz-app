import 'package:flutter/material.dart';
import 'package:quiz/bottom_nav_bar.dart';
import 'package:quiz/services/user_service.dart';

class ProfileView extends StatefulWidget {
  final UserService userService;
  const ProfileView({super.key, required this.userService});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _userController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSignUp = false;
  String? _authError;

  void _clearInputs() {
    _emailController.clear();
    _passwordController.clear();
    _userController.clear();
    setState(() {
      _authError = null;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _userController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Profile'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: StreamBuilder(
          stream: widget.userService.authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: Text('Loading'));
            }
            final user = snapshot.data;
            if (user != null) {
              return Center(
                child: Column(
                  children:[
                    Text(
                      'Welcome, ${user.displayName ?? "User"}!',
                    ),
                    Text('${user.email}'),
                    ElevatedButton(
                      onPressed: () async {
                        await widget.userService.signOut();
                        _clearInputs();
                      },
                      child: Text('Sign Out'),
                    ),
                  ],
                ),
              );
            }

            return Center(
              child: Card(
                  child: Column(
                    children: [
                      Text(
                        _isSignUp ? 'Create Account' : 'Sign In',
                        textAlign: TextAlign.center,
                      ),
                      if (_isSignUp)
                        TextField(
                          controller: _userController,
                          decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.person)),
                        ),
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email)),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      TextField(
                        controller: _passwordController,
                        decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock)),
                        obscureText: true,
                      ),
                      if (_authError != null)
                        Text(
                          _authError!,
                          style: const TextStyle(color: Colors.red, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () async {
                          try {
                            if (_isSignUp) {
                              await widget.userService.signUp(
                                _emailController.text,
                                _passwordController.text,
                                _userController.text,
                              );
                            } else {
                              await widget.userService.signIn(
                                _emailController.text,
                                _passwordController.text,
                              );
                            }
                            _clearInputs();
                          } catch (e) {
                            setState(() {
                              _authError = e.toString();
                            });
                          }
                        },
                        child: Text(_isSignUp ? 'Register Account' : 'Login')
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isSignUp = !_isSignUp;
                            _authError = null;
                          });
                        },
                        child: Text(_isSignUp ? 'Sign In' : 'Create an account')
                      ),
                    ],
                  ),
                )
            );
          },
        ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 4)
    );
  }
}