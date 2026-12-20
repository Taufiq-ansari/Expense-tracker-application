import 'package:expenses_manager/main.dart';
import 'package:flutter/material.dart';
import 'dart:async';

class APPSpendlySplash extends StatefulWidget {
  const APPSpendlySplash({super.key});

  @override
  State<APPSpendlySplash> createState() => _APPSpendlySplashState();
}

class _APPSpendlySplashState extends State<APPSpendlySplash>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const AuthGate()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 15, 41, 25),
      body: SafeArea(
        child: Stack(
          children: [
            // Background glow top-right
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 260,
                height: 260,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x202ECC71), Colors.transparent],
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: 60,
              left: -60,
              child: Container(
                width: 200,
                height: 200,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0x1827AE60), Colors.transparent],
                  ),
                ),
              ),
            ),

            // Main content
            Center(
              child: FadeTransition(
                opacity: _fadeIn,
                child: SlideTransition(
                  position: _slideUp,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Tag pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x154ADE80),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0x404ADE80),
                              width: 0.5,
                            ),
                          ),
                          child: const Text(
                            'BUDGET MANAGEMENT',
                            style: TextStyle(
                              color: Color(0xFF4ADE80),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 2.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Logo box
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF1A3D22), Color(0xFF0D2418)],
                            ),
                            border: Border.all(
                              color: const Color(0x402ECC71),
                              width: 1,
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.account_balance_wallet_outlined,
                              color: Color(0xFF4ADE80),
                              size: 32,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // App name
                        const Text(
                          'Spendly',
                          style: TextStyle(
                            color: Color(0xFFF0FAF4),
                            fontSize: 42,
                            fontWeight: FontWeight.w300,
                            letterSpacing: -1,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Tagline
                        const Text(
                          'Your money, clearly.',
                          style: TextStyle(
                            color: Color(0x994ADE80),
                            fontSize: 13,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // Stat chips
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _StatChip(
                              amount: '₹100000',
                              label: 'Monthly budget',
                            ),
                            const SizedBox(width: 12),
                            _StatChip(amount: '100%', label: 'Spent'),
                          ],
                        ),
                        const SizedBox(height: 36),

                        // Slim loading bar
                        // ClipRRect(
                        //   borderRadius: BorderRadius.circular(2),
                        //   child: const LinearProgressIndicator(
                        //     backgroundColor: Color(0x801E3A26),
                        //     valueColor: AlwaysStoppedAnimation<Color>(
                        //       Color(0xFF4ADE80),
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Version bottom label
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'SPENDLY · V1.0',
                  style: TextStyle(
                    color: const Color(0xFF1E3A26),
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w400,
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

class _StatChip extends StatelessWidget {
  final String amount;
  final String label;

  const _StatChip({required this.amount, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x901A3D22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x202ECC71), width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            amount,
            style: const TextStyle(
              color: Color(0xFF4ADE80),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Color(0x604ADE80),
              fontSize: 10,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
