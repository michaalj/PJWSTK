package Subset;

import java.util.*;

public class Team {

    private static List<Team> extent = new ArrayList<>();

    private String name;
    Set<Footballer> footballers = new HashSet<>();
    Set<Footballer> captains = new HashSet<>();

    public Team(String name) {
        if (name == null || name.trim().isEmpty()) {
            throw new IllegalArgumentException("Subset.Team name cannot be empty.");
        }
        this.name = name;
        extent.add(this);
    }

    public String getName() {
        return name;
    }

    public static List<Team> getExtent() {
        return extent;
    }

    public void delete() {
        Set<Footballer> footballersToRemove = new HashSet<>(this.footballers);
        for(Footballer f : footballersToRemove) {
            this.removeFootballer(f);
        }
        Set<Footballer> captainsToRemove = new HashSet<>(this.captains);
        for(Footballer capitan : captainsToRemove) {
            this.removeCaptain(capitan);
        }
        extent.remove(this);
    }

    public Set<Footballer> getFootballers() {
        return footballers;
    }

    public void addFootballer(Footballer f) {
        if (f == null) {
            throw new IllegalArgumentException("Subset.Footballer cannot be null.");
        }
        if (!footballers.contains(f)) {
            footballers.add(f);
            f.joinTeam(this);
        }
    }

    public void removeFootballer(Footballer f) {
        if (f == null) {
            throw new IllegalArgumentException("Subset.Footballer cannot be null.");
        }
        if (footballers.contains(f)) {
            if (captains.contains(f)) {
                removeCaptain(f);
            }
            footballers.remove(f);
            f.leaveTeam(this);
        }
    }

    public Set<Footballer> getCaptains() {
        return captains;
    }

    public void addCaptain(Footballer f) throws Exception {
        if (f == null) {
            throw new IllegalArgumentException("Subset.Footballer cannot be null.");
        }
        if (!footballers.contains(f)) {
            throw new Exception("Subset.Footballer " + f.getLastName() + " cannot be captain of team " + name + " they are not playing in.");
        }
        if (!captains.contains(f)) {
            captains.add(f);
            f.becomeCaptain(this);
        }
    }

    public void removeCaptain(Footballer f) {
        if (f == null) {
            throw new IllegalArgumentException("Subset.Footballer cannot be null.");
        }
        if (captains.contains(f)) {
            captains.remove(f);
            f.resignCaptaincy(this);
        }
    }

    @Override
    public String toString() {
        return "Subset.Team{" + "name='" + name + '\'' + '}';
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Team team = (Team) o;
        return Objects.equals(name, team.name);
    }

    @Override
    public int hashCode() {
        return Objects.hash(name);
    }
}