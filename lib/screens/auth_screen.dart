import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  final AuthService authService;

  const AuthScreen({super.key, required this.authService});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _isLogin = true;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _error = null;
      _isLoading = true;
    });

    try {
      if (_isLogin) {
        await widget.authService.signIn(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
        );
      } else {
        await widget.authService.signUp(
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text.trim(),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Помилка: $e';
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    const chive = Color(0xFF4A5335);
    const blush = Color(0xFFF8CDC7);
    const softBlush = Color(0xFFF9E7E3);
    const card = Color(0xFFFFFBFA);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              blush,
              Color(0xFFF6D8D3),
              softBlush,
            ],
          ),
        ),
        child: Stack(
          children: [
            const _LeafBackground(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 20,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Column(
                      children: [
                        _TopHero(isLogin: _isLogin),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                          decoration: BoxDecoration(
                            color: card.withOpacity(0.93),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.85),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: chive.withOpacity(0.10),
                                blurRadius: 24,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isLogin ? 'З поверненням 🌿' : 'Створити акаунт 🌱',
                                style: const TextStyle(
                                  color: chive,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _isLogin
                                    ? 'Увійди, щоб переглядати свої рослини, вологість і догляд.'
                                    : 'Зареєструйся, щоб зберігати рослини та користуватися довідником.',
                                style: TextStyle(
                                  color: chive.withOpacity(0.75),
                                  fontSize: 15,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 22),

                              _StyledField(
                                controller: _emailCtrl,
                                hintText: 'Email',
                                icon: Icons.mail_outline,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 12),
                              _StyledField(
                                controller: _passwordCtrl,
                                hintText: 'Пароль',
                                icon: Icons.lock_outline,
                                obscureText: true,
                              ),

                              if (_error != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEFEF),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFFE8B4B4),
                                    ),
                                  ),
                                  child: Text(
                                    _error!,
                                    style: const TextStyle(
                                      color: Color(0xFFB23B3B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 18),

                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: chive,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        chive.withOpacity(0.65),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          _isLogin ? 'Увійти' : 'Зареєструватися',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              Center(
                                child: TextButton(
                                  onPressed: _isLoading ? null : _toggleMode,
                                  style: TextButton.styleFrom(
                                    foregroundColor: chive,
                                  ),
                                  child: RichText(
                                    textAlign: TextAlign.center,
                                    text: TextSpan(
                                      style: TextStyle(
                                        color: chive.withOpacity(0.78),
                                        fontSize: 14,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: _isLogin
                                              ? 'Немає акаунта? '
                                              : 'Вже є акаунт? ',
                                        ),
                                        const TextSpan(
                                          text: 'Зареєструватися',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: chive,
                                          ),
                                        ),
                                      ],
                                    ),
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
            ),
          ],
        ),
      ),
    );
  }
}

class _TopHero extends StatelessWidget {
  final bool isLogin;

  const _TopHero({required this.isLogin});

  @override
  Widget build(BuildContext context) {
    const chive = Color(0xFF4A5335);

    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        color: chive,
        boxShadow: [
          BoxShadow(
            color: chive.withOpacity(0.18),
            blurRadius: 26,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -18,
            left: -10,
            child: _LeafBlob(
              width: 170,
              height: 140,
              color: Colors.white.withOpacity(0.10),
            ),
          ),
          Positioned(
            top: 14,
            right: -24,
            child: _LeafBlob(
              width: 210,
              height: 160,
              color: Colors.black.withOpacity(0.10),
            ),
          ),
          Positioned(
            bottom: 10,
            right: 10,
            child: _LeafBlob(
              width: 150,
              height: 92,
              color: Colors.white.withOpacity(0.07),
            ),
          ),
          Positioned(
            bottom: -8,
            left: 70,
            child: _LeafBlob(
              width: 180,
              height: 72,
              color: Colors.black.withOpacity(0.07),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.eco_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const Spacer(),
                Text(
                  isLogin ? 'PlantPal' : 'PlantPal',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 33,
                    fontWeight: FontWeight.w700,
                    height: 1.03,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  isLogin
                      ? 'Доглядай за рослинами, стеж за вологістю та зберігай важливі записи в одному місці.'
                      : 'Створи профіль і керуй своєю зеленою колекцією з красивим і зручним інтерфейсом.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.86),
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StyledField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;

  const _StyledField({
    required this.controller,
    required this.hintText,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  State<_StyledField> createState() => _StyledFieldState();
}

class _StyledFieldState extends State<_StyledField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    const chive = Color(0xFF4A5335);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F0ED),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: chive.withOpacity(0.08),
        ),
      ),
      child: TextField(
        controller: widget.controller,
        obscureText: _obscure,
        keyboardType: widget.keyboardType,
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            color: chive.withOpacity(0.48),
          ),
          prefixIcon: Icon(
            widget.icon,
            color: chive.withOpacity(0.75),
          ),
          suffixIcon: widget.obscureText
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      _obscure = !_obscure;
                    });
                  },
                  icon: Icon(
                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: chive.withOpacity(0.72),
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 17,
          ),
        ),
      ),
    );
  }
}

class _LeafBackground extends StatelessWidget {
  const _LeafBackground();

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF4A5335);

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -60,
            child: Transform.rotate(
              angle: 0.35,
              child: _BigLeaf(
                width: 260,
                height: 420,
                color: green.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -70,
            child: Transform.rotate(
              angle: -0.4,
              child: _BigLeaf(
                width: 240,
                height: 380,
                color: green.withOpacity(0.07),
              ),
            ),
          ),
          Positioned(
            top: 120,
            left: -40,
            child: Transform.rotate(
              angle: -0.1,
              child: _BigLeaf(
                width: 160,
                height: 260,
                color: green.withOpacity(0.05),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BigLeaf extends StatelessWidget {
  final double width;
  final double height;
  final Color color;

  const _BigLeaf({
    required this.width,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(width * 0.55),
          topRight: Radius.circular(width * 0.12),
          bottomLeft: Radius.circular(width * 0.12),
          bottomRight: Radius.circular(width * 0.55),
        ),
      ),
    );
  }
}

class _LeafBlob extends StatelessWidget {
  final double width;
  final double height;
  final Color color;

  const _LeafBlob({
    required this.width,
    required this.height,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }
}