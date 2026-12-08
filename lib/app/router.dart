import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../features/analytics/ui/analytics_screen.dart';
import '../features/backup/ui/backup_screen.dart';
import '../features/calendar/ui/calendar_screen.dart';
import '../features/dashboard/ui/dashboard_screen.dart';
import '../features/finance/ui/accounts_screen.dart';
import '../features/finance/ui/debts_screen.dart';
import '../features/finance/ui/deposits_screen.dart';
import '../features/finance/ui/finance_screen.dart';
import '../features/finance/ui/installments_screen.dart';
import '../features/finance/ui/investments_screen.dart';
import '../features/finance/ui/loans_screen.dart';
import '../features/finance/ui/net_worth_screen.dart';
import '../features/finance/ui/transactions_screen.dart';
import '../features/fitness/ui/exercise_screen.dart';
import '../features/fitness/ui/fitness_screen.dart';
import '../features/fitness/ui/measurements_screen.dart';
import '../features/fitness/ui/pullups_screen.dart';
import '../features/fitness/ui/workout_screen.dart';
import '../features/goals/ui/goals_screen.dart';
import '../features/habits/ui/habits_screen.dart';
import '../features/life_score/ui/life_score_screen.dart';
import '../features/more/ui/more_screen.dart';
import '../features/settings/ui/settings_screen.dart';
import '../features/tasks/ui/tasks_screen.dart';

final _rootKey = GlobalKey<NavigatorState>();

int _id(GoRouterState s) => int.parse(s.pathParameters['id']!);

final appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const DashboardScreen(),
            routes: [
              GoRoute(path: 'life-score', builder: (_, _) => const LifeScoreScreen()),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/finance',
            builder: (_, _) => const FinanceScreen(),
            routes: [
              GoRoute(path: 'accounts', builder: (_, _) => const AccountsScreen()),
              GoRoute(
                  path: 'accounts/:id',
                  builder: (_, s) => AccountDetailScreen(accountId: _id(s))),
              GoRoute(
                  path: 'transactions',
                  builder: (_, s) => TransactionsScreen(
                      initialType: s.uri.queryParameters['type'])),
              GoRoute(path: 'stats', builder: (_, _) => const FinanceStatsScreen()),
              GoRoute(path: 'deposits', builder: (_, _) => const DepositsScreen()),
              GoRoute(
                  path: 'deposits/:id',
                  builder: (_, s) => DepositDetailScreen(depositId: _id(s))),
              GoRoute(path: 'investments', builder: (_, _) => const InvestmentsScreen()),
              GoRoute(
                  path: 'investments/:id',
                  builder: (_, s) => PositionDetailScreen(positionId: _id(s))),
              GoRoute(path: 'loans', builder: (_, _) => const LoansScreen()),
              GoRoute(
                  path: 'loans/:id', builder: (_, s) => LoanDetailScreen(loanId: _id(s))),
              GoRoute(path: 'installments', builder: (_, _) => const InstallmentsScreen()),
              GoRoute(
                  path: 'installments/:id',
                  builder: (_, s) => InstallmentDetailScreen(installmentId: _id(s))),
              GoRoute(path: 'debts', builder: (_, _) => const DebtsScreen()),
              GoRoute(
                  path: 'debts/:id', builder: (_, s) => DebtDetailScreen(debtId: _id(s))),
              GoRoute(path: 'net-worth', builder: (_, _) => const NetWorthScreen()),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/fitness',
            builder: (_, _) => const FitnessScreen(),
            routes: [
              GoRoute(path: 'measurements', builder: (_, _) => const MeasurementsScreen()),
              GoRoute(
                  path: 'workout/:id',
                  builder: (_, s) => WorkoutScreen(sessionId: _id(s))),
              GoRoute(
                  path: 'exercise/:id',
                  builder: (_, s) => ExerciseScreen(exerciseId: _id(s))),
              GoRoute(path: 'pullups', builder: (_, _) => const PullupsScreen()),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/habits',
            builder: (_, _) => const HabitsScreen(),
            routes: [
              GoRoute(
                  path: ':id', builder: (_, s) => HabitDetailScreen(habitId: _id(s))),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/more',
            builder: (_, _) => const MoreScreen(),
            routes: [
              GoRoute(path: 'goals', builder: (_, _) => const GoalsScreen()),
              GoRoute(
                  path: 'goals/:id', builder: (_, s) => GoalDetailScreen(goalId: _id(s))),
              GoRoute(path: 'tasks', builder: (_, _) => const TasksScreen()),
              GoRoute(path: 'calendar', builder: (_, _) => const CalendarScreen()),
              GoRoute(path: 'analytics', builder: (_, _) => const AnalyticsScreen()),
              GoRoute(path: 'settings', builder: (_, _) => const SettingsScreen()),
              GoRoute(path: 'backup', builder: (_, _) => const BackupScreen()),
            ],
          ),
        ]),
      ],
    ),
  ],
);

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
              icon: Icon(CupertinoIcons.house),
              selectedIcon: Icon(CupertinoIcons.house_fill),
              label: 'Главная'),
          NavigationDestination(
              icon: Icon(CupertinoIcons.creditcard),
              selectedIcon: Icon(CupertinoIcons.creditcard_fill),
              label: 'Финансы'),
          NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined),
              selectedIcon: Icon(Icons.fitness_center),
              label: 'Фитнес'),
          NavigationDestination(
              icon: Icon(CupertinoIcons.checkmark_seal),
              selectedIcon: Icon(CupertinoIcons.checkmark_seal_fill),
              label: 'Привычки'),
          NavigationDestination(
              icon: Icon(CupertinoIcons.square_grid_2x2),
              selectedIcon: Icon(CupertinoIcons.square_grid_2x2_fill),
              label: 'Ещё'),
        ],
      ),
    );
  }
}
