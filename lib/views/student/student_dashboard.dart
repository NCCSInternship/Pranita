import 'dart:ui';
import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import 'available_exams_page.dart';
import 'my_results_page.dart';
import 'subjects_page.dart';
import 'shared_question_bank_page.dart';

class StudentDashboard extends StatelessWidget {
  final UserModel user;

  const StudentDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F0FF), // Soft Lavender background
      body: Stack(
        children: [
          // Background soft blurs for a modern look
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFD1C4E9).withValues(alpha: 0.5),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE1BEE7).withValues(alpha: 0.4),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildModernHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Available Categories',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF4A148C),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _buildActionGrid(context),
                        const SizedBox(height: 32),
                        _buildNeumorphicPromoCard(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, ${user.name}',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF311B92),
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Have a good dayyy !",
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF4527A0).withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white, width: 1),
            ),
            child: const Icon(Icons.person_outline_rounded, color: Color(0xFF673AB7), size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      childAspectRatio: 1.0,
      children: [
        _buildStyleCard(
          context, 'Active Exams', '5 Pending', 
          const Color(0xFF673AB7), Icons.rocket_launch_rounded,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => AvailableExamsPage(user: user)))
        ),
        _buildStyleCard(
          context, 'Question Bank', 'Practice', 
          const Color(0xFF9C27B0), Icons.menu_book_rounded,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => SharedQuestionBankPage(user: user)))
        ),
        _buildStyleCard(
          context, 'My Results', 'Scores', 
          const Color(0xFF3F51B5), Icons.emoji_events_rounded,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyResultsPage()))
        ),
        _buildStyleCard(
          context, 'Exercise', 'Practice',
          const Color(0xFF7E57C2), Icons.grid_view_rounded,
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SubjectsPage()))
        ),
      ],
    );
  }

  Widget _buildStyleCard(BuildContext context, String title, String subtitle, Color color, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white, width: 1),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: color, size: 26),
                  ),
                  const Spacer(),
                  Text(
                    title, 
                    style: const TextStyle(
                      fontSize: 16, 
                      fontWeight: FontWeight.w800, 
                      color: Color(0xFF311B92),
                      letterSpacing: -0.5,
                    )
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle, 
                    style: TextStyle(
                      fontSize: 12, 
                      color: color.withValues(alpha: 0.7), 
                      fontWeight: FontWeight.w700
                    )
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNeumorphicPromoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7E57C2), Color(0xFF5E35B1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5E35B1).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome, color: Colors.white70, size: 32),
          SizedBox(height: 20),
          Text(
            ':)',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Boost your preparation with exercises and question banks starting today!',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
