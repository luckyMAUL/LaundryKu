import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/models/order.dart';
import '../../domain/repositories/laundry_repository.dart';
import '../../ui/core/widgets/app_shell.dart';
import '../../ui/features/home/view_models/home_view_model.dart';
import '../../ui/features/home/views/home_view.dart';
import '../../ui/features/notifications/views/notifications_view.dart';
import '../../ui/features/orders/view_models/order_success_view_model.dart';
import '../../ui/features/orders/views/bill_detail_view.dart';
import '../../ui/features/orders/views/cash_payment_view.dart';
import '../../ui/features/orders/views/help_view.dart';
import '../../ui/features/orders/views/order_success_view.dart';
import '../../ui/features/orders/views/orders_view.dart';
import '../../ui/features/orders/views/payment_received_view.dart';
import '../../ui/features/orders/views/payment_view.dart';
import '../../ui/features/orders/views/tracking_view.dart';
import '../../ui/features/profile/views/profile_address_view.dart';
import '../../ui/features/profile/views/profile_view.dart';
import 'app_routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: shellNavigatorKey,
          routes: [
            GoRoute(
              path: AppRoutes.home,
              name: AppRouteNames.home,
              builder: (context, state) => ChangeNotifierProvider(
                create: (context) =>
                    HomeViewModel(context.read<LaundryRepository>())..load(),
                child: const HomeView(),
              ),
              routes: [
                GoRoute(
                  path: 'order-success',
                  name: AppRouteNames.orderSuccess,
                  builder: (context, state) {
                    final extra = state.extra;
                    final initialOrder = extra is Order ? extra : null;
                    return ChangeNotifierProvider(
                      create: (context) => OrderSuccessViewModel(
                        context.read<LaundryRepository>(),
                        initialOrder: initialOrder,
                      ),
                      child: const OrderSuccessView(),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.orders,
              name: AppRouteNames.orders,
              builder: (context, state) => const OrdersView(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.notifications,
              name: AppRouteNames.notifications,
              builder: (context, state) => const NotificationsView(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              name: AppRouteNames.profile,
              builder: (context, state) => const ProfileView(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.profileAddress,
      name: AppRouteNames.profileAddress,
      builder: (context, state) => const ProfileAddressView(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.billDetail,
      name: AppRouteNames.billDetail,
      builder: (context, state) => BillDetailView(
        orderId: state.pathParameters['orderId']!,
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.payment,
      name: AppRouteNames.payment,
      builder: (context, state) =>
          PaymentView(orderId: state.pathParameters['orderId']!),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.paymentReceived,
      name: AppRouteNames.paymentReceived,
      builder: (context, state) {
        final extra = state.extra;
        final initialOrder = extra is Order ? extra : null;
        return PaymentReceivedView(
          orderId: state.pathParameters['orderId']!,
          initialOrder: initialOrder,
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.tracking,
      name: AppRouteNames.tracking,
      builder: (context, state) =>
          TrackingView(orderId: state.pathParameters['orderId']!),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.cashPayment,
      name: AppRouteNames.cashPayment,
      builder: (context, state) =>
          CashPaymentView(orderId: state.pathParameters['orderId']!),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: AppRoutes.help,
      name: AppRouteNames.help,
      builder: (context, state) =>
          HelpView(orderId: state.pathParameters['orderId']!),
    ),
  ],
);
