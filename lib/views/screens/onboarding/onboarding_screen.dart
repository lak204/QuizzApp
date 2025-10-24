import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/view_models/onboarding/onboarding_viewmodel.dart';
import 'package:simple_quiz_app/views/screens/onboarding/onboarding_page.dart';

/// Onboarding screen with page view for introducing app features
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Page View
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  children: const [
                    OnboardingPage(
                      title: 'Welcome to QuizMaster',
                      description: 'Create, share, and take quizzes with ease. Perfect for students, teachers, and anyone who loves learning.',
                      imagePath: 'assets/images/onboarding_1.png',
                      isLastPage: false,
                    ),
                    OnboardingPage(
                      title: 'Create Amazing Quizzes',
                      description: 'Build custom quizzes with multiple question types, import from Excel, and organize by categories.',
                      imagePath: 'assets/images/onboarding_2.png',
                      isLastPage: false,
                    ),
                    OnboardingPage(
                      title: 'Track Your Progress',
                      description: 'Monitor your learning journey with detailed analytics, scores, and achievement tracking.',
                      imagePath: 'assets/images/onboarding_3.png',
                      isLastPage: false,
                    ),
                    OnboardingPage(
                      title: 'Ready to Start?',
                      description: 'Join thousands of learners and start creating your first quiz today!',
                      imagePath: 'assets/images/onboarding_4.png',
                      isLastPage: true,
                    ),
                  ],
                ),
              ),
              
              // Bottom Section
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // Page Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        4,
                        (index) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? Theme.of(context).primaryColor
                                : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Navigation Buttons
                    Row(
                      children: [
                        // Skip Button (only show on first 3 pages)
                        if (_currentPage < 3)
                          Expanded(
                            child: TextButton(
                              onPressed: () {
                                context.read<OnboardingViewModel>().completeOnboarding();
                                Navigator.pushReplacementNamed(context, '/login');
                              },
                              child: const Text('Skip'),
                            ),
                          ),
                        
                        if (_currentPage < 3) const SizedBox(width: 16),
                        
                        // Next/Get Started Button
                        Expanded(
                          flex: _currentPage < 3 ? 2 : 1,
                          child: ElevatedButton(
                            onPressed: () {
                              if (_currentPage < 3) {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              } else {
                                // Last page - navigate to login
                                context.read<OnboardingViewModel>().completeOnboarding();
                                Navigator.pushReplacementNamed(context, '/login');
                              }
                            },
                            child: Text(_currentPage < 3 ? 'Next' : 'Get Started'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }
}
