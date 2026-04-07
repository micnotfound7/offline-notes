import 'package:flutter/material.dart';
import '../services/theme_provider.dart';
import '../services/pin_lock_service.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeProvider themeProvider;

  const SettingsScreen({super.key, required this.themeProvider});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _checkPinStatus();
  }

  Future<void> _checkPinStatus() async {
    final hasPin = await PinLockService.hasPin();
    setState(() => _hasPin = hasPin);
  }

  Future<void> _setPin() async {
    final newPin = _newPinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();

    if (newPin.isEmpty || confirmPin.isEmpty) {
      _showMessage('Please fill all fields');
      return;
    }

    if (newPin != confirmPin) {
      _showMessage('PINs do not match');
      return;
    }

    if (newPin.length < 4) {
      _showMessage('PIN must be at least 4 digits');
      return;
    }

    await PinLockService.setPin(newPin);
    _showMessage('PIN set successfully');
    _clearPinFields();
    _checkPinStatus();
  }

  Future<void> _changePin() async {
    final currentPin = _currentPinController.text.trim();
    final newPin = _newPinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();

    if (currentPin.isEmpty || newPin.isEmpty || confirmPin.isEmpty) {
      _showMessage('Please fill all fields');
      return;
    }

    final isValid = await PinLockService.verifyPin(currentPin);
    if (!isValid) {
      _showMessage('Current PIN is incorrect');
      return;
    }

    if (newPin != confirmPin) {
      _showMessage('New PINs do not match');
      return;
    }

    if (newPin.length < 4) {
      _showMessage('PIN must be at least 4 digits');
      return;
    }

    await PinLockService.setPin(newPin);
    _showMessage('PIN changed successfully');
    _clearPinFields();
  }

  Future<void> _removePin() async {
    final currentPin = _currentPinController.text.trim();

    if (currentPin.isEmpty) {
      _showMessage('Please enter current PIN');
      return;
    }

    final isValid = await PinLockService.verifyPin(currentPin);
    if (!isValid) {
      _showMessage('Current PIN is incorrect');
      return;
    }

    await PinLockService.removePin();
    _showMessage('PIN removed successfully');
    _clearPinFields();
    _checkPinStatus();
  }

  void _clearPinFields() {
    _currentPinController.clear();
    _newPinController.clear();
    _confirmPinController.clear();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          // Theme Toggle
          ListTile(
            title: const Text('Dark Mode'),
            subtitle: const Text('Toggle between light and dark theme'),
            trailing: Switch(
              value: widget.themeProvider.isDarkMode,
              onChanged: (_) => widget.themeProvider.toggleTheme(),
            ),
          ),
          const Divider(),

          // PIN Settings
          ListTile(
            title: Text(_hasPin ? 'Change PIN' : 'Set PIN'),
            subtitle: Text(_hasPin
                ? 'Change your current PIN'
                : 'Set a PIN to lock your notes'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showPinDialog(_hasPin),
          ),

          if (_hasPin)
            ListTile(
              title: const Text('Remove PIN'),
              subtitle: const Text('Remove PIN lock from your notes'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showRemovePinDialog(),
            ),
        ],
      ),
    );
  }

  void _showPinDialog(bool isChanging) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isChanging ? 'Change PIN' : 'Set PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isChanging)
              TextField(
                controller: _currentPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'Current PIN',
                ),
              ),
            TextField(
              controller: _newPinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: isChanging ? 'New PIN' : 'PIN',
              ),
            ),
            TextField(
              controller: _confirmPinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Confirm PIN',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearPinFields();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (isChanging) {
                _changePin();
              } else {
                _setPin();
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showRemovePinDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your current PIN to remove the lock.'),
            TextField(
              controller: _currentPinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Current PIN',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearPinFields();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _removePin();
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}