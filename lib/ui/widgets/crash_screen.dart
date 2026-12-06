import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Full-screen crash display widget that shows error details in a readable format
class CrashScreen extends StatelessWidget {
  final String error;
  final String stackTrace;
  final String? errorContext;

  const CrashScreen({
    super.key,
    required this.error,
    required this.stackTrace,
    this.errorContext,
  });

  @override
  Widget build(BuildContext context) {
    // Prevent system UI overlays
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    return Material(
      child: Container(
        color: Colors.white,
        width: double.infinity,
        height: double.infinity,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.error_outline,
                        color: Colors.red.shade800,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'App Crashed',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade800,
                            ),
                          ),
                          Text(
                            'An unexpected error occurred during startup',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Error context if provided
                if (errorContext != null) ...[
                  _buildSection(
                    'Error Context',
                    errorContext!,
                    Colors.blue.shade50,
                    Colors.blue.shade800,
                    Icons.info_outline,
                  ),
                  const SizedBox(height: 16),
                ],

                // Error message
                _buildSection(
                  'Error',
                  error,
                  Colors.red.shade50,
                  Colors.red.shade800,
                  Icons.bug_report,
                ),
                const SizedBox(height: 16),

                // Stack trace
                _buildSection(
                  'Stack Trace',
                  stackTrace,
                  Colors.grey.shade50,
                  Colors.grey.shade800,
                  Icons.code,
                  useMonospace: true,
                ),
                const SizedBox(height: 24),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Copy error to clipboard
                          Clipboard.setData(ClipboardData(
                            text: 'Error: $error\n\nStack Trace:\n$stackTrace',
                          ));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Error details copied to clipboard'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy),
                        label: const Text('Copy Error'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Restart the app
                          SystemNavigator.pop();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Restart App'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: Colors.green.shade700,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Debug info
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Debug Info',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        'App: Deen o Duniya Planner\n'
                        'Error Time: ${DateTime.now().toIso8601String()}\n'
                        'Flutter: ${const String.fromEnvironment('FLUTTER_VERSION', defaultValue: 'Unknown')}\n'
                        'If this happens repeatedly, please report this error with the stack trace.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    String title,
    String content,
    Color bgColor,
    Color textColor,
    IconData icon, {
    bool useMonospace = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: textColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SelectableText(
            content,
            style: TextStyle(
              fontSize: useMonospace ? 12 : 14,
              color: textColor,
              fontFamily: useMonospace ? 'monospace' : null,
              height: useMonospace ? 1.4 : 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Wrapper app that shows crash screen on error
class CrashGuardedApp extends StatelessWidget {
  final Widget child;
  final String? error;
  final String? stackTrace;
  final String? errorContext;

  const CrashGuardedApp({
    super.key,
    required this.child,
    this.error,
    this.stackTrace,
    this.errorContext,
  });

  @override
  Widget build(BuildContext context) {
    if (error != null && stackTrace != null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CrashScreen(
          error: error!,
          stackTrace: stackTrace!,
          errorContext: errorContext,
        ),
      );
    }
    return child;
  }
}