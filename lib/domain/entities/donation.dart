/// A voluntary contribution to keep the community running.
///
/// The app has no payment provider connected, so the gateway in the data layer is
/// a simulation that never moves money. The entity exists so the transaction code
/// has a shape to work against, which is what the brief's SOLID requirement is
/// about: the rules live in one place and a real provider can be swapped in
/// without editing the UI.
class Donation {
  const Donation({required this.amount, this.currency = 'USD', this.note = ''});

  final double amount;
  final String currency;
  final String note;

  /// Smallest contribution the flow accepts.
  static const double minimumAmount = 1;

  /// Largest contribution the flow accepts, so a typo cannot ask for thousands.
  static const double maximumAmount = 500;
}
