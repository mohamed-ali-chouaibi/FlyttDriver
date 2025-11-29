import 'package:flutter/material.dart';
import '../utils/app_localizations.dart';
import '../utils/theme_provider.dart';
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}
class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  List<OnboardingPage> _getPages(BuildContext context) {
    return [
      OnboardingPage(image: 'assets/images/car1.png'),
      OnboardingPage(image: 'assets/images/car2.png'),
      OnboardingPage(image: 'assets/images/car3.png'),
    ];
  }
  void _navigateToSignup() {
    Navigator.pushNamed(context, '/signup');
  }
  void _onContinue() {
    if (_currentPage < _getPages(context).length - 1) {
      _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
    } else {
      _navigateToSignup();
    }
  }
  @override
  Widget build(BuildContext context) {
    final pages = _getPages(context);
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: RydyColors.darkBg,
      body: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: PageView.builder(
              controller: _pageController,
              itemCount: pages.length,
              onPageChanged: (int page) {
                setState(() {
                  _currentPage = page;
                });
              },
              itemBuilder: (context, index) {
                final page = pages[index];
                final String? title = index == 0
                    ? 'Turn Your Parked Vehicle into Profit'
                    : index == 1
                        ? "You're in Control"
                        : index == 2
                            ? 'Rent with Confidence'
                            : null;
                final String? subtitle = index == 0
                    ? 'List your car, scooter, or bike. Set your price. Start earning.'
                    : index == 1
                        ? 'Block out your unavailable dates. The rest is pure income.'
                        : index == 2
                            ? 'Every rental includes insurance and driver verification.'
                            : null;
                return Container(
                  width: double.infinity,
                  height: size.height,
                  child: Stack(
                    children: [
                      Positioned(
                        top: size.height * 0.10,
                        left: 0,
                        right: 0,
                        child: SizedBox(
                          height: size.height * 0.32,
                          child: Image.asset(
                            page.image,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: double.infinity,
                          height: size.height * 0.30,
                          decoration: const BoxDecoration(
                            color: RydyColors.darkBg,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(32),
                              topRight: Radius.circular(32),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 36, 28, 32),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Text(
                                  title!,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: RydyColors.textColor,
                                    height: 1.2,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                if (subtitle != null) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    subtitle,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                      color: RydyColors.textColor.withOpacity(0.85),
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeInOut,
                                    decoration: BoxDecoration(
                                      color: RydyColors.cardBg,
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    child: ElevatedButton(
                                      onPressed: _onContinue,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(28),
                                        ),
                                        disabledBackgroundColor: Colors.transparent,
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            _currentPage == pages.length - 1 ? 'Continue' : 'Next',
                                            style: const TextStyle(
                                              color: RydyColors.textColor,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 18,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          const Icon(Icons.arrow_forward, color: RydyColors.textColor, size: 22),
                                        ],
                                      ),
                                    ),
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
              },
            ),
          ),
        ],
      ),
    );
  }
}
class OnboardingPage {
  final String image;
  OnboardingPage({required this.image});
} 