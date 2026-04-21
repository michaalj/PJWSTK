package zad1;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.CharBuffer;
import java.nio.channels.FileChannel;
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.nio.file.attribute.BasicFileAttributes;

public class Futil {
    public static void processDir(String nazwaKatalogu, String plikZwynikiemKoncowyk) {

        Path sciezkaDoKatalogu = Paths.get(nazwaKatalogu);
        Path sciezkaDoPlikuWynikuKoncowego = Paths.get(plikZwynikiemKoncowyk);

        Charset kodowanie = Charset.forName("Cp1250"),
                przejscieNaUTF8 = StandardCharsets.UTF_8;

        try {
            FileChannel outChannel = FileChannel.open(sciezkaDoPlikuWynikuKoncowego, StandardOpenOption.WRITE,
                    StandardOpenOption.CREATE, StandardOpenOption.TRUNCATE_EXISTING);

            Files.walkFileTree(sciezkaDoKatalogu, new SimpleFileVisitor<Path>() {
                public FileVisitResult visitFile(Path plik, BasicFileAttributes basicFileAttributes) throws IOException {
                    FileChannel inChannel = FileChannel.open(plik);
                    ByteBuffer byteBuffer = ByteBuffer.allocateDirect((int)inChannel.size());
                    inChannel.read(byteBuffer);
                    byteBuffer.flip();
                    CharBuffer charBuffer = kodowanie.decode(byteBuffer);
                    ByteBuffer outbyteBuffer = przejscieNaUTF8.encode(charBuffer);
                    while (outbyteBuffer.hasRemaining()) {
                        outChannel.write(outbyteBuffer);
                    }
                    byteBuffer.clear();
                    inChannel.close();
                    return FileVisitResult.CONTINUE;
                }
            });
            outChannel.close();
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}