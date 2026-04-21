import java.util.*;

public class Huffman {
    public Map<Character, String> buildHuffmanTree(String text) {
        Map<Character, Integer> frequencyMap = new HashMap<>();
        for (char ch : text.toCharArray()) {
            frequencyMap.put(ch, frequencyMap.getOrDefault(ch, 0) + 1);
        }

        PriorityQueue<Node> priorityQueue = new PriorityQueue<>(new Comparator<Node>() {
            @Override
            public int compare(Node n1, Node n2) {
                if (n1.frequency != n2.frequency) {
                    return n1.frequency - n2.frequency;
                }
                return n1.ch - n2.ch;
            }
        });

        for (Map.Entry<Character, Integer> entry : frequencyMap.entrySet()) {
            priorityQueue.add(new Node(entry.getKey(), entry.getValue()));
        }

        while (priorityQueue.size() > 1) {
            Node left = priorityQueue.poll();
            Node right = priorityQueue.poll();
            int sum = left.frequency + right.frequency;
            Node parent = new Node(sum, left, right);

            // swap so the alphabetically smaller character goes left
            if (left.ch > right.ch) {
                parent.left = right;
                parent.right = left;
            }

            priorityQueue.add(parent);
        }

        Node root = priorityQueue.peek();
        Map<Character, String> huffmanCode = new TreeMap<>();
        encode(root, "", huffmanCode);

        return huffmanCode;
    }

    private void encode(Node root, String str, Map<Character, String> huffmanCode) {
        if (root == null) {
            return;
        }

        if (root.left == null && root.right == null) {
            huffmanCode.put(root.ch, str);
        }

        encode(root.left, str + '0', huffmanCode);
        encode(root.right, str + '1', huffmanCode);
    }
}
