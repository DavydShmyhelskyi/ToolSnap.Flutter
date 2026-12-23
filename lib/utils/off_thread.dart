import 'package:flutter/foundation.dart';

/// Чи виносити важкі обчислення в окремий ізолят. Вмикає `main`: у віджет-тестах час
/// підроблений, і відповіді ізолята там не дочекатися.
bool useIsolates = false;

/// Виконує [work] поза потоком інтерфейсу, щоб екран не зупинявся.
Future<R> offThread<Q, R>(ComputeCallback<Q, R> work, Q input) async =>
    useIsolates ? await compute(work, input) : await work(input);
