package zad1;
import java.io.*;
import java.net.*;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

import static java.lang.System.out;

class ServerGlowny {
    public static void main(String[] args)
    {
        ServerSocket server = null;
        ConcurrentHashMap<String, Integer> languagePorts = new ConcurrentHashMap<>();

        try {
            server = new ServerSocket(1234);
            server.setReuseAddress(true);

            while (true) {
                Socket client = server.accept();

                out.println("New client connected: "
                        + client.getInetAddress()
                        .getHostAddress());

                ClientHandler clientSock
                        = new ClientHandler(client, languagePorts);

                new Thread(clientSock).start();
            }
        }
        catch (IOException e) {
            e.printStackTrace();
        }
        finally {
            if (server != null) {
                try {
                    server.close();
                }
                catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    private static class ClientHandler implements Runnable {
        private final Socket clientSocket;
        ConcurrentHashMap<String, Integer> languagePorts;

        public ClientHandler(Socket socket, ConcurrentHashMap<String, Integer> languagePorts)
        {
            this.clientSocket = socket;
            this.languagePorts = languagePorts;
        }

        public void processLanguageServerRegistration(String[] params) {
            String languageCode = params[0];
            String serverPort = params[1];
            languagePorts.put(languageCode, Integer.parseInt(serverPort));
            System.out.println("Language server registered:");
            for (Map.Entry<String, Integer> entry : languagePorts.entrySet()) {
                System.out.println("Language code: " + entry.getKey() + ", port: " + entry.getValue());
            }
        }

        public void processClientRequest(String[] params, PrintWriter out) {
            String word = params[0];
            String languageCode = params[1];
            String targetPort = params[2];
            System.out.println("Received request from client: " + word + " ; " + languageCode + " ; " + targetPort);
            Integer portNumber = languagePorts.get(languageCode);
            if (portNumber == null) {
                out.println("Unknown language code.");
            } else {
                out.println("");
                try (Socket socket = new Socket("localhost", portNumber)) {

                    PrintWriter printWriter = new PrintWriter(
                            socket.getOutputStream(), true);

                    printWriter.println(word + ";" + clientSocket.getInetAddress().getHostAddress() + ";" + targetPort);
                    printWriter.flush();
                }
                catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }

        public void run()
        {
            PrintWriter out = null;
            BufferedReader in = null;
            try {
                out = new PrintWriter(
                        clientSocket.getOutputStream(), true);

                in = new BufferedReader(
                        new InputStreamReader(
                                clientSocket.getInputStream()));

                String line;
                while ((line = in.readLine()) != null) {

                    // format: <languageCode>;<word>;<targetPort> (3 params) or <languageCode>;<port> (2 params)
                    String[] params = line.split(";");
                    if (params.length == 3) {
                        processClientRequest(params, out);
                    } else if (params.length == 2) {
                        processLanguageServerRegistration(params);
                    } else {
                        System.out.println("Invalid number of parameters.");
                    }
                }
            }
            catch (IOException e) {
                e.printStackTrace();
            }
            finally {
                try {
                    if (out != null) {
                        out.close();
                    }
                    if (in != null) {
                        in.close();
                        clientSocket.close();
                    }
                }
                catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}
