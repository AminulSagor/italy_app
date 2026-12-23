/// App Store offer-code prices are not exposed by StoreKit before redemption.
/// Displaying a percentage-derived estimate can disagree with Apple's price
/// tier, so the pre-redemption UI must use only the localized regular price.
String localizedCourseOfferDisplayPrice(String storeLocalizedPrice) {
  return storeLocalizedPrice.trim();
}
