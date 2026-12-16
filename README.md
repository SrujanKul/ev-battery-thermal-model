# Battery, motor and thermal model of an electric powertrain

## Problem

The performance of a battery pack depends on its temperature, and the pack temperature depends on how it is used. Motor power
sets the battery current, the current heats the cells, and the cell resistance and capacity change with temperature. These effects
have to be modelled together to predict terminal voltage and state of charge (SOC), and to size the cooling.

This project couples an electric motor, a 100-cell battery pack and a liquid cooling loop in Simulink, and simulates them over the UDDS
drive cycle. The cooling has to keep the pack below 32 °C.

## Model

Motor. The torque request is clipped to the speed-dependent limits of the motor. An efficiency map then gives the electrical power.

Battery. The pack is an equivalent circuit with open-circuit voltage and internal resistance, both interpolated over temperature and SOC, with
separate resistance tables for charging and discharging:

```math
I = \frac{P_{elec}}{V_t}, \qquad V_t = V_{oc}(T_b, SOC) - I R(T_b, SOC), \qquad SOC = SOC_0 - \frac{1}{3600}\int \frac{\eta_c I}{Q(T_b, I)}\, dt
```

The current is limited to 200 A in discharge and 150 A in charge. The coulombic efficiency $\eta_c$ applies only while charging.

Thermal. The pack and the coolant are two lumped masses. Heat comes from the internal resistance and from the charge lost to
coulombic efficiency:

```math
m_b c_b \dot T_b = I^2 R + V_{oc}(\eta_c - 1) I - hA\,(T_b - T_c)
```

```math
m_c c_c \dot T_c = hA\,(T_b - T_c) + \dot m c_c (T_{in} - T_c)
```

Cooling control. A proportional controller sets the coolant flow, $\dot m = K_p (T_b - 28)$, between zero and the pump limit of 0.1 kg/s.

## Implementation

| File | Purpose |
|---|---|
| `battery_motor_thermal.slx` | Motor, battery, thermal model and cooling control |
| `init_params.m` | Pack, thermal, motor and controller parameters |
| `run_model.m` | Simulates the cycle with and without cooling, prints results and plots |

The model runs with a fixed 10 ms step (ode4). The terminal voltage of the previous step is used to compute the current, which avoids an algebraic loop.

## Running the code

Requires MATLAB and Simulink (R2025b). The cell and motor data belong to the course and are not included. `init_params.m` expects two files in `data/`:

| File | Contents |
|---|---|
| `HW05_data_2026.mat` | struct `batt` with `cap_max`, `voc`, `r_int_dis` and `r_int_chg` tables |
| `HW06_2025_motor_data.mat` | struct `mot` with `efficiency`, `max_torque` and `min_torque`, and the UDDS traces `time_in_s`, `RPM_mot`, `T_mot_in_Nm` |

Then run `run_model`.

## Results

| UDDS cycle, simulation | With cooling | No coolant flow |
|---|---|---|
| Peak pack temperature | 30.7 °C | 53.7 °C |

<img src="results/pack_temperature.png" width="420" alt="Pack temperature over the UDDS cycle with and without coolant flow">

The terminal voltage stays between 331 and 364 V. The SOC rises from 35 to 42 %, because the given torque trace contains more generating
than driving, as in a hybrid where the motor also charges the battery.

The pack is treated as one uniform temperature, and the given cell mass is small, so it heats faster than a production pack would.
The results have not been compared with measurements.

## Credits

Based on coursework in Advanced and Electrified Powertrains (AuE 6610), Clemson University, Fall 2026. Cell and motor data were provided in the course.
