import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

/// Temporary home screen (`/subjects`) until feature F2 is built.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HomeCubit>(),
      child: BlocConsumer<HomeCubit, HomeState>(
        listenWhen: (previous, current) => current.errorMessage != null,
        listener: (context, state) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!))),
        builder: (context, state) {
          final name = state.user?.displayName;
          return Scaffold(
            appBar: AppBar(
              title: const Text('StudyBuddy'),
              actions: [
                IconButton(
                  tooltip: 'Se déconnecter',
                  icon: const Icon(Icons.logout),
                  onPressed: () => context.read<HomeCubit>().signOut(),
                ),
              ],
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.school_outlined, size: 72),
                    const SizedBox(height: 16),
                    Text(
                      name == null || name.isEmpty
                          ? 'Bonjour !'
                          : 'Bonjour, $name !',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(state.user?.email ?? ''),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      onPressed: () => context.read<HomeCubit>().signOut(),
                      icon: const Icon(Icons.logout),
                      label: const Text('Se déconnecter'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
