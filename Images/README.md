# Smart Room Light

A Verilog-based **smart room lighting controller** implemented as a **2-state Moore Finite State Machine (FSM)**. The system monitors an 8-bit sensor value and automatically switches the room light ON or OFF depending on a configurable threshold.

## Overview

The Smart Room Light controller models a simple automated lighting system using digital logic.

An 8-bit `sensor_value` is continuously compared against a configurable `THRESHOLD`.

* When the sensor value is **below the threshold**, the system considers the room dark and turns the light **ON**.
* When the sensor value is **greater than or equal to the threshold**, the system considers the room sufficiently bright and turns the light **OFF**.

The controller is implemented as a **Moore FSM**, meaning the `light` output depends only on the current FSM state.

## System Concept

![Smart Room Light_System](Images/block_struct.png)

The sensor provides an 8-bit digital representation of the ambient condition. The FSM processes this value and controls the room light accordingly.

## FSM Architecture

The controller consists of two states:

![FSM State Diagram](Images/state_diagram.png)

### State Description

| State       | `light` | Condition to remain / transition             |
| ----------- | ------: | -------------------------------------------- |
| `LIGHT_OFF` |       0 | Remains OFF when `sensor_value >= THRESHOLD` |
| `LIGHT_ON`  |       1 | Remains ON when `sensor_value < THRESHOLD`   |

The default state is `LIGHT_OFF`.

The FSM also includes an asynchronous active-high reset. When `rst` is asserted, the controller immediately returns to `LIGHT_OFF`.

## RTL Design

The main module is:

```verilog
smart_room_light_fsm
```

### Parameters

| Parameter   | Width | Default | Description                                |
| ----------- | ----: | ------: | ------------------------------------------ |
| `THRESHOLD` | 8-bit |   `100` | Sensor threshold used to control the light |

The threshold is parameterized, allowing the switching point to be changed without modifying the FSM logic.

### Inputs

| Signal         | Width | Description                    |
| -------------- | ----: | ------------------------------ |
| `clk`          |     1 | System clock                   |
| `rst`          |     1 | Active-high asynchronous reset |
| `sensor_value` |     8 | Digital sensor reading         |

### Output

| Signal  | Width | Description               |
| ------- | ----: | ------------------------- |
| `light` |     1 | Room light control output |

## State Transition Logic

The controller follows this decision logic:

```text
if sensor_value < THRESHOLD
        ↓
   LIGHT_ON

if sensor_value >= THRESHOLD
        ↓
   LIGHT_OFF
```

With the default threshold:

```text
THRESHOLD = 100
```

the behavior is:

| Sensor Value | FSM State   | Light |
| -----------: | ----------- | ----: |
|         0–99 | `LIGHT_ON`  |    ON |
|      100–255 | `LIGHT_OFF` |   OFF |

## Project Structure

```text
Smart_Room_Light/
│
├── smart_room_light.v       # Main Verilog RTL
├── tb.v                     # Verilog testbench
│
└── Images/
    ├── block_truct.png       # Smart room concept
    ├── state_diagram.png     # FSM state diagram
    ├── sim_waveform_1.png            # Simulation waveform
    ├── sim_waveform_2.png            # Simulation waveform
    ├── sim_waveform_3.png            # Simulation waveform
    └── sim-waveform_4.png            # Simulation waveform
```


## Verification

A Verilog testbench was developed to verify the FSM under different sensor conditions.

The testbench generates a **10 ns clock period** and applies different sensor values around the configured threshold.

### Test Cases

| Test Case           | Sensor Value | Expected Light |
| ------------------- | -----------: | -------------: |
| Reset / Bright Room |          180 |            OFF |
| Bright Room         |          180 |            OFF |
| Getting Dark        |           90 |             ON |
| Very Dark           |           20 |             ON |
| Bright Again        |          160 |            OFF |
| Near Threshold      |          101 |            OFF |
| Below Threshold     |           99 |             ON |
| Above Threshold     |          120 |            OFF |

The test cases specifically verify the behavior on **both sides of the threshold**, including values very close to it.

## Simulation

The design can be simulated using a Verilog simulator such as **Icarus Verilog**.

Compile the RTL and testbench:

```bash
iverilog -o smart_room_light_tb smart_room_light.v tb.v
```

Run the simulation:

```bash
vvp smart_room_light_tb
```

The testbench generates a VCD waveform file:

```text
waveform.vcd
```

The waveform can then be viewed using **GTKWave**:

```bash
gtkwave waveform.vcd
```

## Simulation Results

### Bright Room

With:

```text
sensor_value = 180
```

the sensor value is above the threshold, so the FSM remains in `LIGHT_OFF`.

![Bright Room Simulation](Images/sim_waveform1.png)

### Getting Dark

With:

```text
sensor_value = 90
```

the sensor value falls below the threshold and the FSM transitions to `LIGHT_ON`.

![Getting Dark Simulation](Images/sim_waveform2.png)

### Very Dark

With:

```text
sensor_value = 20
```

the sensor remains below the threshold and the light stays ON.

![Very Dark Simulation](Images/sim_waveform3.png)

### Bright Again / Threshold Testing

When the sensor value rises above the threshold, the FSM transitions back to `LIGHT_OFF`.

The testbench also checks values immediately around the threshold:

```text
101 → OFF
99  → ON
120 → OFF
```

![Threshold Simulation](Images/sim_waveform4.png)

## Design Concepts Demonstrated

This project demonstrates several fundamental RTL and digital-design concepts:

* Finite State Machines (FSM)
* Moore FSM architecture
* Sequential logic
* Combinational next-state logic
* Asynchronous reset
* Parameterized RTL
* State encoding
* Verilog HDL
* RTL simulation
* Testbench development
* Waveform-based functional verification

## Future Improvements

The current design can be extended into a more complete smart-room controller by adding:

* PIR-based occupancy detection
* Multiple light zones
* Automatic brightness control using PWM
* Manual override control
* Sensor debouncing/filtering
* Hysteresis to prevent rapid ON/OFF switching around the threshold
* FPGA implementation with a physical light or LED

## Author

**Srajan**

GitHub: [voltsNBits](https://github.com/voltsNBits)
