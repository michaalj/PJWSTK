package zad1;

import java.util.ArrayList;
import java.util.List;
import java.util.function.Function;
import java.util.function.Predicate;

public class ListCreator<T> {

    private List<T> list;

    public ListCreator(List<T> list) {
        this.list = list;
    }

    public static <T> ListCreator<T> collectFrom(List<T> list1){
        return new ListCreator<>(list1);
    }

    public ListCreator<T> when(Predicate<T> predicate){
        List<T> result = new ArrayList<>();
        for (T item : list) {
            if (predicate.test(item)){
                result.add(item);
            }
        }
        list = result;
        return this;
    }

    public <R> List<R> mapEvery(Function<T,R> mapper){
        List<R> result = new ArrayList<>();
        for (T item : list) {
            result.add(mapper.apply(item));
        }
        return result;
    }
}
