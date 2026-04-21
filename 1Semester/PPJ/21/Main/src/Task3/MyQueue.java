public class MyQueue {
    private Node head;

    public void put(String value) {
        if (head == null) {
            head = new Node(value);
        } else {
            Node tmp = head;
            while (tmp.getNext() != null) {
                tmp = tmp.getNext();
            }
            tmp.setNext(new Node(value));
        }
    }

    public String get() {
        if (head != null) {
            Node tmp = head;
            head = head.getNext();
            return tmp.getValue();
        }
        return null;
    }
    
    public boolean isEmpty() {
        return head == null;
    }
}