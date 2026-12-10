import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:madyan_connectivity/madyan_connectivity.dart';

void main() => runApp(const ExampleApp());

/// One probe against a host you control, and a line that says what it found.
class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: BlocProvider(
      create: (_) => ConnectivityCubit(
        ConnectivityService(
          probeUri: Uri.parse('https://example.com/generate_204'),
        ),
      ),
      child: Scaffold(
        body: Center(
          child: BlocBuilder<ConnectivityCubit, bool>(
            builder: (context, online) => Text(
              online ? 'online' : 'offline',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            onPressed: () => context.read<ConnectivityCubit>().recheck(),
            child: const Icon(Icons.refresh),
          ),
        ),
      ),
    ),
  );
}
