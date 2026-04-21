import java.util.*;
import java.util.function.BiConsumer;
import java.util.function.Function;

public class XList<T> extends ArrayList<T> {

    public XList(Collection<T> collection) {
        super(collection);
    }

    public XList(T... elements) {
        super(Arrays.asList(elements));
    }

    public static <R> XList<R> of(Collection<R> elements) {
        return new XList<>(elements);
    }

    public static <R> XList<R> of(R... elements) {
        return new XList<>(elements);
    }

    public static XList<String> charsOf(String str) {
        return new XList<>(Arrays.asList(str.split("")));
    }

    public static XList<String> tokensOf(String str) {
        return new XList<>(Arrays.asList(str.split("\\s+")));
    }

    public static XList<String> tokensOf(String str, String separator) {
        return new XList<>(Arrays.asList(str.split(separator)));
    }

    public XList<T> union(Collection<T> collection) {
        XList<T> result = new XList<>(this);
        result.addAll(collection);
        return result;
    }

    public XList<T> diff(Collection<T> collection) {
        XList<T> result = new XList<>(this);
        result.removeAll(collection);
        return result;
    }

    public XList<T> unique() {
        XList<T> result = new XList<>();
        for (T element : this) {
            if (!result.contains(element)) {
                result.add(element);
            }
        }
        return result;
    }

    public <R> XList<R> collect(Function<T, R> function) {
        XList<R> result = new XList<>();
        for (T element : this) {
            result.add(function.apply(element));
        }
        return result;
    }

    public String join(String separator) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < this.size(); i++) {
            sb.append(this.get(i));
            if (i != this.size() - 1) {
                sb.append(separator);
            }
        }
        return sb.toString();
    }

    public String join() {
        return join("");
    }

    public void forEachWithIndex(BiConsumer<T, Integer> consumer) {
        int i = 0;
        while (i < this.size()) {
            consumer.accept(this.get(i), i);
            i++;
        }
    }

    @SuppressWarnings({"unchecked", "rawtypes"})
    public XList<XList> combine() {
        List<Collection> collections = (List<Collection>) (List<?>) this;
        return combineCollections(collections);
    }

    @SuppressWarnings({"unchecked", "rawtypes"})
    private static XList<XList> combineCollections(List<Collection> collections) {
        XList<XList> result = new XList<>();
        if (collections.isEmpty()) {
            result.add(new XList<>());
            return result;
        }
        Collection last = collections.get(collections.size() - 1);
        List<Collection> rest = new ArrayList<>(collections.subList(0, collections.size() - 1));
        XList<XList> subCombos = combineCollections(rest);
        for (Object elem : last) {
            for (XList combo : subCombos) {
                XList newCombo = new XList<>(combo);
                newCombo.add(elem);
                result.add(newCombo);
            }
        }
        return result;
    }
}
