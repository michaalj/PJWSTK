package task1;

import java.awt.event.MouseEvent;
import java.awt.event.MouseListener;

@FunctionalInterface
public interface MousePressListener extends MouseListener {
    void trigger(MouseEvent e);

    @Override
    default void mouseClicked(MouseEvent e) { trigger(e); }

    @Override
    default void mouseEntered(MouseEvent e) { trigger(e); }

    @Override
    default void mouseExited(MouseEvent e) { trigger(e); }

    @Override
    default void mousePressed(MouseEvent e) {}

    @Override
    default void mouseReleased(MouseEvent e) {}
}
