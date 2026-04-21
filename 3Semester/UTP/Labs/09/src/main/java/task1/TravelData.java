package task1;

import java.io.*;
import java.text.*;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

public class TravelData {
    private final List<TravelOffer> offers = new ArrayList<>();

    private static final Map<String, String> TO_PLACE_KEY = new HashMap<>();
    static {
        TO_PLACE_KEY.put("morze",     "sea");
        TO_PLACE_KEY.put("jezioro",   "lake");
        TO_PLACE_KEY.put("góry",      "mountains");
        TO_PLACE_KEY.put("sea",       "sea");
        TO_PLACE_KEY.put("lake",      "lake");
        TO_PLACE_KEY.put("mountains", "mountains");
        TO_PLACE_KEY.put("see",       "lake");
        TO_PLACE_KEY.put("meer",      "sea");
        TO_PLACE_KEY.put("berge",     "mountains");
    }

    private static final Map<String, Map<String, String>> PLACE_LABELS = new HashMap<>();
    static {
        PLACE_LABELS.put("pl", Map.of("sea", "morze", "lake", "jezioro", "mountains", "góry"));
        PLACE_LABELS.put("en", Map.of("sea", "sea",   "lake", "lake",    "mountains", "mountains"));
    }

    public TravelData(File dataDir) {
        File[] files = dataDir.listFiles();
        if (files == null) return;
        Arrays.sort(files);
        for (File file : files) {
            if (file.isFile()) parseFile(file);
        }
    }

    private void parseFile(File file) {
        try (BufferedReader reader = new BufferedReader(new FileReader(file))) {
            String line;
            while ((line = reader.readLine()) != null) {
                line = line.trim();
                if (line.isEmpty()) continue;
                String[] parts = line.split("\t");
                if (parts.length < 7) continue;

                Locale srcLocale = parseLocale(parts[0].trim());
                String country   = parts[1].trim();
                LocalDate dep    = LocalDate.parse(parts[2].trim());
                LocalDate ret    = LocalDate.parse(parts[3].trim());
                String placeRaw  = parts[4].trim();
                String placeKey  = TO_PLACE_KEY.getOrDefault(placeRaw.toLowerCase(), placeRaw);
                double price     = parsePrice(parts[5].trim(), srcLocale);
                String currency  = parts[6].trim();

                offers.add(new TravelOffer(srcLocale, country, dep, ret, placeKey, price, currency));
            }
        } catch (IOException | ParseException e) {
            throw new RuntimeException(e);
        }
    }

    private static Locale parseLocale(String tag) {
        String[] parts = tag.split("[_\\-]");
        if (parts.length >= 2) return new Locale(parts[0], parts[1]);
        return new Locale(parts[0]);
    }

    private static double parsePrice(String priceStr, Locale locale) throws ParseException {
        NumberFormat nf = NumberFormat.getNumberInstance(locale);
        return nf.parse(priceStr).doubleValue();
    }

    public List<TravelOffer> getOffers() {
        return Collections.unmodifiableList(offers);
    }

    public List<String> getOffersDescriptionsList(String loc, String dateFormat) {
        Locale targetLocale = parseLocale(loc);
        DateTimeFormatter dtf = DateTimeFormatter.ofPattern(dateFormat);

        return offers.stream().map(offer -> {
            String country  = translateCountry(offer.country, offer.sourceLocale, targetLocale);
            String dep      = offer.departure.format(dtf);
            String ret      = offer.returnDate.format(dtf);
            String place    = translatePlace(offer.placeKey, targetLocale);
            String price    = formatPrice(offer.price, targetLocale);
            return country + " " + dep + " " + ret + " " + place + " " + price + " " + offer.currency;
        }).collect(Collectors.toList());
    }

    static String translateCountry(String name, Locale srcLocale, Locale targetLocale) {
        for (String code : Locale.getISOCountries()) {
            Locale loc = new Locale("", code);
            if (loc.getDisplayCountry(srcLocale).equalsIgnoreCase(name)) {
                return loc.getDisplayCountry(targetLocale);
            }
        }
        return name;
    }

    private static String translatePlace(String placeKey, Locale targetLocale) {
        String lang = targetLocale.getLanguage();
        Map<String, String> labels = PLACE_LABELS.getOrDefault(lang, PLACE_LABELS.get("en"));
        return labels.getOrDefault(placeKey, placeKey);
    }

    private static String formatPrice(double price, Locale locale) {
        NumberFormat nf = NumberFormat.getNumberInstance(locale);
        nf.setMinimumFractionDigits(1);
        nf.setMaximumFractionDigits(1);
        return nf.format(price);
    }
}
