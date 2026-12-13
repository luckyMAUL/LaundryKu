abstract final class AppRoutes {
  static const home = '/home';
  static const orderSuccess = '/home/order-success';
  static const orders = '/orders';
  static const notifications = '/notifications';
  static const profile = '/profile';
  static const profileAddress = '/profile/address';

  static const billDetail = '/orders/:orderId/bill';
  static const payment = '/orders/:orderId/payment';
  static const paymentReceived = '/orders/:orderId/payment-received';
  static const tracking = '/orders/:orderId/tracking';
  static const cashPayment = '/orders/:orderId/cash-payment';
  static const help = '/orders/:orderId/help';

  static String billPath(String orderId) => '/orders/$orderId/bill';
  static String paymentPath(String orderId) => '/orders/$orderId/payment';
  static String paymentReceivedPath(String orderId) =>
      '/orders/$orderId/payment-received';
  static String trackingPath(String orderId) => '/orders/$orderId/tracking';
  static String cashPaymentPath(String orderId) =>
      '/orders/$orderId/cash-payment';
  static String helpPath(String orderId) => '/orders/$orderId/help';
}

abstract final class AppRouteNames {
  static const home = 'home';
  static const orderSuccess = 'orderSuccess';
  static const orders = 'orders';
  static const notifications = 'notifications';
  static const profile = 'profile';
  static const profileAddress = 'profileAddress';
  static const billDetail = 'billDetail';
  static const payment = 'payment';
  static const paymentReceived = 'paymentReceived';
  static const tracking = 'tracking';
  static const cashPayment = 'cashPayment';
  static const help = 'help';
}
