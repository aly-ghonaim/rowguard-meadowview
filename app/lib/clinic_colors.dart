import 'package:flutter/material.dart';

const _palette = [
  Color(0xFF3949AB), // indigo
  Color(0xFFC62828), // red
  Color(0xFF2E7D32), // green
  Color(0xFF7B1FA2), // purple
  Color(0xFFEF6C00), // orange
  Color(0xFF00796B), // teal
];

/// A clinic's colour, picked from its name, so the same clinic is the same
/// colour on every screen and every phone. Colour is only a helper: the
/// clinic name is always shown too (colour-blind users).
/// shortcut: two clinics can share a colour if there are many clinics;
/// upgrade to a colour column on the clinic table if that happens.
Color clinicColor(String clinicName) =>
    _palette[clinicName.codeUnits.fold(0, (a, b) => a + b) % _palette.length];
