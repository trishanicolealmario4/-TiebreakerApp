import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'services/decision_service.dart';
import 'models/decision_result.dart';
import 'screens/history_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => DecisionService(),
      child: const TiebreakerApp(),
    ),
  );
}

class TiebreakerApp extends StatelessWidget {
  const TiebreakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Tiebreaker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFBB9EF3),
        primaryColor: const Color(0xFFBB9EF3),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFBB9EF3),
          primary: const Color(0xFFBB9EF3),
          secondary: const Color(0xFF455A64),
          surface: const Color(0xFFBB9EF3),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF6936F4),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 2,
        ),
      ),
      home: const DecisionHomeScreen(),
    );
  }
}

class DecisionHomeScreen extends StatefulWidget {
  const DecisionHomeScreen({super.key});

  @override
  State<DecisionHomeScreen> createState() => _DecisionHomeScreenState();
}

class _DecisionHomeScreenState extends State<DecisionHomeScreen> {
  final TextEditingController _controller = TextEditingController();

  void _handleAnalyze() async {
    if (_controller.text.isEmpty) return;

    final prompt = _controller.text;
    final service = Provider.of<DecisionService>(context, listen: false);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LoadingResultScreen(prompt: prompt),
      ),
    );

    await service.analyzeDecision(prompt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBB9EF3),
      appBar: AppBar(
        title: const Text('THE TIEBREAKER'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.psychology, size: 100, color: Color(0xFF6936F4)),
                const SizedBox(height: 24),
                const Text(
                  'The Tiebreaker',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF6936F4),
                  ),
                ),
                const SizedBox(height: 48),
                TextField(
                  controller: _controller,
                  style: const TextStyle(color: Color(0xFFBB9EF3)),
                  decoration: InputDecoration(
                    labelText: 'What decision are you thinking about?',
                    labelStyle: const TextStyle(color: Color(0xFFBB9EF3)),
                    prefixIcon: const Icon(Icons.bolt, color: Color(0xFF6936F4)),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCFD8DC)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF6936F4), width: 2),
                    ),
                  ),
                  onSubmitted: (_) => _handleAnalyze(),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleAnalyze,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6936F4),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Explore Now',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoadingResultScreen extends StatelessWidget {
  final String prompt;
  const LoadingResultScreen({super.key, required this.prompt});

  @override
  Widget build(BuildContext context) {
    return Consumer<DecisionService>(
      builder: (context, service, child) {
        if (service.isLoading) {
          return Scaffold(
            backgroundColor: const Color(0xFFBB9EF3),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircularProgressIndicator(color: Color(0xFF6936F4)),
                  SizedBox(height: 24),
                  Text('Analyzing...', style: TextStyle(color: Color(0xFF6936F4))),
                ],
              ),
            ),
          );
        }

        if (service.currentResult == null) {
          return const Scaffold(
            backgroundColor: Color(0xFFBB9EF3),
            body: Center(child: Text('No result')),
          );
        }

        return AnalysisResultView(result: service.currentResult!);
      },
    );
  }
}

class AnalysisResultView extends StatelessWidget {
  final DecisionResult result;

  const AnalysisResultView({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFBB9EF3),
        appBar: AppBar(
          title: Text(result.prompt),
          bottom: const TabBar(
            indicatorColor: Color(0xFFA03DE4), //
            labelColor: Color(0xFFBB9EF3),     //
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.compare_arrows), text: 'Pros & Cons'),
              Tab(icon: Icon(Icons.table_chart), text: 'Comparison'),
              Tab(icon: Icon(Icons.analytics), text: 'SWOT'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Markdown(data: result.prosCons),
            Markdown(data: result.comparison),
            Markdown(data: result.swot),
          ],
        ),
      ),
    );
  }
}