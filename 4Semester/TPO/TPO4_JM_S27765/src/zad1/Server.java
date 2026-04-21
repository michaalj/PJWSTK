package zad1;

import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.ByteBuffer;
import java.nio.channels.SelectionKey;
import java.nio.channels.Selector;
import java.nio.channels.ServerSocketChannel;
import java.nio.channels.SocketChannel;
import java.nio.charset.Charset;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.Map;
import java.util.Set;

public class Server {
    private Selector selector;
    private Map<SocketChannel, Set<String>> subscriptions;
    private static Charset charset = Charset.forName("UTF-8");

    public Server(int port) throws IOException {
        ServerSocketChannel serverChannel = ServerSocketChannel.open();
        serverChannel.bind(new InetSocketAddress(port));
        serverChannel.configureBlocking(false);
        selector = Selector.open();
        serverChannel.register(selector, SelectionKey.OP_ACCEPT);
        subscriptions = new HashMap<>();
    }

    public void start() throws IOException {
        System.out.println("Server started...");

        while (true) {
            selector.select();
            Set<SelectionKey> selectedKeys = selector.selectedKeys();
            Iterator<SelectionKey> iter = selectedKeys.iterator();
            while (iter.hasNext()) {
                SelectionKey key = iter.next();
                if (key.isAcceptable()) {
                    accept(key);
                } else if (key.isReadable()) {
                    read(key);
                }
                iter.remove();
            }
        }

    }

    private void accept(SelectionKey key) throws IOException {
        ServerSocketChannel serverChannel = (ServerSocketChannel) key.channel();
        SocketChannel clientChannel = serverChannel.accept();
        clientChannel.configureBlocking(false);
        clientChannel.register(selector, SelectionKey.OP_READ);
        subscriptions.put(clientChannel, new HashSet<>());
        System.out.println("Connected to client: " + clientChannel);
    }

    private void read(SelectionKey key) throws IOException {
        SocketChannel clientChannel = (SocketChannel) key.channel();
        ByteBuffer buffer = ByteBuffer.allocate(1024);
        int read = clientChannel.read(buffer);
        if (read == -1) {
            subscriptions.remove(clientChannel);
            clientChannel.close();
            System.out.println("Disconnected from client: " + clientChannel);
            return;
        }
        buffer.flip();
        String message = charset.decode(buffer).toString().trim();
        processMessage(clientChannel, message);
    }

    private void processMessage(SocketChannel clientChannel, String message) throws IOException {
        String[] tokens = message.split(" ");
        switch (tokens[0]) {
            case "subscribe":
                if (tokens.length > 1 && subscriptions.containsKey(clientChannel)) {
                    subscriptions.get(clientChannel).add(tokens[1]);
                }
                break;
            case "unsubscribe":
                if (tokens.length > 1 && subscriptions.containsKey(clientChannel)) {
                    subscriptions.get(clientChannel).remove(tokens[1]);
                }
                break;
            case "publish":
                if (tokens.length > 2) {
                    broadcast(tokens[1], message.substring(message.indexOf(' ', 8) + 1));
                }
                break;
            case "remove":
                if (tokens.length > 1) {
                    removeTopic(tokens[1]);
                }
                break;
        }
    }

    private void removeTopic(String topic) throws IOException {
        for (Map.Entry<SocketChannel, Set<String>> entry : subscriptions.entrySet()) {
            if (entry.getValue().contains(topic)) {
                entry.getValue().remove(topic);
                ByteBuffer msgBuf = charset.encode("Topic removed: " + topic);
                entry.getKey().write(msgBuf);
            }
        }
    }

    private void broadcast(String topic, String message) throws IOException {
        ByteBuffer msgBuf = charset.encode("News on " + topic + ": " + message);
        for (Map.Entry<SocketChannel, Set<String>> entry : subscriptions.entrySet()) {
            if (entry.getValue().contains(topic)) {
                entry.getKey().write(msgBuf);
                msgBuf.rewind();
            }
        }
    }

    public static void main(String[] args) {
        try {
            new Server(12345).start();
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
