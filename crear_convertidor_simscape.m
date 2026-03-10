
function crear_convertidor_simscape()


modelo = 'convertidor_simscape';

if bdIsLoaded(modelo)
    close_system(modelo, 0);
end
if exist([modelo '.slx'],'file') || exist([modelo '.mdl'],'file')
end

new_system(modelo);
open_system(modelo);

solverPaths = { ...
    'simscape/Utilities/Solver Configuration', ...
    'Simscape/Utilities/Solver Configuration', ...
    'simscape/Foundation Library/Utilities/Solver Configuration', ...
    'Simscape/Foundation Library/Utilities/Solver Configuration' ...
    };

solverAdded = false;
for k = 1:numel(solverPaths)
    try
        add_block(solverPaths{k}, [modelo '/Solver'], 'Position', [30 250 80 300]);
        solverAdded = true;
        break
    catch
    end
end
if ~solverAdded
    close_system(modelo,0);
    error('No se pudo añadir el bloque Solver Configuration. Comprueba que Simscape esté instalado y la ruta del bloque.');
end
add_block('simscape/Foundation Library/Electrical/Electrical Elements/Electrical Reference', ...
    [modelo '/Ground'], 'Position', [30 350 80 380]);

%% Fuente DC
add_block('simscape/Foundation Library/Electrical/Electrical Sources/DC Voltage Source', ...
    [modelo '/Vin'], 'Position', [100 150 150 200]);
set_param([modelo '/Vin'], 'Voltage', '32');

%% MOSFET
add_block('simscape/Foundation Library/Electrical/Semiconductors & Converters/MOSFET', ...
    [modelo '/MOSFET'], 'Position', [200 140 250 200]);

%% PWM (Simulink) y conversor Simulink->PS
add_block('simulink/Sources/Pulse Generator', [modelo '/PWM'], 'Position', [150 60 200 90]);
set_param([modelo '/PWM'], 'Amplitude', '1', 'Period', '1e-5', 'PulseWidth', '40');

add_block('simscape/Utilities/Simulink-PS Converter', [modelo '/PWM_converter'], 'Position', [200 60 240 90]);

%% Inductor
add_block('simscape/Foundation Library/Electrical/Electrical Elements/Inductor', ...
    [modelo '/L'], 'Position', [320 140 360 190]);
set_param([modelo '/L'], 'Inductance', '2e-3');

%% Diodo
add_block('simscape/Foundation Library/Electrical/Semiconductors & Converters/Diode', ...
    [modelo '/Diode'], 'Position', [420 140 460 190]);

%% Capacitor
add_block('simscape/Foundation Library/Electrical/Electrical Elements/Capacitor', ...
    [modelo '/C'], 'Position', [520 200 560 250]);
set_param([modelo '/C'], 'Capacitance', '10e-6');

%% Resistor (carga)
add_block('simscape/Foundation Library/Electrical/Electrical Elements/Resistor', ...
    [modelo '/R'], 'Position', [600 200 640 250]);
set_param([modelo '/R'], 'Resistance', '10');

%% Sensores
add_block('simscape/Foundation Library/Electrical/Electrical Sensors/Current Sensor', ...
    [modelo '/CurrentSensor'], 'Position', [380 140 410 190]);

add_block('simscape/Foundation Library/Electrical/Electrical Sensors/Voltage Sensor', ...
    [modelo '/VoltageSensor'], 'Position', [560 140 600 190]);

%% Converters PS->Simulink para sensores y Scopes
add_block('simscape/Utilities/PS-Simulink Converter', [modelo '/I_converter'], 'Position', [430 80 470 110]);
add_block('simscape/Utilities/PS-Simulink Converter', [modelo '/V_converter'], 'Position', [650 120 690 150]);

add_block('simulink/Sinks/Scope', [modelo '/Scope_iL'], 'Position', [500 80 530 110]);
add_block('simulink/Sinks/Scope', [modelo '/Scope_Vo'], 'Position', [720 120 750 150]);

%% CONEXIONES (puertos en formatos 'block/port')
% Nota: los números de puerto se asignan según la vista previa de los bloques utilizados.
add_line(modelo, 'PWM/1', 'PWM_converter/1', 'autorouting','on');
add_line(modelo, 'PWM_converter/1', 'MOSFET/1', 'autorouting','on');

add_line(modelo, 'Vin/+', 'MOSFET/2', 'autorouting','on');
add_line(modelo, 'MOSFET/3', 'L/1', 'autorouting','on');

add_line(modelo, 'L/2', 'CurrentSensor/1', 'autorouting','on');
add_line(modelo, 'CurrentSensor/2', 'Diode/1', 'autorouting','on');

add_line(modelo, 'Diode/2', 'VoltageSensor/1', 'autorouting','on');

add_line(modelo, 'VoltageSensor/2', 'R/1', 'autorouting','on');
add_line(modelo, 'VoltageSensor/2', 'C/1', 'autorouting','on');

add_line(modelo, 'C/2', 'Ground/1', 'autorouting','on');
add_line(modelo, 'R/2', 'Ground/1', 'autorouting','on');
add_line(modelo, 'Vin/-', 'Ground/1', 'autorouting','on');

add_line(modelo, 'CurrentSensor/1', 'I_converter/1', 'autorouting','on');
add_line(modelo, 'I_converter/1', 'Scope_iL/1', 'autorouting','on');

add_line(modelo, 'VoltageSensor/1', 'V_converter/1', 'autorouting','on');
add_line(modelo, 'V_converter/1', 'Scope_Vo/1', 'autorouting','on');

%% Guardar y mostrar mensaje
save_system(modelo);
disp('Modelo Simscape creado correctamente: convertidor_simscape');
end
crear_convertidor_simscape()