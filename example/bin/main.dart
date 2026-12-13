// Copyright (C) 2026 Fiber
//
// All rights reserved. This script, including its code and logic, is the
// exclusive property of Fiber. Redistribution, reproduction,
// or modification of any part of this script is strictly prohibited
// without prior written permission from Fiber.
//
// Conditions of use:
// - The code may not be copied, duplicated, or used, in whole or in part,
//   for any purpose without explicit authorization.
// - Redistribution of this code, with or without modification, is not
//   permitted unless expressly agreed upon by Fiber.
// - The name "Fiber" and any associated branding, logos, or
//   trademarks may not be used to endorse or promote derived products
//   or services without prior written approval.
//
// Disclaimer:
// THIS SCRIPT AND ITS CODE ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND,
// EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE, OR NON-INFRINGEMENT. IN NO EVENT SHALL
// Fiber BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
// EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING BUT NOT LIMITED TO LOSS OF USE,
// DATA, PROFITS, OR BUSINESS INTERRUPTION) ARISING OUT OF OR RELATED TO THE USE
// OR INABILITY TO USE THIS SCRIPT, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Unauthorized copying or reproduction of this script, in whole or in part,
// is a violation of applicable intellectual property laws and will result
// in legal action.

import 'dart:io';

import 'package:parity_example/parity_example.dart';

void main() {
  const rent = Task(id: '1', title: 'Pay rent', tags: ['home']);
  final sameRent = Task(id: '1', title: 'Pay rent', tags: List.of(['home']));
  const point = Point(x: 1, y: 2);
  const redPoint = ColoredPoint(x: 1, y: 2, color: 'red');
  final first = SearchResult(query: 'rent', tasks: const [rent], receivedAt: DateTime(2026, 1, 2));
  final again = SearchResult(query: 'rent', tasks: [sameRent], receivedAt: DateTime(2026, 1, 3));
  final links = <Node>[];
  final loop = Node(name: 'a', links: links);
  links.add(loop);

  stdout
    ..writeln(rent)
    ..writeln('same task: ${rent == sameRent}')
    ..writeln('tasks kept by a set: ${{rent, sameRent}.length}')
    ..writeln(redPoint)
    ..writeln('a colored point equals a plain one: ${redPoint == point}')
    ..writeln('same search, received apart: ${first == again}')
    ..writeln(loop)
    ..writeln('a node that holds itself equals itself: ${loop == loop}');
}
