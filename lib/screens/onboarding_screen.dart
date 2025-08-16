import 'package:energy_monitoring_app/modeles/onboarding_model.dart';
import 'package:energy_monitoring_app/screens/login_screen.dart';
import 'package:energy_monitoring_app/widgets/auth.dart';
import 'package:energy_monitoring_app/widgets/onboarding_builder.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<OnboardingModel> onboardingData = [
    OnboardingModel(
      title: "Smart Energy Choices for a Better Planet",
      description:
          "Your choices have power. Save energy, inspire change, and build a brighter, greener tomorrow.",
      image: 'assets/images/1b.jpg',
    ),
    OnboardingModel(
      title: "Small Changes, Big Energy Savings",
      description:
          "It only takes a few smart moves to make a world of difference. Save energy, save money, and spark real change!",
      image: 'assets/images/technology.jpg',
    ),
    OnboardingModel(
      title: "Reduce, Save, and Shine: Your Energy Guide",
      description:
          "Cut the waste, boost your savings, and light the way to a sustainable future — one smart choice at a time.",
      image: 'assets/images/3b.jpg',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    bool? isOnboardingShown = prefs.getBool('isOnboardingShown') ?? false;

    if (isOnboardingShown) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  void _nextPage() async {
    if (_currentPage < onboardingData.length - 1) {
      _controller.nextPage(
          duration: const Duration(milliseconds: 200), curve: Curves.easeIn);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isOnboardingShown', true);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Auth()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: onboardingData.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) =>
                OnboardingBuilder(data: onboardingData[index]),
          ),
          Positioned(
            bottom: 30,
            right: 30,
            child: GestureDetector(
              onTap: _nextPage,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: 0,
                  end: (_currentPage + 1) / onboardingData.length,
                ),
                duration: const Duration(milliseconds: 500),
                builder: (context, value, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 65,
                        height: 65,
                        child: CircularProgressIndicator(
                          value: value,
                          strokeWidth: 3,
                          valueColor:
                             const AlwaysStoppedAnimation(Colors.greenAccent),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.greenAccent
                        ),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
