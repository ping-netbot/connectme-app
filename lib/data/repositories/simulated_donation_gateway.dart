import '../../domain/entities/donation.dart';
import '../../domain/repositories/donation_gateway.dart';

/// A stand-in for a payment provider.
///
/// No card is collected, no money moves and no provider is called: it returns a
/// local reference so the flow can be walked end to end. The interface is what
/// matters here, because a real gateway (Stripe, Paymob, Firebase Extensions)
/// implements the same method and is swapped in injection.dart.
class SimulatedDonationGateway implements DonationGateway {
  const SimulatedDonationGateway();

  @override
  Future<String> charge(Donation donation) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final String reference =
        'SIM-${donation.currency}-${donation.amount.toStringAsFixed(2)}-'
        '${DateTime.now().millisecondsSinceEpoch % 100000}';
    return reference;
  }
}
