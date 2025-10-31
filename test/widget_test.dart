import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:eco_steps/main.dart';
import 'package:eco_steps/controllers/app_controller.dart';
import 'package:eco_steps/services/tips_service.dart';

void main() {
  testWidgets('EcoSteps app loads correctly', (WidgetTester tester) async {
    // Initialize GetX for testing
    Get.testMode = true;
    
    // Create mock services
    final tipsService = TipsService();
    
    // Register controller
    Get.put(AppController(tipsService: tipsService));
    
    // Build our app and trigger a frame
    await tester.pumpWidget(const EcoStepsApp());
    
    // Wait for initialization
    await tester.pumpAndSettle();
    
    // Verify that the app loads (should show login screen initially)
    expect(find.text('Welcome to EcoSteps'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Login screen displays correctly', (WidgetTester tester) async {
    // Initialize GetX for testing
    Get.testMode = true;
    
    // Create mock services
    final tipsService = TipsService();
    
    // Register controller
    Get.put(AppController(tipsService: tipsService));
    
    // Build our app
    await tester.pumpWidget(const EcoStepsApp());
    await tester.pumpAndSettle();
    
    // Verify login screen elements
    expect(find.text('Welcome to EcoSteps'), findsOneWidget);
    expect(find.text('Track your eco-friendly activities'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2)); // Email and password fields
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Don\'t have an account?'), findsOneWidget);
  });

  testWidgets('Sign up navigation works', (WidgetTester tester) async {
    // Initialize GetX for testing
    Get.testMode = true;
    
    // Create mock services
    final tipsService = TipsService();
    
    // Register controller
    Get.put(AppController(tipsService: tipsService));
    
    // Build our app
    await tester.pumpWidget(const EcoStepsApp());
    await tester.pumpAndSettle();
    
    // Tap sign up button
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    
    // Verify sign up screen
    expect(find.text('Join EcoSteps'), findsOneWidget);
    expect(find.text('Start your eco-friendly journey today'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3)); // Name, email, password fields
    expect(find.text('Create Account'), findsOneWidget);
  });
}

