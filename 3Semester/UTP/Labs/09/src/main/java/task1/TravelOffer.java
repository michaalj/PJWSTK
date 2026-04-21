package task1;

import java.time.LocalDate;
import java.util.Locale;

class TravelOffer {
    final Locale sourceLocale;
    final String country;
    final LocalDate departure;
    final LocalDate returnDate;
    final String placeKey;  // canonical English place name: sea, lake, mountains
    final double price;
    final String currency;

    TravelOffer(Locale sourceLocale, String country, LocalDate departure,
                LocalDate returnDate, String placeKey, double price, String currency) {
        this.sourceLocale = sourceLocale;
        this.country = country;
        this.departure = departure;
        this.returnDate = returnDate;
        this.placeKey = placeKey;
        this.price = price;
        this.currency = currency;
    }
}
