package Task1;

public class MobilePhone extends Phone {
    private String[] callHistory;
    private int index;

    public MobilePhone(String communicationInterface, String color) {
        super(communicationInterface, color);
        callHistory = new String[10];
        index = 0;
    }

    public String[] getCallHistory() {
        return callHistory;
    }

    @Override
    public void call(String number) {
        super.call(number);
        
        if (index > 9) {
            index = 0;
        }
        callHistory[index++] = number;
    }

    @Override
    public void displayCallHistory() {
        for (String s : callHistory) {
            if (s != null) {
                System.out.println(s);
            }
        }
    }

    @Override
    public String toString() {
        return "MobilePhone " + getCommunicationInterface() + " " + getColor();
    }
}