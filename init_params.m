% parameters for battery_motor_thermal.slx
clear; clc;
load('data/HW05_data_2026.mat');            % cell tables: capacity, OCV, resistance
load('data/HW06_2025_motor_data.mat');      % motor map and UDDS speed / torque

% pack, 100 cells in series
batt.num_cells       = 100;
batt.num_cell_series = 100;
batt.volt_max     = 3.9;
batt.volt_min     = 3.3;
batt.curr_chg_max = -150;
batt.curr_dis_max = 200;
batt.soc_max  = 0.92;
batt.soc_min  = 0.28;
batt.soc_init = 0.35;
batt.col_eff.temperature = [0 25 41];
batt.col_eff.col_eff     = [0.968 0.990 0.992];

% thermal
batt.mass_per_cell    = 0.0126;     % kg
batt.cp_cell          = 795;        % J/(kg K)
batt.cp_coolant       = 4500;
batt.heat_trans_coeff = 50;         % W/(m^2 K)
batt.eff_area         = 1;
batt.amb_temp         = 25;         % C
batt.coolant_temp_in  = 25;
batt.coolant_mass     = 0.65;

% motor input and torque limits, first 15 points repeat 0 rpm
rpm_in  = [time_in_s, RPM_mot];
trq_in  = [time_in_s, T_mot_in_Nm];
rpm_lim = mot.max_torque.RPM(16:end);
tmax    = mot.max_torque.Torque(16:end);
tmin    = mot.min_torque.Torque(16:end);

% coolant pump, P control on pack temperature
T_set    = 28;
Kp       = 0.05;                    % kg/s per C
mdot_max = 0.1;
