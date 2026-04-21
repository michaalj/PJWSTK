/**
 *
 *  @author Jarek Michał S27765
 *
 */

package zad1;


public interface Mapper<genTypeOne,genTypeSecond> {
    genTypeSecond map(genTypeOne element);
}
