package task2;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.function.Function;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Main {
    public static void main(String[] args) {
        Function<String, List<String>> flines = path -> {
            try {
                return Files.readAllLines(Path.of(path));
            } catch (IOException e) {
                throw new RuntimeException(e);
            }
        };

        Function<List<String>, String> join = lines -> String.join("", lines);

        Function<String, List<Integer>> collectInts = text -> {
            Matcher matcher = Pattern.compile("\\d+").matcher(text);
            List<Integer> list = new ArrayList<>();
            while (matcher.find()) {
                list.add(Integer.parseInt(matcher.group()));
            }
            return list;
        };

        Function<List<Integer>, Integer> sum = ints -> ints.stream().mapToInt(Integer::intValue).sum();

        String fname = System.getProperty("user.home") + "/LamComFile.txt";
        InputConverter<String> fileConv = new InputConverter<>(fname);
        List<String> lines = fileConv.convertBy(flines);
        String text = fileConv.convertBy(flines, join);
        List<Integer> ints = fileConv.convertBy(flines, join, collectInts);
        Integer sumints = fileConv.convertBy(flines, join, collectInts, sum);

        System.out.println(lines);
        System.out.println(text);
        System.out.println(ints);
        System.out.println(sumints);

        List<String> arglist = Arrays.asList(args);
        InputConverter<List<String>> slistConv = new InputConverter<>(arglist);
        sumints = slistConv.convertBy(join, collectInts, sum);
        System.out.println(sumints);
    }
}
