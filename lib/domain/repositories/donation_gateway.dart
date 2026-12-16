import '../entities/donation.dart';

/// The port a payment provider has to implement.
///
/// Nothing above this interface knows which provider is behind it, so swapping
/// the simulation for a real processor is one registration in injection.dart.
abstract class DonationGateway {
  Future<String> charge(Donation donation);
}
