import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState()=> _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _mode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fading Text Animation',
      themeMode: _mode,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: FadingHome(
        isDark: _mode== ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class FadingHome extends StatefulWidget {
  const FadingHome({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<FadingHome> createState()=> _FadingHomeState();
}

class _FadingHomeState extends State<FadingHome> {
  final PageController _pageController= PageController();
  Color _textColor = Colors.teal;
  bool _showFrame = true;
  bool _visiblePage0 = true;
  bool _visiblePage1 = true;

  Future<void> _pickColor() async {
    final colors = <Color>[
      Colors.teal,
      Colors.indigo,
      Colors.pink,
      Colors.deepOrange,
      Colors.amber,
      Colors.green,
      Colors.blue,
      Colors.purple,
      Colors.cyan,
      Colors.brown,
      Colors.grey,
      Colors.black,
    ];

    final chosen = await showDialog<Color>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pick text color'),
          content: SizedBox(
            width: 300,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final c in colors)
                  InkWell(
                    onTap: () => Navigator.of(context).pop(c),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            )
          ],
        );
      },
    );

    if (chosen != null) {
      setState(() {
        _textColor = chosen;
      });
    }
  }

  void _toggleCurrentPageVisibility() {
    final page = _pageController.hasClients ? _pageController.page?.round() ?? 0 : 0;
    setState(() {
      if (page == 0) {
        _visiblePage0 = !_visiblePage0;
      } else {
        _visiblePage1 = !_visiblePage1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fading Text Animation'),
        actions: [
          IconButton(
            tooltip: 'Pick text color',
            onPressed: _pickColor,
            icon: const Icon(Icons.palette_outlined),
          ),
          IconButton(
            tooltip: isDark ? 'Switch to Day Mode' : 'Switch to Night Mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined),
          ),
        ],
      ),
      body: PageView(
        controller: _pageController,
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: FadingContent(
              title: 'Page 1 • 1.0s • easeInOut',
              isVisible: _visiblePage0,
              duration: const Duration(seconds: 1),
              curve: Curves.easeInOut,
              textColor: _textColor,
              showFrame: _showFrame,
              onTapToToggle: () {
                setState(() {
                  _visiblePage0 = !_visiblePage0;
                });
              },
              onShowFrameChanged: (v) => setState(() => _showFrame = v),
            ),
          ),

          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: FadingContent(
              title: 'Page 2 • 2.5s • fastOutSlowIn',
              isVisible: _visiblePage1,
              duration: const Duration(milliseconds: 2500),
              curve: Curves.fastOutSlowIn,
              textColor: _textColor,
              showFrame: _showFrame,
              onTapToToggle: () {
                setState(() {
                  _visiblePage1 = !_visiblePage1;
                });
              },
              onShowFrameChanged: (v) => setState(() => _showFrame = v),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleCurrentPageVisibility,
        icon: const Icon(Icons.play_arrow),
        label: const Text('Toggle Fade'),
      ),
    );
  }
}

class FadingContent extends StatelessWidget {
  const FadingContent({
    super.key,
    required this.title,
    required this.isVisible,
    required this.duration,
    required this.curve,
    required this.textColor,
    required this.showFrame,
    required this.onTapToToggle,
    required this.onShowFrameChanged,
  });

  final String title;
  final bool isVisible;
  final Duration duration;
  final Curve curve;
  final Color textColor;
  final bool showFrame;
  final VoidCallback onTapToToggle;
  final ValueChanged<bool> onShowFrameChanged;

  @override
  Widget build(BuildContext context) {
    final headlineStyle = Theme.of(context).textTheme.titleLarge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: headlineStyle, textAlign: TextAlign.center),
        const SizedBox(height: 16),

        GestureDetector(
          onTap: onTapToToggle,
          child: Center(
            child: AnimatedOpacity(
              opacity: isVisible ? 1.0 : 0.0,
              duration: duration,
              curve: curve,
              child: Text(
                'Hello, Flutter!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        SwitchListTile(
          title: const Text('Show Frame Around Image'),
          value: showFrame,
          onChanged: onShowFrameChanged,
        ),

        Center(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
              border: showFrame
                  ? Border.all(
                      width: 3,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : null,
              boxShadow: const [
                BoxShadow(
                  blurRadius: 12,
                  spreadRadius: 1,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 220,
                height: 220,
                child: const FlutterLogo(),
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        Card(
          elevation: 0,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.swipe, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Swipe left/right to switch pages',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.tips_and_updates_outlined, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tap the text to toggle fade',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
