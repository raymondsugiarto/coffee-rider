import 'package:flutter/material.dart';
import 'home_screen.dart';

class PinScreen extends StatefulWidget {
  final String phoneNumber;

  const PinScreen({super.key, required this.phoneNumber});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';
  final int _pinLength = 6;
  final String _correctPin = '123456'; // For demo purposes
  bool _isError = false;

  void _onNumberPress(String number) {
    if (_pin.length < _pinLength) {
      setState(() {
        _pin += number;
        _isError = false;
      });

      // Check PIN when complete
      if (_pin.length == _pinLength) {
        _verifyPin();
      }
    }
  }

  void _onBackspace() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
        _isError = false;
      });
    }
  }

  void _verifyPin() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_pin == _correctPin) {
        // PIN is correct, navigate to home and remove all previous routes
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
          (route) => false,
        );
      } else {
        // PIN is incorrect
        setState(() {
          _isError = true;
        });
        
        // Clear PIN after delay
        Future.delayed(const Duration(milliseconds: 500), () {
          setState(() {
            _pin = '';
            _isError = false;
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFFDC3626)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  const Text(
                    'Enter Your PIN',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFDC3626),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.phoneNumber,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 48),
                  
                  // PIN Display
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pinLength,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _isError
                                ? Colors.red
                                : (index < _pin.length ? const Color(0xFFDC3626) : Colors.grey[300]!),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          color: _isError
                              ? Colors.red[50]
                              : (index < _pin.length ? const Color(0xFFEEEEEE) : Colors.white),
                        ),
                        child: Center(
                          child: index < _pin.length
                              ? Icon(
                                  Icons.circle,
                                  size: 16,
                                  color: _isError ? Colors.red : const Color(0xFFDC3626),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Error Message
                  SizedBox(
                    height: 20,
                    child: _isError
                        ? const Text(
                            'Incorrect PIN. Please try again.',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 14,
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
            
            // Virtual Keyboard
            VirtualKeyboard(
              onNumberPress: _onNumberPress,
              onBackspace: _onBackspace,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class VirtualKeyboard extends StatelessWidget {
  final Function(String) onNumberPress;
  final VoidCallback onBackspace;

  const VirtualKeyboard({
    super.key,
    required this.onNumberPress,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Row 1-3
          _buildKeyboardRow(['1', '2', '3']),
          const SizedBox(height: 12),
          _buildKeyboardRow(['4', '5', '6']),
          const SizedBox(height: 12),
          _buildKeyboardRow(['7', '8', '9']),
          const SizedBox(height: 12),
          
          // Last Row with empty, 0, backspace
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const SizedBox(width: 80, height: 80), // Empty space
              _buildKeyButton('0'),
              _buildBackspaceButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeyboardRow(List<String> numbers) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: numbers.map((number) => _buildKeyButton(number)).toList(),
    );
  }

  Widget _buildKeyButton(String number) {
    return InkWell(
      onTap: () => onNumberPress(number),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w500,
              color: Color(0xFFDC3626),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackspaceButton() {
    return InkWell(
      onTap: onBackspace,
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: const Icon(
            Icons.backspace_outlined,
            size: 28,
            color: Color(0xFFDC3626),
          ),
        ),
      ),
    );
  }
}
