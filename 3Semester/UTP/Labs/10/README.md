# Lab 10 – JavaBeans Property Events

## Tasks

### Task 1 – Purchase Bean with Bounded & Constrained Properties
**Source:** `src/task1/`

`Purchase` is a JavaBean with three properties:
- `prod` – simple String property
- `data` – bounded property (fires `PropertyChangeEvent` on change)
- `price` – bounded **and** constrained property (fires `VetoableChangeEvent` first; rejects prices below 1000)

**Expected output:**
```
Purchase [prod=computer, data=no promotion, price=3000.0]
Change value of: data from: no promotion to: in promotion
Change value of: price from: 3000.0 to: 2000.0
Purchase [prod=computer, data=in promotion, price=2000.0]
Price change to: 500.0 not allowed
Purchase [prod=computer, data=in promotion, price=2000.0]
```

**Run:** Execute `task1.Main`

## Project Structure
```
src/
  task1/  – Purchase.java, Main.java
```
