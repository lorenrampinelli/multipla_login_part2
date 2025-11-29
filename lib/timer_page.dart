import 'dart:async';

import 'package:flutter/material.dart';
import 'notification_service.dart';

class TimerPage extends StatefulWidget {
  const TimerPage({super.key, required this.username});

  final String username;

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> {
  final TextEditingController _minutesController = TextEditingController();

  Timer? _timer;
  bool _isRunning = false;
  int _remainingSeconds = 0;

  final String _action = 'deliver assignment!';

  @override
  void dispose() {
    _timer?.cancel();
    _minutesController.dispose();
    super.dispose();
  }

  void _startTimer() {
    final minutes = int.tryParse(_minutesController.text.trim());

    // Input validation
    if (minutes == null || minutes <= 0) {
      _showSnackBar('Please enter a valid number of minutes.');
      return;
    }

    _timer?.cancel();

    setState(() {
      _isRunning = true;
      _remainingSeconds = minutes * 60;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (_remainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _isRunning = false;
          _remainingSeconds = 0;
        });

        final message = "Time's up! It's time to $_action.";

        // SnackBar/Message
        _showSnackBar(message);

        // Android notification
        await NotificationService.instance.showTimesUp(action: _action);
        return;
      }

      setState(() => _remainingSeconds--);
    });
  }

  void _cancelTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = 0;
    });
  }

  void _showSnackBar(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _formatTime(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Timer'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Logged in as ${widget.username}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _minutesController,
                      enabled: !_isRunning,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Duration (minutes)',
                        hintText: 'e.g., 5',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    ElevatedButton(
                      onPressed: _isRunning ? null : _startTimer,
                      child: const Text('Start Timer'),
                    ),

                    const SizedBox(height: 16),
                    Text(
                      _formatTime(_remainingSeconds),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),

                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _isRunning ? _cancelTimer : null,
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
