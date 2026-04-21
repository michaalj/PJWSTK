import MyConstraint.Concert;
import MyConstraint.NotEnoughSleepException;
import MyConstraint.Pianist;
import Ordered.Artist;
import Ordered.Exhibition;
import Subset.Footballer;
import Subset.Team;
import UniqueAttribute.Gate;
import UniqueAttribute.Terminal;

import java.time.LocalDate;

public class Main {
    public static void main(String[] args) {

        System.out.println("\n--- 1. Test {unique} constraint  ---");
        Terminal t1 = null;
        try {
            t1 = new Terminal(1);
            System.out.println("UniqueAttribute.Terminal created: " + t1);
            Terminal t2 = new Terminal(2);
            System.out.println("UniqueAttribute.Terminal created: " + t2);

            System.out.println("Attempting to create terminal with existing ID (1). ");
            Terminal t3 = new Terminal(1);
            System.out.println("Created terminal with duplicate ID!");

        } catch (Exception e) {
            System.out.println("Expected exception: " + e.getMessage());
        }

        System.out.println("Current UniqueAttribute.Terminal Extent: " + Terminal.getExtent().size() + " elements");
        Terminal.getExtent().forEach(System.out::println);


        System.out.println("\n--- 2. Attribute Constraint (UniqueAttribute.Gate - Status) ---");
        Gate g1 = null;
        try {
            g1 = new Gate("G01", "free");
            System.out.println("UniqueAttribute.Gate created: " + g1);

            System.out.println("Attempting to set valid status 'occupied'. ");
            g1.setStatus("occupied");
            System.out.println(g1.getStatus());

            System.out.println("Attempting to set invalid status 'repair'. ");
            g1.setStatus("repair");
            System.out.println("Set invalid gate status!");

        } catch (Exception e) {
            System.out.println("Expected exception: " + e.getMessage());
            if (g1 != null) {
                System.out.println("UniqueAttribute.Gate status remained unchanged: " + g1.getStatus());
            }
        }

        System.out.println("Current UniqueAttribute.Gate Extent: " + Gate.getExtent().size() + " elements");
        Gate.getExtent().forEach(System.out::println);

        System.out.println("\n--- 3. Test {subset} constraint ---");

        Footballer vini = new Footballer("Vinicius Junior");
        Footballer kiwior = new Footballer("Jakub Kiwior");
        Team real = new Team("Real Madrid");
        Team arsenal = new Team("Arsenal FC");

        System.out.println("\nFootballers and teams created.");
        System.out.println("Subset.Footballer Extent: " + Footballer.getExtent());
        System.out.println("Subset.Team Extent: " + Team.getExtent());

        System.out.println("\nCase 1: Correct captain appointment");
        try {
            System.out.println("Step 1: Adding Vinicius to Real.");
            vini.joinTeam(real);
            System.out.println("Vinicius teams: " + vini.getTeams());
            System.out.println("Real footballers: " + real.getFootballers());

            System.out.println("Step 2: Appointing Vinicius as Real captain.");
            vini.becomeCaptain(real);
            System.out.println("Vinicius captain in: " + vini.getCaptainIn());
            System.out.println("Real captains: " + real.getCaptains());
            System.out.println("Vinicius became Real captain.");
        } catch (Exception e) {
            System.out.println("Unexpected exception: " + e.getMessage());
        }

        System.out.println("\nCase 2: Incorrect captain appointment attempt (not a member)");
        try {
            System.out.println("Attempting to appoint Kiwior as Real captain.");
            kiwior.becomeCaptain(real);
            System.out.println("Kiwior became Real captain.");
        } catch (Exception e) {
            System.out.println("Expected exception: " + e.getMessage());
            System.out.println("Kiwior captain in: " + kiwior.getCaptainIn());
            System.out.println("Real captains: " + real.getCaptains());
        }

        System.out.println("\nCase 3: Removing a team member who is captain");
        try {
            System.out.println("Step 1: Adding Kiwior to Arsenal.");
            kiwior.joinTeam(arsenal);
            System.out.println("Step 2: Appointing Kiwior as Arsenal captain.");
            kiwior.becomeCaptain(arsenal);
            System.out.println("Kiwior teams: " + kiwior.getTeams());
            System.out.println("Kiwior captain in: " + kiwior.getCaptainIn());
            System.out.println("Arsenal footballers: " + arsenal.getFootballers());
            System.out.println("Arsenal captains: " + arsenal.getCaptains());

            System.out.println("\nStep 3: Removing Kiwior from Arsenal.");
            arsenal.removeFootballer(kiwior);

            System.out.println("Kiwior teams after removal: " + kiwior.getTeams());
            System.out.println("Kiwior captain in after removal: " + kiwior.getCaptainIn());
            System.out.println("Arsenal footballers after removal: " + arsenal.getFootballers());
            System.out.println("Arsenal captains after removal: " + arsenal.getCaptains());
            System.out.println("Removing Kiwior from Arsenal automatically removed his captaincy.");

        } catch (Exception e) {
            System.out.println("Unexpected exception during removal test: " + e.getMessage());
        }

        System.out.println("\n--- Final Extents ---");
        System.out.println("   Subset.Footballer Extent (" + Footballer.getExtent().size() + "):");
        Footballer.getExtent().forEach(p -> System.out.println("     " + p + ", Teams: " + p.getTeams() + ", Captain in: " + p.getCaptainIn()));
        System.out.println("   Subset.Team Extent (" + Team.getExtent().size() + "):");
        Team.getExtent().forEach(d -> System.out.println("     " + d + ", Footballers: " + d.getFootballers() + ", Captains: " + d.getCaptains()));

        System.out.println("\n--- {ordered} Constraint ---");

        Artist artist1 = new Artist("Mintnumber", "k0rzn");
        System.out.println("\nOrdered.Artist created: " + artist1.getFirstName() + " " + artist1.getLastName());

        System.out.println("\nAdding exhibitions to the artist in order:");
        Exhibition ex1 = new Exhibition("Colors of Nature", 2015);
        artist1.addExhibition(ex1);
        System.out.println("Added: " + ex1.getName());

        Exhibition ex2 = new Exhibition("Modern Abstractions", 2018);
        artist1.addExhibition(ex2);
        System.out.println("Added: " + ex2.getName());

        Exhibition ex3 = new Exhibition("Light and Shadow", 2022);
        artist1.addExhibition(ex3);
        System.out.println("Added: " + ex3.getName());

        System.out.println("\nChecking exhibition order:");
        artist1.showExhibitions();

        System.out.println("\n--- Custom Constraint (Pianist, sleep) ---");

        Pianist mozart = new Pianist("Wolfgang Amadeus", "Mozart");
        Pianist bach = new Pianist("Johann Sebastian", "Bach");
        Concert k1 = new Concert("Musikverein Vienna", LocalDate.of(1788, 5, 7));
        Concert k2 = new Concert("St. Thomas Church Leipzig", LocalDate.of(1740, 8, 15));

        System.out.println("\nPianists and concerts created:");
        System.out.println("Pianists: " + Pianist.getExtent());
        System.out.println("Concerts: " + Concert.getExtent());

        System.out.println("\n--- Test 1: MyConstraint.Pianist slept enough (>= 8h) ---");
        mozart.setHoursSleptLastNight(8.5);
        try {
            System.out.println(mozart.getLastName() + " plays concert '" + k1.getVenue());
            mozart.playConcert(k1);
            System.out.println(mozart.getLastName() + " was added to the concert.");
            System.out.println(mozart.getLastName() + " - concerts: " + mozart.getConcerts());
            System.out.println("MyConstraint.Concert '" + k1.getVenue() + "' - pianists: " + k1.getPianists());
        } catch (NotEnoughSleepException e) {
            System.out.println("Unexpected exception: " + e.getMessage());
        } catch (Exception e) {
            System.out.println("Other unexpected exception: " + e.getMessage());
        }

        System.out.println("\n--- Test 2: MyConstraint.Pianist didn't sleep enough (< 8h) ---");
        bach.setHoursSleptLastNight(6);
        try {
            System.out.println(bach.getLastName() + " plays concert '" + k2.getVenue());
            bach.playConcert(k2);
            System.out.println(bach.getLastName() + " was added to the concert despite lack of sleep!");
        } catch (NotEnoughSleepException e) {
            System.out.println("Expected exception: " + e.getMessage());
            System.out.println(bach.getLastName() + " - concerts: " + bach.getConcerts());
            System.out.println("MyConstraint.Concert '" + k2.getVenue() + "' - pianists: " + k2.getPianists());
        } catch (Exception e) {
            System.out.println("Other unexpected exception: " + e.getMessage());
        }

        System.out.println("\n--- Test 3: MyConstraint.Pianist sleeps more and tries again ---");
        bach.setHoursSleptLastNight(9);
        try {
            System.out.println(bach.getLastName() + " plays concert '" + k2.getVenue() + "' (after more sleep)");
            bach.playConcert(k2);
            System.out.println(bach.getLastName() + " was added to the concert.");
            System.out.println(bach.getLastName() + " - concerts: " + bach.getConcerts());
            System.out.println("MyConstraint.Concert '" + k2.getVenue() + "' - pianists: " + k2.getPianists());
        } catch (NotEnoughSleepException e) {
            System.out.println("Unexpected exception: " + e.getMessage());
        } catch (Exception e) {
            System.out.println("Other unexpected exception: " + e.getMessage());
        }

        System.out.println("\n--- Test 4: Canceling a concert ---");
        System.out.println(mozart.getLastName() + " cancels concert '" + k1.getVenue());
        mozart.cancelConcert(k1);
        System.out.println("MyConstraint.Concert canceled.");
        System.out.println(mozart.getLastName() + " - concerts: " + mozart.getConcerts());
        System.out.println("MyConstraint.Concert '" + k1.getVenue() + "' - pianists: " + k1.getPianists());

        System.out.println("\n--- Final Extents ---");
        System.out.println("MyConstraint.Pianist Extent (" + Pianist.getExtent().size() + "):");
        Pianist.getExtent().forEach(p -> System.out.println(p + ", Concerts: " + p.getConcerts()));
        System.out.println("MyConstraint.Concert Extent (" + Concert.getExtent().size() + "):");
        Concert.getExtent().forEach(k -> System.out.println(k + ", Pianists: " + k.getPianists()));

    }
}