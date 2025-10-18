function [system_state, Simulation_duration, MVL] = Scenario_simulation(n_sim, foldername)
    
    % Simulation initial running time
    tic;

    %% initial data
    
    P0 = 3570e6;    % Wth
    Tc_out0 = 550;  % °C
    Tc_in0 = 395;   % °C
    Tf0 = 1100;     % °C
    
    M_f = 107360;   % kg
    C_f = 337;      % J/(kg*K)
    
    M_c = 4764;     % kg
    C_c = 1266;     % J/(kg*K)
    G_c = 18200;    % kg/s
    
    M_1 = 69892;    % kg
    
    M_2 = 70802;    % kg
    C_2 = 1273;     % J/(kg*K)
    G_2 = 15000;    % kg/s
    
    M_SG = 212405;  % kg
    
    tau_HL1 = 1;    % s
    tau_CL1 = 3;    % s
    
    tau_HL2 = 3;    % s
    tau_CL2 = 3;    % s
    
    T2_in0 = 335;   % °C
    T2_out0 = 520;  % °C
    Tsat = 362;     % °C
    
    li = [0.0129, 0.0311, 0.134, 0.331, 1.26, 3.21];                % 1/s
    bi = [8.21, 74.48, 66.15, 132.77, 61.48, 18.94].*(10.^-5);      % -
    LA = 0.445e-6;                                                  % s
    
    % One group constants
    b = sum(bi);                  % -
    %l = (sum(bi./li)./b).^(-1);   % 1/s
    
    % Feedback coefficients
    
    alpha_r = -0.735e-5;           %  1/°C
    alpha_s = 0.63e-5;             %  1/°C
    alpha_a = -0.243e-5;           %  1/°C
    alpha_d = -0.455e-5;           %  1/°C
    alpha_h = 10e-5;               %  1/cm
    
    alpha_c = alpha_s + alpha_r;   % 1/°C
    alpha_f = alpha_d + alpha_a;   % 1/°C
    
    alphas = [alpha_h, alpha_c, alpha_f];    % 1/°C
    
    % Parameters calculation 
    
    Tc0 = (Tc_in0 + Tc_out0)/2;      % °C
    T1_in0 = Tc_out0;                % °C
    T1_out0 = Tc_in0;                % °C
    TSG_out0 = T2_in0;               % °C
    TSG_in0 = T2_out0;               % °C
    T1_0 = (T1_in0 + T1_out0)/2;     % °C
    T2_0 = (T2_in0 + T2_out0)/2;     % °C
    TSG_0 = (TSG_in0 + TSG_out0)/2;  % °C
    
    K = P0/(Tf0 - Tc0);                                    % W/K
    K_IHX = -G_c*C_c*(T1_out0 - T1_in0)/(T1_0 - T2_0);     % W/K
    K_SG = -G_2*C_2*(TSG_out0 - TSG_in0)/(TSG_0 - Tsat);   % W/K
    
    tau_c = (K/(M_c*C_c))^-1;            % s
    tau_f = (K/(M_f*C_f))^-1;            % s
    tau_0 = (G_c/M_c)^-1;                % s
    tau_1 = (G_c/M_1)^-1;                % s
    tau_2 = (G_2/M_2)^-1;                % s
    tau_SG = (G_2/M_SG)^-1;              % s
    tau_IHX1 = (K_IHX/(M_1*C_c))^-1;     % s
    tau_IHX2 = (K_IHX/(M_2*C_2))^-1;     % s
    tau_SG2 = (K_SG/(M_SG*C_2))^-1;      % s
    
    tau = [tau_c, tau_f, tau_0, tau_1, tau_2, tau_SG, tau_IHX1, tau_IHX2, tau_SG2, tau_HL1, tau_CL1, tau_HL2, tau_CL2]; % s
    
    % Initial conditions
    C1_0 = bi(1)*P0 / (LA*li(1));
    C2_0 = bi(2)*P0 / (LA*li(2));
    C3_0 = bi(3)*P0 / (LA*li(3));
    C4_0 = bi(4)*P0 / (LA*li(4));
    C5_0 = bi(5)*P0 / (LA*li(5));
    C6_0 = bi(6)*P0 / (LA*li(6));
    
    TH_0 = [Tc0, Tc_in0, Tf0, T1_0, T1_in0, T2_0, T2_in0, TSG_0, TSG_in0];
    NEU_0 = [P0, C1_0, C2_0, C3_0, C4_0, C5_0, C6_0];
    SFR_0 = [NEU_0, TH_0];
    
    % time points
    t_0 = 0;      % s
    t_f = 100;    % s
    
    % Input
    rho_0 = 0;
    dh = 0;          % cm, so that I have alpha_h*dh = 100 pcm insertion
    U = [Tsat, dh];
    
    %% Failure analysis
    components_id = ["Pump", "RIA", "Tsat"];
    
    lambda_t = [2e-2, 2e-2, 2e-2]; % (1/s)
    lambda_mag = [0.6, 0.6, 0.6; ...
                  0.3, 0.3, 0.3; ...
                  0.1, 0.1, 0.1];
    
    % Failure entithies  
    %           %(kg/s)  cm   kg/s
    magnitudes = [0.3,   30,  0.25; ...
                  0.6,   45,  0.5; ...
                  0.9,   60,  0.75];
    
    % MonteCarlo failure sample
    %[t_failures, mag_failures, diagnosis, failed_comp, MVL] = MonteCarloSample(lambda_t, lambda_mag, magnitudes, components_id, t_f);
    t_fail_interval = 10; % s
    %[t_failures, MVL] = MonteCarloSample_DiscreteTimes(lambda_t, lambda_mag, magnitudes, components_id, t_fail_interval, t_f);
    [t_failures, MVL] = MonteCarloSample_ContinuousTimes(lambda_t, lambda_mag, magnitudes, components_id, t_fail_interval, t_f);
    
    % Description of the simulation
    % for i=1:size(diagnosis,1)
    %     sprintf(diagnosis(i,:))
    % end
    
    % Time discretization
    t_range = unique([t_0, t_failures, t_f]);
    t_interval = 0.5; % s
    
    % Initialization of the solutions
    %solution = zeros((t_f-t_0)/t_interval, length(SFR_0));
    solution = [];
    t = [];
    rho = [];
    Tc_out = [];
    
    for i = 1:length(t_range)-1
    
        % Time instants for each simulated scenario
        t_steps = round((t_range(i+1) - t_range(i))/t_interval);
        if t_steps<2
            t_steps = 2;
        end
        t_span = linspace(t_range(i), t_range(i+1), t_steps);
        
        failed_comp_idx = find(str2double(MVL.Failure_time) == t_range(i));
        failed_comp = MVL.Component(failed_comp_idx);

        % Determining the type of failure occurring 
        if any(failed_comp == "Pump")
            G_c = G_c * (1 - str2double(MVL.Magnitude(1)));                % kg/s
            K_IHX = -G_c*C_c*(T1_out0 - T1_in0)/(T1_0 - T2_0);  % W/K
            tau_HL1 = tau_HL1 / (1 - str2double(MVL.Magnitude(1)));        % s
            tau_CL1 = tau_CL1 / (1 - str2double(MVL.Magnitude(1)));        % s
            tau_0 = (G_c/M_c)^-1;                               % s
            tau_1 = (G_c/M_1)^-1;                               % s
            tau_2 = (G_2/M_2)^-1;                               % s
            tau_SG = (G_2/M_SG)^-1;                             % s
            tau_IHX1 = (K_IHX/(M_1*C_c))^-1;                    % s
            tau_IHX2 = (K_IHX/(M_2*C_2))^-1;                    % s
            tau = [tau_c, tau_f, tau_0, tau_1, tau_2, tau_SG, tau_IHX1, tau_IHX2, tau_SG2, tau_HL1, tau_CL1, tau_HL2, tau_CL2]; % s
        end
        if any(failed_comp == "RIA")
            dh = str2double(MVL.Magnitude(2)); % cm
            U(2) = dh;
        end
        % if any(failed_comp == "Tsat")
        %     tau_SG2 = tau_SG2 * (1 - str2double(MVL.Magnitude(1))); 
        %     Tsat = Tsat - str2double(MVL.Magnitude(3)); % °C
        %     U(1) = Tsat;
        % end
        
        
        % ODE solver
        [t_i, solution_i] = ode45(@(t,y) dyn_model(t, y, bi, li, LA, tau, rho_0, alphas, U, Tf0, Tc0, M_f, C_f), t_span, SFR_0'); % this solves numerically the system of differential equations with RK45 given the IC
    
    
        % Solutions concatenation
        t = [t; t_i];
        solution = [solution; solution_i];
    
        delta_Tf = solution_i(:,10) - Tf0;    % fuel temperature variation from the IC during time
        delta_Tc = solution_i(:,8) - Tc0;    % coolant temperature variation from the IC during time
        
        rho_i = (rho_0 + alpha_h*U(2) + alpha_f*delta_Tf + alpha_c*delta_Tc) * 1e5;    % reactivity at each time in pcm
        Tc_out_i = 2*solution_i(:,8) - solution_i(:,9);                                    % core outlet temperature at each time
            
        rho = [rho; rho_i];
        Tc_out = [Tc_out; Tc_out_i];
    
        % New initial conditions
        SFR_0 = solution(end,:);
    
    end

    % Saving Tf and Tc_out at the last simulated time
    MVL.Tf_max = max(solution_i(:,10));
    MVL.Tc_out_max = max(Tc_out);
    
    solution(:,1) = solution(:,1) * 1e-6;        % I measure power in MW
    
    %% Plot

    Titles = {'Power (MW)', ...
        'C1', ...
        'C2', ...
        'C3', ...
        'C4', ...
        'C5', ...
        'C6', ...
        'T cool (°C)', ...
        'T cool in (°C)', ...
        'T fuel (°C)', ...
        'T left IHX (°C)', ...
        'T left IHX in (°C)', ...
        'T right IHX (°C)', ...
        'T right IHX in (°C)', ...
        'T left SG (°C)', ...
        'T left SG in (°C)', ...
        'Reactivity (pcm)', ...
        'T cool out (°C)'
        };
    
    
    results = [solution, rho, Tc_out];
    
    fig = figure('visible','off','units','normalized','outerposition',[0 0 1 1]);
    tiledlayout(4,3,'TileSpacing','Compact','Padding','Compact')
    
    for j = 1:size(results, 2)
        if j==1 || j>=8 % I'm not plotting the precursors
            nexttile
            plot(t, results(:,j),'LineWidth',2,'Color','r');
            hold on
    
            if ismember(1, MVL.Failure_time ~= "Safe")  % some kind of failure has occurred
                failed_indeces = find(MVL.Failure_time ~= "Safe");
                for fail_i = failed_indeces
                    % vertical line at the corresponding failure time
                    xline(str2double(MVL.Failure_time(fail_i)),'Marker',MVL.Marker(fail_i),'LineWidth',2,'Color', MVL.Color(fail_i))
                end
            end
    
            ylabel(Titles{j});
            xlabel('Time (s)');
            grid on;
        end
    end

    

    
    % % Checking the system state after the simulation
    data_to_check = [results(:,10), results(:,18)];
    system_state = Check_system_state(data_to_check);
    % system_state = "Safe";
    % 
    % Tf_threshold = 1400; % °C
    % flag_fail_Tf = ismember(1, results(:,10) > Tf_threshold); % 1 if Tf > threshold, 0 if not
    % 
    % Tc_out_threshold = 750; % °C
    % flag_fail_Tc_out = ismember(1, results(:,18) > Tc_out_threshold); % 1 if Tf > threshold, 0 if not
    % 
    % if flag_fail_Tf == true || flag_fail_Tc_out == true
    % 
    %     system_state = "Failed";
    % 
    % end

    sgtitle(['Simulation #',num2str(n_sim),', final state: ', char(system_state)])
    
    saveas(fig, [foldername '\Simulation #', num2str(n_sim),'.png'])
    close(fig)

    % % Description of the simulation
    % for i=1:size(diagnosis,1)
    %     sprintf(diagnosis(i))
    % end

    % Simulation final running time
    Simulation_duration = toc;

end



