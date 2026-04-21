package Subset;

import java.util.*;

public class Footballer {

    private static List<Footballer> extent = new ArrayList<>();

    private String lastName;
    Set<Team> teams = new HashSet<>();
    Set<Team> captainIn = new HashSet<>();

    public Footballer(String lastName) {
        if (lastName == null || lastName.trim().isEmpty()) {
            throw new IllegalArgumentException("Subset.Footballer's last name cannot be empty.");
        }
        this.lastName = lastName;
        extent.add(this);
    }

    public String getLastName() {
        return lastName;
    }

    public static List<Footballer> getExtent() {
        return Collections.unmodifiableList(extent);
    }

    public void delete() {
        Set<Team> teamsToLeave = new HashSet<>(this.teams);
        for (Team t : teamsToLeave) {
            this.leaveTeam(t);
        }
        Set<Team> captainciesToResign = new HashSet<>(this.captainIn);
        for (Team t : captainciesToResign) {
            this.resignCaptaincy(t);
        }
        extent.remove(this);
    }

    public Set<Team> getTeams() {
        return teams;
    }

    public void joinTeam(Team t) {
        if (t == null) {
            throw new IllegalArgumentException("Subset.Team cannot be null.");
        }
        if (!teams.contains(t)) {
            teams.add(t);
            t.addFootballer(this);
        }
    }

    public void leaveTeam(Team t) {
        if (t == null) {
            throw new IllegalArgumentException("Subset.Team cannot be null.");
        }
        if (teams.contains(t)) {
            if (captainIn.contains(t)) {
                resignCaptaincy(t);
            }
            teams.remove(t);
            t.removeFootballer(this);
        }
    }

    public Set<Team> getCaptainIn() {
        return captainIn;
    }

    public void becomeCaptain(Team t) throws Exception {
        if (t == null) {
            throw new IllegalArgumentException("Subset.Team cannot be null.");
        }
        if (!teams.contains(t)) {
            throw new Exception("Subset.Footballer " + lastName + " must first belong to the team " + t.getName() + " to become its captain.");
        }
        if (!captainIn.contains(t)) {
            captainIn.add(t);
            t.addCaptain(this);
        }
    }

    public void resignCaptaincy(Team t) {
        if (t == null) {
            throw new IllegalArgumentException("Subset.Team cannot be null.");
        }
        if (captainIn.contains(t)) {
            captainIn.remove(t);
            t.removeCaptain(this);
        }
    }

    @Override
    public String toString() {
        return "Subset.Footballer{" + "lastName='" + lastName + '\'' + '}';
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Footballer footballer = (Footballer) o;
        return Objects.equals(lastName, footballer.lastName);
    }

    @Override
    public int hashCode() {
        return Objects.hash(lastName);
    }
}