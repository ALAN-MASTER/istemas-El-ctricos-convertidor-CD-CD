clc
clear
close all

%% Parametros
L = 2e-3;
C = 10e-6;
R = 10;
Vin = 32;

D = 0.4;          % ciclo de trabajo
f = 100e3;        % frecuencia PWM
T = 1/f;

%% Tiempo de simulacion
tspan = [0 0.01];

%% Condiciones iniciales
x0 = [0 0];   % [iL vC]

%% Resolver con ODE45
[t,x] = ode45(@(t,x) modelo(t,x,L,C,R,Vin,D,f),tspan,x0);

iL = x(:,1);
vC = x(:,2);

%% Graficas
figure

subplot(2,1,1)
plot(t,iL,'LineWidth',2)
grid on
title('Corriente del Inductor')
xlabel('Tiempo (s)')
ylabel('i_L (A)')

subplot(2,1,2)
plot(t,vC,'LineWidth',2)
grid on
title('Voltaje del Capacitor')
xlabel('Tiempo (s)')
ylabel('V_o (V)')