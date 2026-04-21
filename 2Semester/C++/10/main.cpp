#include <SFML/Graphics.hpp>
#include <vector>
#include <cmath>
#include <cstdlib>
#include <ctime>

// task 1 - create SFML window with rotating circle around sides
void problem1() {
    sf::RenderWindow window(sf::VideoMode(800, 600), "Problem 1 - Rotating Circle");
    
    sf::CircleShape circle(20.f);
    circle.setFillColor(sf::Color::Blue);
    
    float angle = 0.f;
    float radius = 250.f;
    sf::Vector2f center(400.f, 300.f);
    
    while (window.isOpen()) {
        sf::Event event;
        while (window.pollEvent(event)) {
            if (event.type == sf::Event::Closed)
                window.close();
            
            if (event.type == sf::Event::MouseButtonPressed) {
                if (event.mouseButton.button == sf::Mouse::Left) {
                    if (circle.getFillColor() == sf::Color::Blue) {
                        circle.setFillColor(sf::Color::Yellow);
                    } else {
                        circle.setFillColor(sf::Color::Blue);
                    }
                }
            }
        }
        
        angle += 0.02f;
        if (angle > 2 * 3.14159f) {
            angle -= 2 * 3.14159f;
        }
        
        float x = center.x + radius * std::cos(angle);
        float y = center.y + radius * std::sin(angle);
        
        circle.setPosition(x - circle.getRadius(), y - circle.getRadius());
        
        window.clear(sf::Color::White);
        window.draw(circle);
        window.display();
    }
}

// task 2 - add mouse click circle duplication
void problem2() {
    sf::RenderWindow window(sf::VideoMode(800, 600), "Problem 2 - Click to Multiply");
    
    sf::CircleShape circle(20.f);
    circle.setFillColor(sf::Color::Blue);
    circle.setPosition(400.f - 20.f, 300.f - 20.f);
    
    std::vector<sf::CircleShape> circles;
    circles.push_back(circle);
    
    while (window.isOpen()) {
        sf::Event event;
        while (window.pollEvent(event)) {
            if (event.type == sf::Event::Closed)
                window.close();
            
            if (event.type == sf::Event::MouseButtonPressed) {
                if (event.mouseButton.button == sf::Mouse::Left) {
                    sf::CircleShape newCircle(20.f);
                    newCircle.setFillColor(sf::Color(
                        rand() % 256,
                        rand() % 256,
                        rand() % 256
                    ));
                    newCircle.setPosition(
                        static_cast<float>(event.mouseButton.x - 20),
                        static_cast<float>(event.mouseButton.y - 20)
                    );
                    circles.push_back(newCircle);
                }
            }
        }
        
        window.clear(sf::Color::White);
        for (const auto& c : circles) {
            window.draw(c);
        }
        window.display();
    }
}

// task 3 - create window with arbitrary shape object using Sprite class
void problem3() {
    sf::RenderWindow window(sf::VideoMode(800, 600), "Problem 3 - Sprite Object");
    
    sf::Texture texture;
    if (!texture.create(100, 100)) {
        return;
    }
    
    sf::Uint8* pixels = new sf::Uint8[100 * 100 * 4];
    for (int i = 0; i < 100 * 100 * 4; i += 4) {
        pixels[i] = 100;
        pixels[i + 1] = 200;
        pixels[i + 2] = 100;
        pixels[i + 3] = 255;
    }
    texture.update(pixels);
    delete[] pixels;
    
    sf::Sprite sprite;
    sprite.setTexture(texture);
    sprite.setPosition(350.f, 250.f);
    
    float velocityX = 2.f;
    float velocityY = 1.5f;
    
    while (window.isOpen()) {
        sf::Event event;
        while (window.pollEvent(event)) {
            if (event.type == sf::Event::Closed)
                window.close();
            
            if (event.type == sf::Event::MouseButtonPressed) {
                if (event.mouseButton.button == sf::Mouse::Left) {
                    sf::FloatRect bounds = sprite.getGlobalBounds();
                    if (bounds.contains(
                        static_cast<float>(event.mouseButton.x),
                        static_cast<float>(event.mouseButton.y))) {
                        
                        sprite.move(0.f, 50.f);
                    }
                }
            }
        }
        
        sprite.move(velocityX, velocityY);
        
        sf::FloatRect bounds = sprite.getGlobalBounds();
        if (bounds.left <= 0 || bounds.left + bounds.width >= 800) {
            velocityX = -velocityX;
        }
        if (bounds.top <= 0 || bounds.top + bounds.height >= 600) {
            velocityY = -velocityY;
        }
        
        window.clear(sf::Color::White);
        window.draw(sprite);
        window.display();
    }
}

int main() {
    srand(static_cast<unsigned>(time(0)));
    
    std::cout << "Choose problem (1, 2, or 3): ";
    int choice;
    std::cin >> choice;
    
    switch (choice) {
        case 1:
            problem1();
            break;
        case 2:
            problem2();
            break;
        case 3:
            problem3();
            break;
        default:
            std::cout << "Invalid choice" << std::endl;
            break;
    }
    
    return 0;
}