package multiaspect;

public class Airplane {
    private String id;
    private String model;

    public enum RangeType { NONE, LONG_RANGE, SHORT_RANGE }
    private RangeType rangeType = RangeType.NONE;

    // LongRange attributes
    private Double fuelCapacity = null;
    private Integer maxHoursOfFlight = null;
    // ShortRange attributes
    private Integer turnAroundTimeMinutes = null;
    private Integer maxNumberOfFlightsPerDay = null;

    public Airplane(String id, String model) {
        this.id = id;
        this.model = model;
    }

    public String getId() {
        return id;
    }

    public String getModel() {
        return model;
    }

    public void setAsLongRange(double fuelCapacity, int maxHoursOfFlight) {
        this.rangeType = RangeType.LONG_RANGE;
        this.fuelCapacity = fuelCapacity;
        this.maxHoursOfFlight = maxHoursOfFlight;
        this.turnAroundTimeMinutes = null;
        this.maxNumberOfFlightsPerDay = null;
    }

    public void setAsShortRange(int turnAroundTimeMinutes, int maxNumberOfFlightsPerDay) {
        this.rangeType = RangeType.SHORT_RANGE;
        this.turnAroundTimeMinutes = turnAroundTimeMinutes;
        this.maxNumberOfFlightsPerDay = maxNumberOfFlightsPerDay;
        this.fuelCapacity = null;
        this.maxHoursOfFlight = null;
    }

    public Double getFuelCapacity() {
        if (this.rangeType == RangeType.LONG_RANGE) {
            return fuelCapacity;
        }
        return null;
    }

    public Integer getMaxHoursOfFlight() {
        if (this.rangeType == RangeType.LONG_RANGE) {
            return maxHoursOfFlight;
        }
        return null;
    }

    public Integer getTurnAroundTimeMinutes() {
        if (this.rangeType == RangeType.SHORT_RANGE) {
            return turnAroundTimeMinutes;
        }
        return null;
    }

    public Integer getMaxNumberOfFlightsPerDay() {
        if (this.rangeType == RangeType.SHORT_RANGE) {
            return maxNumberOfFlightsPerDay;
        }
        return null;
    }

    public RangeType getRangeType() {
        return rangeType;
    }

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder("Airplane [ id='" + id + "', model='" + model + "'");
        if (this.rangeType == RangeType.LONG_RANGE) {
            sb.append(", range=LongRange");
            sb.append(", fuelCapacity=").append(fuelCapacity);
            sb.append(", maxHoursOfFlight=").append(maxHoursOfFlight);
        } else if (this.rangeType == RangeType.SHORT_RANGE) {
            sb.append(", range=ShortRange");
            sb.append(", turnAroundTime=").append(turnAroundTimeMinutes);
            sb.append(", maxFlightsPerDay=").append(maxNumberOfFlightsPerDay);
        }
        return sb.toString();
    }
}
