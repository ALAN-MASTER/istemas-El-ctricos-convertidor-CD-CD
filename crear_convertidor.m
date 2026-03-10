clc
clear

modelo = 'convertidor_dc_dc';
new_system(modelo)
open_system(modelo)

%% PARAMETROS
L = 2e-3;                 
if isempty(find_system('Name','convertidor_dc_dc'))
      new_system('convertidor_dc_dc')
  end
C = 10e-6;
R = 10;
Vin = 32;

%% BLOQUES

% Integradores
add_block('simulink/Continuous/Integrator',[modelo '/Int_iL'],...
'Position',[350 120 380 150]);

add_block('simulink/Continuous/Integrator',[modelo '/Int_vC'],...
'Position',[350 250 380 280]);

% Gains
add_block('simulink/Math Operations/Gain',[modelo '/Gain1'],...
'Gain',num2str(-1/L),'Position',[200 240 240 270]);

add_block('simulink/Math Operations/Gain',[modelo '/Gain2'],...
'Gain',num2str(Vin/L),'Position',[200 100 240 130]);

add_block('simulink/Math Operations/Gain',[modelo '/Gain3'],...
'Gain',num2str(1/C),'Position',[200 200 240 230]);

add_block('simulink/Math Operations/Gain',[modelo '/Gain4'],...
'Gain',num2str(-1/(R*C)),'Position',[200 300 240 330]);

% Sumadores
add_block('simulink/Math Operations/Sum',[modelo '/Sum1'],...
'Inputs','++','Position',[280 120 300 150]);

add_block('simulink/Math Operations/Sum',[modelo '/Sum2'],...
'Inputs','++','Position',[280 250 300 280]);

% PWM
add_block('simulink/Sources/Pulse Generator',[modelo '/PWM'],...
'Amplitude','1','Period','1e-5','PulseWidth','40',...
'Position',[100 100 140 130]);

% Scope
add_block('simulink/Sinks/Scope',[modelo '/Scope'],...
'Position',[500 170 530 210]);

%% CONEXIONES

add_line(modelo,'PWM/1','Gain2/1')

add_line(modelo,'Gain2/1','Sum1/1')
add_line(modelo,'Gain1/1','Sum1/2')

add_line(modelo,'Sum1/1','Int_iL/1')

add_line(modelo,'Int_iL/1','Gain3/1')

add_line(modelo,'Gain3/1','Sum2/1')
add_line(modelo,'Gain4/1','Sum2/2')

add_line(modelo,'Sum2/1','Int_vC/1')

add_line(modelo,'Int_vC/1','Gain1/1')
add_line(modelo,'Int_vC/1','Gain4/1')

add_line(modelo,'Int_iL/1','Scope/1')
add_line(modelo,'Int_vC/1','Scope/2')

%% Guardar
save_system(modelo)

disp('Modelo creado correctamente')