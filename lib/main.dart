import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

const String geminiApiKey = 'GEMINI_API_KAY';

void main() {
  runApp(const AgriGuardApp());
}

class AgriGuardApp extends StatelessWidget {
  const AgriGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgriGuard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32), // Agricultural green
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _textController = TextEditingController();
  bool _mockImageSelected = false;
  
  bool _isAnalyzing = false;
  String? _analysisResult;

  void _pickImage(String source) {
    setState(() {
      _mockImageSelected = true;
      _analysisResult = null; // reset result on new image
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Simulated $source Upload! (Developer Mode required for native gallery/camera access)')),
    );
  }

  void _analyze() async {
    if (!_mockImageSelected && _textController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload an image or enter details first.')),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisResult = null;
    });

    try {
      if (geminiApiKey == 'YOUR_API_KEY_HERE' || geminiApiKey.isEmpty) {
        throw Exception('Please provide your Gemini API key in lib/main.dart');
      }
      
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: geminiApiKey,
      );

      final promptText = _textController.text.trim().isEmpty 
          ? 'Act as an agriculture expert. Analyze this mock crop image upload: the user says they uploaded an image but no text was provided. Since it is a mock, just give general advice on common crop diseases.'
          : 'Act as an agriculture expert. Please analyze this crop issue: ${_textController.text}.';

      final content = [Content.text(promptText)];
      final response = await model.generateContent(content);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _analysisResult = response.text ?? 'No result from Gemini.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _analysisResult = 'Analysis failed: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header Section
                        Text(
                          'AgriGuard 🌿',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Diagnose crop problems instantly',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        const SizedBox(height: 48),
                        
                        // 1. Line Typing Input Box
                        TextField(
                          controller: _textController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Describe the issue or paste a symptom link (optional)',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
                            ),
                            prefixIcon: const Icon(Icons.edit_document),
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Image Upload / Camera Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildMediaCard(
                                theme,
                                title: 'Camera Scan',
                                icon: Icons.camera_alt_outlined,
                                onTap: () => _pickImage('Camera'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildMediaCard(
                                theme,
                                title: 'Upload Image',
                                icon: Icons.cloud_upload_outlined,
                                onTap: () => _pickImage('Gallery'),
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 24),

                        // Image Preview
                        if (_mockImageSelected) ...[
                          Container(
                            height: 250,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withAlpha(20),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: theme.colorScheme.primary.withAlpha(100), width: 2),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle_outline, size: 64, color: theme.colorScheme.primary),
                                const SizedBox(height: 16),
                                Text('Image Successfully Loaded', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                setState(() {
                                  _mockImageSelected = false;
                                  _analysisResult = null;
                                });
                              },
                              icon: const Icon(Icons.clear, color: Colors.red),
                              label: const Text('Remove Image', style: TextStyle(color: Colors.red)),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],

                        // Analyze Button
                        SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            onPressed: _isAnalyzing ? null : _analyze,
                            icon: _isAnalyzing 
                                ? const SizedBox(
                                    width: 24, height: 24, 
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)
                                  ) 
                                : const Icon(Icons.saved_search, size: 28),
                            label: Text(
                              _isAnalyzing ? 'Analyzing...' : 'Analyze Now',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white, 
                              backgroundColor: theme.colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 48),
                        
                        // Results Section
                        Card(
                          elevation: 4,
                          shadowColor: Colors.black12,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 32.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.analytics_outlined, color: theme.colorScheme.secondary),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Analysis Results',
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                Container(
                                  padding: const EdgeInsets.all(32),
                                  decoration: BoxDecoration(
                                    color: _analysisResult != null ? theme.colorScheme.primary.withAlpha(25) : Colors.grey[50],
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: _analysisResult != null ? theme.colorScheme.primary.withAlpha(100) : Colors.grey[200]!
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _analysisResult ?? 'Results will appear here after analysis',
                                      style: theme.textTheme.bodyLarge?.copyWith(
                                        color: _analysisResult != null ? theme.colorScheme.primary : Colors.grey[500],
                                        fontWeight: _analysisResult != null ? FontWeight.w500 : FontWeight.normal,
                                        fontStyle: _analysisResult != null ? FontStyle.normal : FontStyle.italic,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Footer Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 24.0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(8),
                    offset: const Offset(0, -2),
                    blurRadius: 10,
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Empowering farmers with intelligent crop diagnosis',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '© 2026 AgriGuard AI. All rights reserved.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey[400],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMediaCard(ThemeData theme, {required String title, required IconData icon, required VoidCallback onTap}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.primary.withAlpha(76), 
          width: 2,
        ),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 8.0),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.grey[800],
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
