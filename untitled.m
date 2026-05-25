%% ============================================================
%% PARTE B - INTERPOLACIÓN
%% ============================================================

clear; clc; close all;

%% ============================================================
%% DATOS EXPERIMENTALES
%% ============================================================
f = [100, 120, 145, 170, 200, 235, 270, 310, 355, 405, 460, 520, 585, ...
     655, 730, 810, 895, 985, 1080, 1180, 1290, 1410, 1540, 1680, ...
     1830, 1990, 2160, 2340, 2530, 2730];

Z = [152.3, 149.1, 146.8, 144.9, 142.0, 139.5, 137.9, 136.1, 134.8, ...
     133.6, 132.7, 131.9, 131.4, 131.1, 130.9, 131.0, 131.3, 131.9, ...
     132.7, 133.8, 135.2, 136.9, 138.9, 141.1, 143.5, 146.1, 149.0, ...
     152.2, 155.6, 159.2];

%% ============================================================
%% B1 - INTERPOLACIÓN POLINÓMICA
%% ============================================================

fprintf('============================================================\n');
fprintf('PARTE B1 - INTERPOLACIÓN POLINÓMICA\n');
fprintf('============================================================\n');

% Malla fina para graficar
f_fino = linspace(100, 2730, 500);

% Figura 1: Comparación de polinomios
figure(1);
plot(f, Z, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
hold on;

% Probar diferentes grados
grados = [5, 10, 15, 29];
colores = {'g--', 'b--', 'm--', 'k--'};

for i = 1:length(grados)
    grado = grados(i);
    try
        % Interpolación polinómica usando polyfit
        p = polyfit(f, Z, grado);
        Z_pred = polyval(p, f_fino);
        plot(f_fino, Z_pred, colores{i}, 'LineWidth', 1.5);
        fprintf('  Grado %d: Interpolación exitosa\n', grado);
    catch
        fprintf('  Grado %d: Error numérico\n', grado);
    end
end

xlabel('Frecuencia f (Hz)');
ylabel('|Z| (Ω)');
title('Comparación de interpolación polinómica - Fenómeno de Runge');
legend('Datos', 'Grado 5', 'Grado 10', 'Grado 15', 'Grado 29', 'Location', 'best');
grid on;
hold off;

%% Evaluación en f = 1000 Hz con polinomio de grado 7
grado_seleccionado = 7;
p7 = polyfit(f, Z, grado_seleccionado);
Z_1000_polinomio = polyval(p7, 1000);

fprintf('\n--- RESULTADO POLINOMIO SELECCIONADO (Grado %d) ---\n', grado_seleccionado);
fprintf('  |Z|(1000 Hz) = %.4f Ω\n', Z_1000_polinomio);

%% ============================================================
%% B2 - SPLINES CÚBICOS NATURALES
%% ============================================================

fprintf('\n============================================================\n');
fprintf('PARTE B2 - SPLINES CÚBICOS NATURALES\n');
fprintf('============================================================\n');

% Construcción del spline cúbico natural
spline = spline(f, Z);

% Evaluación en malla fina
Z_spline = ppval(spline, f_fino);
Z_polinomio = polyval(p7, f_fino);

% Evaluación en f = 1000 Hz
Z_1000_spline = ppval(spline, 1000);

fprintf('  |Z|(1000 Hz) usando spline = %.4f Ω\n', Z_1000_spline);
fprintf('  |Z|(1000 Hz) usando polinomio grado %d = %.4f Ω\n', grado_seleccionado, Z_1000_polinomio);
fprintf('  Diferencia absoluta = %.4f Ω\n', abs(Z_1000_spline - Z_1000_polinomio));

%% Figura 2: Comparación Spline vs Polinomio
figure(2);
subplot(2,1,1);
plot(f_fino, Z_spline, 'b-', 'LineWidth', 2);
hold on;
plot(f_fino, Z_polinomio, 'r--', 'LineWidth', 1.5);
plot(f, Z, 'ko', 'MarkerSize', 6, 'MarkerFaceColor', 'k');
plot(1000, Z_1000_spline, 'bo', 'MarkerSize', 10, 'MarkerFaceColor', 'b');
plot(1000, Z_1000_polinomio, 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
xlabel('Frecuencia f (Hz)');
ylabel('|Z| (Ω)');
title('Comparación: Spline Cúbico vs Polinomio de Grado 7');
legend('Spline Cúbico Natural', sprintf('Polinomio Grado %d', grado_seleccionado), ...
       'Datos', sprintf('Spline: %.2f Ω', Z_1000_spline), ...
       sprintf('Polinomio: %.2f Ω', Z_1000_polinomio), 'Location', 'best');
grid on;
hold off;

subplot(2,1,2);
error_abs = abs(Z_spline - Z_polinomio);
plot(f_fino, error_abs, 'g-', 'LineWidth', 2);
xlabel('Frecuencia f (Hz)');
ylabel('Error Absoluto (Ω)');
title('Diferencia entre Spline y Polinomio');
grid on;

%% ============================================================
%% DISCUSIÓN DE CONFIABILIDAD
%% ============================================================

fprintf('\n============================================================\n');
fprintf('DISCUSIÓN: CONFIABILIDAD PARA CONTEXTO BIOMÉDICO\n');
fprintf('============================================================\n');

fprintf('\nPROPIEDADES DE CONTINUIDAD:\n');
fprintf('  • Spline cúbico: C² (continuidad hasta segunda derivada)\n');
fprintf('  • Polinomio grado 7: C∞ (infinitamente diferenciable)\n');

fprintf('\nCOMPORTAMIENTO ENTRE PUNTOS:\n');
fprintf('  • Spline: Minimiza curvatura total (menor oscilación)\n');
fprintf('  • Polinomio: Puede presentar oscilaciones no físicas\n');

fprintf('\nCONCLUSIÓN: Para contexto biomédico, el SPLINE CÚBICO es MÁS CONFIABLE porque:\n');
fprintf('  1. Respeta la tendencia local sin oscilaciones globales\n');
fprintf('  2. Minimiza la curvatura total, evitando artefactos no fisiológicos\n');
fprintf('  3. Preserva mejor la información del mínimo de impedancia\n');
fprintf('  4. Es numéricamente más robusto\n');
fprintf('  5. Ofrece una interpolación conservadora y menos propensa a sobreajuste\n');

%% ============================================================
%% RESULTADOS FINALES
%% ============================================================

fprintf('\n============================================================\n');
fprintf('RESULTADOS FINALES - Parte B\n');
fprintf('============================================================\n');
fprintf('  |Z|(1000 Hz) - Polinomio (grado %d): %.4f Ω\n', grado_seleccionado, Z_1000_polinomio);
fprintf('  |Z|(1000 Hz) - Spline Cúbico: %.4f Ω\n', Z_1000_spline);
fprintf('  Método recomendado para predicción: SPLINE CÚBICO NATURAL\n');
fprintf('============================================================\n');