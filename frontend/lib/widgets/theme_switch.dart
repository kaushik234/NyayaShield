import 'package:flutter/material.dart';

/// Simple toggle button that flips between light and dark icons.
///
/// Real theme switching requires a top‑level state or provider; this
/// widget is included as a placeholder for when that logic is added.
class ThemeSwitch extends StatefulWidget {
  final ValueChanged<bool>? onChanged;
  const ThemeSwitch({Key? key, this.onChanged}) : super(key: key);

  @override
  _ThemeSwitchState createState() => _ThemeSwitchState();
}

class _ThemeSwitchState extends State<ThemeSwitch> {
  bool _isDark = false;

  void _toggle() {
    setState(() => _isDark = !_isDark);
    if (widget.onChanged != null) widget.onChanged!(_isDark);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(_isDark ? Icons.dark_mode : Icons.light_mode),
      onPressed: _toggle,
    );
  }
}
