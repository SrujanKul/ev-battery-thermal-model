% UDDS cycle with and without cooling
init_params;
mdl = 'battery_motor_thermal';
out = sim(mdl);

mdot_max = 0;
nocool = sim(mdl);
mdot_max = 0.1;

t  = out.soc_log.Time;
vt = out.vterm_log.Data;
P  = out.power_log.Data;
Tb = out.temp_log.Data;
fprintf('SOC %.1f -> %.1f %%\n', 100*out.soc_log.Data(1), 100*out.soc_log.Data(end));
fprintf('terminal voltage %.1f to %.1f V\n', min(vt), max(vt));
fprintf('energy out %.2f kWh, in %.2f kWh\n', trapz(t, max(P,0))/3600, trapz(t, max(-P,0))/3600);
fprintf('peak pack temperature %.1f C, %.1f C without cooling\n', max(Tb), max(nocool.temp_log.Data));

figure
subplot(4,1,1); plot(t, vt, t, out.voc_log.Data); grid on; ylabel('Voltage [V]'); legend('terminal', 'open circuit')
subplot(4,1,2); plot(t, P);                       grid on; ylabel('Power [kW]')
subplot(4,1,3); plot(t, 100*out.soc_log.Data);    grid on; ylabel('SOC [%]')
subplot(4,1,4); plot(t, out.mdot_log.Data);       grid on; ylabel('Coolant [kg/s]'); xlabel('t [s]')

figure
plot(t, nocool.temp_log.Data, t, Tb, t, out.cool_log.Data); grid on
xlabel('t [s]'); ylabel('Temperature [C]'); legend('pack, no cooling', 'pack', 'coolant')

% motor efficiency map with the operating points
[T, N] = meshgrid(mot.efficiency.Torque, mot.efficiency.RPM);
Pe  = mot.efficiency.elec_power;
Pm  = T.*N*2*pi/60;
eff = Pm./Pe;
eff(Pm < 0) = Pe(Pm < 0)./Pm(Pm < 0);
eff(eff <= 0 | eff > 1) = NaN;
figure; hold on
contourf(N, T, 100*eff, [50 60 70 80 85 88 90 92 94]); colorbar
plot(rpm_lim, tmax, 'k--', rpm_lim, tmin, 'k--')
plot(RPM_mot(1:10:end), out.trq_log.Data(1:10:end), 'r.')
xlim([0 6000]); xlabel('Motor speed [rpm]'); ylabel('Torque [Nm]'); title('Motor efficiency [%]')
