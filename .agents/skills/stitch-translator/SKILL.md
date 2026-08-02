---
name: stitch-translator
description: Converts Stitch HTML/Tailwind web design references into clean, static Flutter widgets. Use when building new UI screens.
---

# Stitch to Flutter Conversion Instructions

When converting HTML/Tailwind output from the Stitch MCP into Flutter code:

1. **Static UI Only**:
   - Build pure, stateless visual layouts (`StatelessWidget`).
   - Do NOT wire up business logic, state management, or network calls during UI conversion.

2. **Style Mapping**:
   - Map flexbox containers directly to `Row`, `Column`, or `Flex` widgets.
   - Convert Tailwind padding/margin utilities to `Padding` or `SizedBox` spacing.
   - Reference colors and text styles directly from `lib/theme/app_theme.dart`.

3. **Performance**:
   - Add `const` constructors to every static widget to optimize Flutter's render tree.