/**
 *
 *  @author Jarek Michał S27765
 *
 */

package zad1;


import java.util.ArrayList;
import java.util.List;

public class ListCreator<genTypeT> {
    private List<genTypeT> list;

    public ListCreator(List<genTypeT> list) {
        this.list = list;
    }

    public static <genTypeT> ListCreator<genTypeT> collectFrom(List<genTypeT> list){
        return new ListCreator<>(list);
    }

    public ListCreator<genTypeT> when(Selector<genTypeT> selector){
        List<genTypeT> filteredList = new ArrayList<>();
        for (genTypeT element: list) {
            if (selector.select(element)){
                filteredList.add(element);
            }
        }
        return new ListCreator<>(filteredList);
    }

    public <genTypeR> List<genTypeR> mapEvery(Mapper<genTypeT,genTypeR> mapper){
        List<genTypeR> mappedList = new ArrayList<>();
        for (genTypeT element : list){
            mappedList.add(mapper.map(element));
        }
        return mappedList;
    }

}
