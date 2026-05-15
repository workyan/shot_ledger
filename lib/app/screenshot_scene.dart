enum ScreenshotScene { dashboard, calendar, orders, clients, orderDetail }

const String kScreenshotSceneValue = String.fromEnvironment(
  'SHOT_LEDGER_SCREENSHOT_SCENE',
);

ScreenshotScene? get screenshotScene {
  switch (kScreenshotSceneValue) {
    case 'dashboard':
      return ScreenshotScene.dashboard;
    case 'calendar':
      return ScreenshotScene.calendar;
    case 'orders':
      return ScreenshotScene.orders;
    case 'clients':
      return ScreenshotScene.clients;
    case 'order-detail':
      return ScreenshotScene.orderDetail;
    default:
      return null;
  }
}
