import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentStep = 0;
  int? _legFeeling;
  String? _terrainChoice;
  
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _resetSurvey() {
    setState(() {
      _currentStep = 0;
      _legFeeling = null;
      _terrainChoice = null;
    });
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  int _calculateDistance() {
    if (_legFeeling == null) return 30;
    
    // Generate random distance based on energy level ranges
    switch (_legFeeling!) {
      case 1: // Very Tired
        return 30;
      case 2: // A bit Tired
        return 40 + (DateTime.now().millisecondsSinceEpoch % 11); // 40-50 km
      case 3: // Okay
        return 50 + (DateTime.now().millisecondsSinceEpoch % 31); // 50-80 km
      case 4: // Good
        return 80 + (DateTime.now().millisecondsSinceEpoch % 21); // 80-100 km
      case 5: // Excellent
        return 100 + (DateTime.now().millisecondsSinceEpoch % 51); // 100-150 km
      default:
        return 30;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: isDark 
                    ? [primaryColor.withOpacity(0.8), primaryColor]
                    : [Colors.green, Colors.teal],
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.3),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.directions_bike,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _currentStep == 0 ? 'How are your legs?' : 
                    _currentStep == 1 ? 'Choose your terrain' : 'Your ride today',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            // Progress Indicator
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index <= _currentStep 
                        ? primaryColor 
                        : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                    ),
                  );
                }),
              ),
            ),
            
            // Survey Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildLegFeelingPage(),
                  _buildTerrainPage(),
                  _buildResultPage(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegFeelingPage() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final onSurfaceColor = Theme.of(context).colorScheme.onSurface;
    
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Card(
            elevation: 8,
            color: surfaceColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.favorite,
                    size: 50,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'How do your legs feel today?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Rate your energy level from 1 to 5',
                    style: TextStyle(
                      fontSize: 16,
                      color: onSurfaceColor.withOpacity(0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Rating buttons
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              childAspectRatio: 1.0,
              children: List.generate(5, (index) {
                int rating = index + 1;
                bool isSelected = _legFeeling == rating;
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _legFeeling = rating;
                    });
                    Future.delayed(const Duration(milliseconds: 200), () {
                      _nextStep();
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? primaryColor : surfaceColor,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isSelected ? primaryColor : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).shadowColor.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Image for leg feeling
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Theme.of(context).colorScheme.outline.withOpacity(0.3)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              _getLegFeelingImage(rating),
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                // Fallback to icon if image not found
                                return Icon(
                                  _getLegFeelingIcon(rating),
                                  size: 30,
                                  color: isSelected ? Colors.white : primaryColor,
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          rating.toString(),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : primaryColor,
                          ),
                        ),
                        Text(
                          _getLegFeelingLabel(rating),
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? Colors.white : onSurfaceColor.withOpacity(0.6),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerrainPage() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final surfaceColor = Theme.of(context).colorScheme.surface;
    final onSurfaceColor = Theme.of(context).colorScheme.onSurface;
    
    final terrains = [
      {'name': 'Flat Roads', 'icon': Icons.remove, 'description': 'Easy ride on flat terrain'},
      {'name': 'Mountain Pass', 'icon': Icons.terrain, 'description': 'Challenging mountain climbs'},
      {'name': 'Hilly Route', 'icon': Icons.landscape, 'description': 'Rolling hills adventure'},
    ];

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Card(
            elevation: 8,
            color: surfaceColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.map,
                    size: 50,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'What terrain do you feel like doing today?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Choose your preferred riding terrain',
                    style: TextStyle(
                      fontSize: 16,
                      color: onSurfaceColor.withOpacity(0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Terrain options
          Expanded(
            child: ListView.builder(
              itemCount: terrains.length,
              itemBuilder: (context, index) {
                final terrain = terrains[index];
                bool isSelected = _terrainChoice == terrain['name'];
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _terrainChoice = terrain['name'] as String;
                    });
                    Future.delayed(const Duration(milliseconds: 200), () {
                      _nextStep();
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isSelected ? primaryColor : surfaceColor,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isSelected ? primaryColor : Theme.of(context).colorScheme.outline.withOpacity(0.3),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context).shadowColor.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Space for image
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Theme.of(context).colorScheme.outline.withOpacity(0.3)),
                          ),
                          child: Icon(
                            terrain['icon'] as IconData,
                            size: 30,
                            color: isSelected ? Colors.white : primaryColor,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                terrain['name'] as String,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : primaryColor,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                terrain['description'] as String,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isSelected ? Colors.white70 : onSurfaceColor.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          isSelected ? Icons.check_circle : Icons.arrow_forward_ios,
                          color: isSelected ? Colors.white : onSurfaceColor.withOpacity(0.6),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultPage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    int distance = _calculateDistance();
    
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // Make the Card scrollable to prevent overflow
          Expanded(
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark 
                      ? [primaryColor.withOpacity(0.8), primaryColor]
                      : [Colors.green, Colors.teal],
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.emoji_events,
                        size: 60,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        'Your Recommended Ride',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      
                      // Training Intensity Recommendation
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _getIntensityIcon(),
                                  color: Colors.white,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Training Intensity',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _getIntensityRecommendation(),
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              _getIntensityDescription(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$distance km',
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'on ${_terrainChoice ?? 'your chosen terrain'}',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'Based on your energy level (${_legFeeling}/5), terrain preference, and recommended training intensity',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _resetSurvey,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Generate Another Ride',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getIntensityRecommendation() {
    if (_legFeeling == null) return 'Easy pace';
    
    switch (_legFeeling!) {
      case 1:
      case 2:
      case 3:
        return 'Zone 2 Heart Rate\n(Easy endurance pace)';
      case 4:
      case 5:
        return 'Zone 2 base + Zone 4-5 intervals\n(Include sprint training)';
      default:
        return 'Easy pace';
    }
  }

  String _getIntensityDescription() {
    if (_legFeeling == null) return '';
    
    switch (_legFeeling!) {
      case 1:
      case 2:
      case 3:
        return 'Keep it comfortable and conversational. Focus on building aerobic base and recovery.';
      case 4:
      case 5:
        return 'Mix steady riding with short bursts of high intensity. Perfect day for interval training!';
      default:
        return '';
    }
  }

  IconData _getIntensityIcon() {
    if (_legFeeling == null) return Icons.directions_walk;
    
    switch (_legFeeling!) {
      case 1:
      case 2:
      case 3:
        return Icons.directions_walk;
      case 4:
      case 5:
        return Icons.flash_on;
      default:
        return Icons.directions_walk;
    }
  }

String _getLegFeelingImage(int rating) {
    switch (rating) {
      case 1: return 'assets/very_tired.jpg';
      case 2: return 'assets/a_bit_tired.jpg';
      case 3: return 'assets/okay.jpg';
      case 4: return 'assets/good.jpg';
      case 5: return 'assets/excellent.jpg';
      default: return 'assets/okay.jpg';
    }
  }

  IconData _getLegFeelingIcon(int rating) {
    switch (rating) {
      case 1: return Icons.sentiment_very_dissatisfied;
      case 2: return Icons.sentiment_dissatisfied;
      case 3: return Icons.sentiment_neutral;
      case 4: return Icons.sentiment_satisfied;
      case 5: return Icons.sentiment_very_satisfied;
      default: return Icons.sentiment_neutral;
    }
  }

  String _getLegFeelingLabel(int rating) {
    switch (rating) {
      case 1: return 'Very Tired';
      case 2: return 'A bit Tired';
      case 3: return 'Okay';
      case 4: return 'Good';
      case 5: return 'Excellent';
      default: return 'Neutral';
    }
  }
}