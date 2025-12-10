function SIMULADOR_MEDICION_POLARIZACION
    %Oré, A.
    %Interfaz con Barra Lateral Derecha para controles.

    clc; close all;
    %1.Configuración de la Ventana
    f_fig = figure('Color','white','Position',[50 50 1200 650], ...
        'Name', 'Simulador de Polarización', 'NumberTitle', 'off');

    %Division de pantalla
    %Panel Izquierdo (Para Gráficos)
    p_graficos = uipanel(f_fig, 'Position', [0 0 0.8 1], 'BackgroundColor', 'white', 'BorderType', 'none');
    
    %Panel Derecho (ParaControles)
    p_controles = uipanel(f_fig, 'Position', [0.8 0 0.2 1], 'BackgroundColor', [0.95 0.95 0.95], ...
                          'Title', 'Configuración', 'FontWeight', 'bold');

    %Valores iniciales
    Ex0_init = 1; Ey0_init = 1; delta_init = 90; 
    freq = 1e9; w = 2*pi*freq; T = 1/freq; t = linspace(0, 2*T, 500);
    alpha_deg = linspace(0, 360, 361); alpha_rad = deg2rad(alpha_deg);

    %2.Creación de los Gráficos (Dentro del Panel Izquierdo)
    %gráfico 1: Elipse
    ax1 = subplot(2,2,1, 'Parent', p_graficos);
    hold(ax1, 'on'); grid(ax1, 'on'); axis(ax1, 'equal');
    h_elipse = plot(ax1, 0,0, 'b', 'LineWidth', 2);
    h_caja = plot(ax1, 0,0, 'k:', 'Color', [0.7 0.7 0.7]); 
    title(ax1, '1. Elipse de Polarización');
    xlabel(ax1, 'Ex (V/m)'); ylabel(ax1, 'Ey (V/m)');
    xlim(ax1, [-1.6 1.6]); ylim(ax1, [-1.6 1.6]);

    %Gráfico 2: Diagrama Polar
    ax2 = subplot(2,2,2, polaraxes, 'Parent', p_graficos); 
    hold(ax2, 'on');
    h_polar = polarplot(ax2, 0,0, 'r', 'LineWidth', 2);
    ax2.ThetaZeroLocation = 'right';    %El 0° va a la derecha
    ax2.ThetaDir = 'counterclockwise';  %Los grados crecen en antihorario
    title(ax2, '2. Diagrama de Recepción');

    %Gráfico 3: Potencia Lineal
    ax3 = subplot(2,2,3, 'Parent', p_graficos);
    hold(ax3, 'on'); grid(ax3, 'on');
    h_lineal = plot(ax3, alpha_deg, zeros(size(alpha_deg)), 'k', 'LineWidth', 2);
    title(ax3, '3. Potencia Lineal (Output Power)');
    xlabel(ax3, 'Ángulo (Deg)'); ylabel(ax3, 'Potencia (W)');
    xlim(ax3, [0 360]); 

    %Gráfico 4: Resultados
    ax4 = subplot(2,2,4, 'Parent', p_graficos);
    axis(ax4, 'off');
    h_texto = text(ax4, 0, 0.6, '', 'FontSize', 10, 'FontName', 'Courier');

    %3. Creación de Sliders
    %GRUPO 1: Amplitud Ex
    uicontrol(p_controles, 'Style', 'text', 'Units', 'normalized', ...
        'Position', [0.1 0.88 0.8 0.04], 'String', 'Amplitud Ex (V/m)', ...
        'BackgroundColor', [0.95 0.95 0.95], 'HorizontalAlignment', 'left');
        
    sl_Ex = uicontrol(p_controles, 'Style', 'slider', 'Units', 'normalized', ...
        'Min',0, 'Max',1.5, 'Value', Ex0_init, ...
        'Position', [0.1 0.83 0.8 0.04], 'Callback', @actualizar_graficos);
        
    lbl_Ex = uicontrol(p_controles, 'Style', 'text', 'Units', 'normalized', ...
        'Position', [0.1 0.79 0.8 0.03], 'String', num2str(Ex0_init), ...
        'BackgroundColor', [0.95 0.95 0.95], 'FontWeight', 'bold');

    %GRUPO 2: Amplitud Ey
    uicontrol(p_controles, 'Style', 'text', 'Units', 'normalized', ...
        'Position', [0.1 0.68 0.8 0.04], 'String', 'Amplitud Ey (V/m)', ...
        'BackgroundColor', [0.95 0.95 0.95], 'HorizontalAlignment', 'left');
        
    sl_Ey = uicontrol(p_controles, 'Style', 'slider', 'Units', 'normalized', ...
        'Min',0, 'Max',1.5, 'Value', Ey0_init, ...
        'Position', [0.1 0.63 0.8 0.04], 'Callback', @actualizar_graficos);
        
    lbl_Ey = uicontrol(p_controles, 'Style', 'text', 'Units', 'normalized', ...
        'Position', [0.1 0.59 0.8 0.03], 'String', num2str(Ey0_init), ...
        'BackgroundColor', [0.95 0.95 0.95], 'FontWeight', 'bold');

    %GRUPO 3: Fase Delta
    uicontrol(p_controles, 'Style', 'text', 'Units', 'normalized', ...
        'Position', [0.1 0.48 0.8 0.04], 'String', 'Desfase Delta (°)', ...
        'BackgroundColor', [0.95 0.95 0.95], 'HorizontalAlignment', 'left');
        
    sl_Delt = uicontrol(p_controles, 'Style', 'slider', 'Units', 'normalized', ...
        'Min',0, 'Max',360, 'Value', delta_init, ...
        'Position', [0.1 0.43 0.8 0.04], ...
        'SliderStep', [1/360, 10/360], ...
        'Callback', @actualizar_graficos);
        
    lbl_Delt = uicontrol(p_controles, 'Style', 'text', 'Units', 'normalized', ...
        'Position', [0.1 0.39 0.8 0.03], 'String', num2str(delta_init), ...
        'BackgroundColor', [0.95 0.95 0.95], 'FontWeight', 'bold');

    %4.Inicializar
    actualizar_graficos();

    %5.Función de Actualización
    function actualizar_graficos(~,~)
        % A.Leer valores
        val_Ex = get(sl_Ex, 'Value');
        val_Ey = get(sl_Ey, 'Value');
        val_De = get(sl_Delt, 'Value');

        %Etiquetas
        set(lbl_Ex, 'String', sprintf('%.2f V/m', val_Ex));
        set(lbl_Ey, 'String', sprintf('%.2f V/m', val_Ey));
        set(lbl_Delt, 'String', sprintf('%.0f°', val_De));

        % B.Cálculos
        delta_rad = deg2rad(val_De);
        Ex_t = val_Ex * cos(w*t);
        Ey_t = val_Ey * cos(w*t + delta_rad);

        S0 = val_Ex^2 + val_Ey^2;
        S1 = val_Ex^2 - val_Ey^2;
        S2 = 2*val_Ex*val_Ey*cos(delta_rad);
        S3 = 2*val_Ex*val_Ey*sin(delta_rad);

        P_recibida = 0.5 * (S0 + S1.*cos(2*alpha_rad) + S2.*sin(2*alpha_rad));
        if max(P_recibida) > 0, P_norm = P_recibida/max(P_recibida); else, P_norm = P_recibida; end

        psi_rad = 0.5 * atan2(S2, S1);
        chi_rad = 0.5 * asin(S3/(S0 + eps));
        AR = 1 / tan(abs(chi_rad));
        if isinf(AR), AR_val = 1000; else, AR_val = AR; end
        AR_dB = 20*log10(AR_val);

        tipo = 'Elíptica';
        if AR_dB < 0.5, tipo = 'Circular'; end
        if AR_dB > 20 || isnan(AR_dB), tipo = 'Lineal'; end

        % C. Actualizar
        set(h_elipse, 'XData', Ex_t, 'YData', Ey_t);
        set(h_caja, 'XData', [-val_Ex val_Ex val_Ex -val_Ex -val_Ex], 'YData', [-val_Ey -val_Ey val_Ey val_Ey -val_Ey]);
        
        % Gráfico Polar (Rojo)
        set(h_polar, 'ThetaData', alpha_rad, 'RData', P_norm);
        
        %Gráfico Lineal
        set(h_lineal, 'YData', P_norm); 
        ylim(ax3, [0, 1.1]); 
        ylabel(ax3, 'Potencia Normalizada (0-1)');

        info_str = sprintf(['RESULTADOS:\n' ...
            'S0: %.2f\nS1: %.2f\nS2: %.2f\nS3: %.2f\n\n' ...
            'Tilt (Psi): %.1f°\nAR: %.2f dB\n\n' ...
            'TIPO: %s'], S0, S1, S2, S3, rad2deg(psi_rad), AR_dB, tipo);
        set(h_texto, 'String', info_str);
    end
end