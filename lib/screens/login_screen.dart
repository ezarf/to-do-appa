import 'dart:ui';
import 'package:flutter/material.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _buttonController;
  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();

    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
      lowerBound: 0.0,
      upperBound: 1.05,
    )..repeat(reverse: true);

    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _buttonController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // 🌌 Background gradient + moving circles
          _buildAnimatedBackground(size),

          // 🌟 Main content
          FadeTransition(
            opacity: CurvedAnimation(
              parent: _fadeController,
              curve: Curves.easeInOut,
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
                child: Column(
                  children: [
                    // 🌠 Animated glowing icon header
                    AnimatedBuilder(
                      animation: _iconController,
                      builder: (context, child) {
                        double glow =
                            8 + 8 * (0.5 + 0.5 * _iconController.value);
                        return Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amberAccent.withOpacity(0.7),
                                blurRadius: glow,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.task_alt_rounded,
                            color: Colors.amberAccent,
                            size: 100,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // ✨ Title text
                    TweenAnimationBuilder(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 1200),
                      builder: (context, value, child) => Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, (1 - value) * 20),
                          child: child,
                        ),
                      ),
                      child: const Text(
                        "Welcome Back ✨",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    const Text(
                      "Akses catatanmu kapan pun dan di mana pun",
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 40),

                    // 🔮 Glassmorphic form container
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeInOut,
                      width: size.width * 0.9,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(35),
                        color: Colors.white.withOpacity(0.1),
                        border: Border.all(color: Colors.white24, width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.08),
                            blurRadius: 25,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildTextField(
                            hint: "Username",
                            icon: Icons.person_outline_rounded,
                            delay: 300,
                          ),
                          const SizedBox(height: 20),
                          _buildTextField(
                            hint: "Password",
                            icon: Icons.lock_outline_rounded,
                            isPassword: true,
                            delay: 500,
                          ),
                          const SizedBox(height: 35),

                          // 🟡 Animated glowing login button
                          ScaleTransition(
                            scale: Tween(begin: 0.98, end: 1.02)
                                .animate(CurvedAnimation(
                              parent: _buttonController,
                              curve: Curves.easeInOut,
                            )),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.of(context).pushReplacement(
                                  PageRouteBuilder(
                                    transitionDuration:
                                        const Duration(milliseconds: 800),
                                    pageBuilder: (context, anim1, anim2) =>
                                        FadeTransition(
                                      opacity: anim1,
                                      child: const HomeScreen(),
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                height: 55,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFD700),
                                      Color(0xFFF7E47E),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.amber.withOpacity(0.5),
                                      blurRadius: 15,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text(
                                    "Masuk Sekarang",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Forgot password link
                          FadeTransition(
                            opacity: CurvedAnimation(
                                parent: _fadeController, curve: Curves.easeIn),
                            child: TextButton(
                              onPressed: () {},
                              child: const Text(
                                "Lupa password?",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 15),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🌈 Animated background with blurred circles
  Widget _buildAnimatedBackground(Size size) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0F2027),
                Color(0xFF203A43),
                Color(0xFF2C5364),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(seconds: 6),
          curve: Curves.easeInOut,
          top: 100,
          left: 50,
          child: _buildBlurCircle(180, Colors.amberAccent.withOpacity(0.3)),
        ),
        AnimatedPositioned(
          duration: const Duration(seconds: 7),
          curve: Curves.easeInOut,
          bottom: -80,
          right: -50,
          child: _buildBlurCircle(250, Colors.blueAccent.withOpacity(0.25)),
        ),
      ],
    );
  }

  Widget _buildBlurCircle(double size, Color color) {
    return AnimatedContainer(
      duration: const Duration(seconds: 3),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }

  // ✨ Fancy input field with delay animation
  Widget _buildTextField({
    required String hint,
    required IconData icon,
    bool isPassword = false,
    int delay = 0,
  }) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 800 + delay),
      builder: (context, value, child) => Transform.translate(
        offset: Offset(0, 30 * (1 - value)),
        child: Opacity(opacity: value, child: child),
      ),
      child: TextField(
        obscureText: isPassword,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.white70),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white54),
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Colors.amberAccent, width: 1),
          ),
        ),
      ),
    );
  }
}
