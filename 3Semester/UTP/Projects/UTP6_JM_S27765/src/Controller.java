import javax.script.*;
import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.lang.reflect.Field;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.*;

public class Controller {

    private final ScriptEngineManager manager;
    private final ScriptEngine engine;
    private final String modelName;

    private Class<?> modelClass;
    private Object model;
    private Field[] fields;

    private final Map<String, double[]> dataMap = new HashMap<>();
    private final Map<String, double[]> resultDataMap = new LinkedHashMap<>();

    private int size = 0;
    private int LL;

    public Controller(String modelName) {
        this.modelName = modelName;
        findClass();
        manager = new ScriptEngineManager();
        engine = manager.getEngineByName("groovy");
    }

    private void findClass() {
        try {
            modelClass = Class.forName(modelName);
            model = modelClass.newInstance();
            fields = modelClass.getDeclaredFields();
        } catch (ClassNotFoundException e) {
            System.out.println("Model not found: " + modelName);
        } catch (IllegalAccessException | InstantiationException e) {
            e.printStackTrace();
        }
    }

    private void writeModelFields() {
        for (Field field : fields) {
            if (!field.isAnnotationPresent(Bind.class)) continue;
            field.setAccessible(true);
            try {
                if (field.getName().equals("LL")) {
                    field.set(model, LL);
                } else {
                    field.set(model, dataMap.get(field.getName()));
                }
            } catch (IllegalAccessException e) {
                e.printStackTrace();
            }
        }
    }

    private void readModelFields() {
        for (Field field : fields) {
            if (!field.isAnnotationPresent(Bind.class) || field.getName().equals("LL")) continue;
            field.setAccessible(true);
            try {
                resultDataMap.put(field.getName(), (double[]) field.get(model));
            } catch (IllegalAccessException e) {
                e.printStackTrace();
            }
        }
    }

    public Controller readDataFrom(String path) {
        try (BufferedReader reader = new BufferedReader(new FileReader(path))) {
            String line;
            while ((line = reader.readLine()) != null) {
                String[] parts = line.split("\\s+");
                if (parts[0].equals("LATA")) {
                    size = parts.length - 1;
                }
                double[] values = new double[size];
                for (int i = 1; i <= size; i++) {
                    if (i < parts.length) {
                        values[i - 1] = Double.parseDouble(parts[i]);
                    } else {
                        values[i - 1] = values[i - 2];
                    }
                }
                dataMap.put(parts[0], values);
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        resultDataMap.put("LATA", dataMap.get("LATA"));
        LL = size;
        return this;
    }

    public Controller runModel() {
        writeModelFields();
        try {
            Method run = modelClass.getDeclaredMethod("run");
            run.setAccessible(true);
            run.invoke(model);
        } catch (NoSuchMethodException e) {
            System.out.println("No run() method in model: " + modelName);
        } catch (IllegalAccessException | InvocationTargetException e) {
            e.printStackTrace();
        }
        readModelFields();
        return this;
    }

    public void runScriptFromFile(String path) {
        try {
            String script = new String(Files.readAllBytes(Paths.get(path)));
            runScript(script);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    private void runScript(String script) {
        engine.put("LL", LL);
        for (Map.Entry<String, double[]> entry : resultDataMap.entrySet()) {
            engine.put(entry.getKey(), entry.getValue());
        }
        try {
            engine.eval(script);
        } catch (ScriptException e) {
            System.out.println("Script error: " + e.getMessage());
        }
        captureScriptBindings();
    }

    private void captureScriptBindings() {
        ScriptContext ctx = engine.getContext();
        for (Integer scope : ctx.getScopes()) {
            Bindings bindings = ctx.getBindings(scope);
            for (String key : bindings.keySet()) {
                Object value = bindings.get(key);
                if (value != null && !resultDataMap.containsKey(key) && !key.equals("LL")
                        && value.getClass().toString().equals("class [D")) {
                    resultDataMap.put(key, (double[]) value);
                }
            }
        }
    }

    public String getResultsAsTsv() {
        StringBuilder sb = new StringBuilder();
        for (Map.Entry<String, double[]> entry : resultDataMap.entrySet()) {
            sb.append(entry.getKey());
            double[] values = entry.getValue();
            for (double v : values) {
                if (entry.getKey().equals("LATA")) {
                    String s = String.valueOf(v);
                    if (s.endsWith(".0")) s = s.substring(0, s.length() - 2);
                    sb.append("\t").append(s);
                } else {
                    sb.append("\t").append(v);
                }
            }
            sb.append("\n");
        }
        return sb.toString();
    }
}
