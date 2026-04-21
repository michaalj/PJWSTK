public class Node {
    char ch;
    int frequency;
    Node left, right;

    Node(char ch, int frequency) {
        this.ch = ch;
        this.frequency = frequency;
        left = null;
        right = null;
    }

    Node(int frequency, Node left, Node right) {
        this.ch = '\0';
        this.frequency = frequency;
        this.left = left;
        this.right = right;
    }
}
