public class Main {
    public static void main(String[] args) {

        Singer s1 = new Singer("Eminem") {
            @Override
            public String sing() {
                return "You own it, you better never let it go";
            }
        };

        Singer s2 = new Singer("Eagles") {
            @Override
            public String sing() {
                return "Hotel California";
            }
        };

        Singer s3 = new Singer("Dżem") {
            @Override
            public String sing() {
                return "Chwila, która trwa może być najlepszą z Twoich chwil...";
            }
        };

        Singer[] sp = {s1, s2, s3};

        for (Singer s : sp) {
            System.out.println(s);
        }

        System.out.println("\n" + Singer.loudest(sp));
    }
}