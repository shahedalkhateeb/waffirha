/// Single source of "now" for the whole app.
///
/// The demo data is tied to January 2027, so the clock is frozen there to keep
/// every screen identical to the design. When the real backend is connected,
/// change [now] to `DateTime.now()`.
abstract final class AppClock {
  static DateTime now() => DateTime(2027, 1, 12, 10, 24);
}
