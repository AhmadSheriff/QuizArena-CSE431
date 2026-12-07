import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/responsive/breakpoints.dart';

void main() {
  test('phone portrait is a narrow layout', () {
    expect(isWideLayout(const Size(400, 800)), isFalse);
    expect(isWideLayout(const Size(599, 900)), isFalse);
  });

  test('landscape and tablets are a wide layout', () {
    expect(isWideLayout(const Size(800, 400)), isTrue);
    expect(isWideLayout(const Size(800, 1200)), isTrue);
    expect(isWideLayout(const Size(600, 900)), isTrue);
  });
}
