import '../entities/donation.dart';
import '../repositories/donation_gateway.dart';

/// The transaction rule, in one place and independent of the provider.
///
/// Single responsibility: this class only decides whether a donation is allowed
/// and forwards it. Open for extension: a new provider is a new
/// [DonationGateway], not an edit here. Interface segregation: the gateway is
/// only asked to charge, nothing else. Dependency inversion: this use case
/// depends on the interface, and injection.dart supplies the implementation.
class MakeDonation {
  const MakeDonation(this._gateway);

  final DonationGateway _gateway;

  Future<String> call(Donation donation) {
    if (donation.amount < Donation.minimumAmount) {
      throw ArgumentError(
        'The smallest contribution is \$${Donation.minimumAmount.toStringAsFixed(0)}',
      );
    }
    if (donation.amount > Donation.maximumAmount) {
      throw ArgumentError(
        'The largest contribution is \$${Donation.maximumAmount.toStringAsFixed(0)}',
      );
    }
    return _gateway.charge(donation);
  }
}
