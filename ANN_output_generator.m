function[Tf_final_ANN, Tc_out_final_ANN, rmse] = ANN_output_generator(MVL_for_training, MVL_for_solution)
    
    n_sim = length(MVL_for_training); % number of simulations/simulated patterns
    
    % Setting failure time to 100 s and magnitude to 0 in case of no failure
    for i=1:n_sim
        MVL_for_training(i).Failure_time(find(MVL_for_training(i).Failure_time=="Safe")) = "100";
        MVL_for_training(i).Magnitude(find(MVL_for_training(i).Magnitude=="None")) = "0";
    end
    
    % Changing failure times and magnitudes from string to double
    failure_times = zeros(n_sim, length(MVL_for_training(1).Failure_time));
    magnitudes = zeros(n_sim, length(MVL_for_training(1).Magnitude));
    
    for i=1:n_sim
        failure_times(i,:) = str2double(MVL_for_training(i).Failure_time);
        magnitudes(i,:) = str2double(MVL_for_training(i).Magnitude);
    end
    
    % Extracting the final fuel and coolant temperatures
    Tf_final = zeros(n_sim, 1);
    Tc_out_final = zeros(n_sim, 1);
    
    for i=1:n_sim
        Tf_final(i) = MVL_for_training(i).Tf_final;
        Tc_out_final(i) = MVL_for_training(i).Tc_out_final;
    end
    
    % Input matrix (failure times and magnitudes as features)
    input = [failure_times, magnitudes]; % n_sim x 6 inputs
    
    % Output matrix (final temperatures of fuel and coolant as targets)
    output = [Tf_final, Tc_out_final];  % n_sim x 2 outputs
    
    %% Step 1: Normalizzazione dei dati in [0,1]
    input_min = min(input); % Minimum inputs
    input_max = max(input); % Maximum inputs
    output_min = min(output); % Minimum outputs
    output_max = max(output); % Maximum outputs
    
    %% Step 2: Split Dataset in Training and Test
    n_train = round(n_sim*0.7);  % 70% per il training, 30% per il test
    
    input_train = input(1:n_train,:);        % Training inputs
    output_train = output(1:n_train,:);      % Training outputs
    
    input_solution = input(n_train+1:end,:);     % Test inputs
    output_test = output(n_train+1:end,:);   % Test outputs
    
    %% Step 3: Normalizzazione
    % Normalizzazione degli input e degli output
    input_norm = (input_train - input_min) ./ (input_max - input_min);
    output_norm_train = (output_train - output_min) ./ (output_max - output_min);
    
    input_norm_test = (input_solution - input_min) ./ (input_max - input_min);
    output_norm_test = (output_test - output_min) ./ (output_max - output_min);
    
    %% Step 4: Creare una rete feed-forward con 12 neuroni nascosti
    N_hidden = 12; % Puoi aumentare/diminuire il numero di neuroni nascosti in base alla complessità del problema
    net = feedforwardnet(N_hidden);
    
    % Configurare il numero di epoche (iterazioni)
    net.trainParam.epochs = 500;
    
    %% Step 5: Addestrare la rete
    trained_net = train(net, input_norm', output_norm_train');
    
    %% Step 6: Testare la rete sui dati di test
    output_ANN_norm = sim(trained_net, input_norm_test');
    
    % Denormalizzare l'output per riportarlo nella scala originale
    output_ANN_denorm = output_ANN_norm' .* (output_max - output_min) + output_min;
    
    %% Step 7: Calcolare il Mean Squared Error (MSE)
    mse_Tfuel = mean((output_test(:, 1) - output_ANN_denorm(:, 1)).^2);
    mse_Tcoolant = mean((output_test(:, 2) - output_ANN_denorm(:, 2)).^2);
   
    rmse_Tfuel = sqrt(mse_Tfuel);
    rmse_Tcoolant = sqrt(mse_Tcoolant);

    rmse = [rmse_Tfuel, rmse_Tcoolant];




    %% Now I use this trained ANN to compute the output of MVL_for_solution

    n_sim = length(MVL_for_solution); % number of simulations/simulated patterns
    
    % Setting failure time to 100 s and magnitude to 0 in case of no failure
    for i=1:n_sim
        MVL_for_solution(i).Failure_time(find(MVL_for_solution(i).Failure_time=="Safe")) = "100";
        MVL_for_solution(i).Magnitude(find(MVL_for_solution(i).Magnitude=="None")) = "0";
    end
    
    % Changing failure times and magnitudes from string to double
    failure_times = zeros(n_sim, length(MVL_for_solution(1).Failure_time));
    magnitudes = zeros(n_sim, length(MVL_for_solution(1).Magnitude));
    
    for i=1:n_sim
        failure_times(i,:) = str2double(MVL_for_solution(i).Failure_time);
        magnitudes(i,:) = str2double(MVL_for_solution(i).Magnitude);
    end
    
    
    % Input matrix (failure times and magnitudes as features)
    input = [failure_times, magnitudes]; % n_sim x 6 inputs
    
    
    %% Step 1: Normalizzazione dei dati in [0,1]
    input_min = min(input); % Minimum inputs
    input_max = max(input); % Maximum inputs

    input_norm = (input - input_min) ./ (input_max - input_min);

    
    %% Step 2: Testare la rete sui dati di test
    output_ANN_norm_for_solution = sim(trained_net, input_norm');
    
    % Denormalizzare l'output per riportarlo nella scala originale
    output_ANN_denorm_for_solution = output_ANN_norm_for_solution' .* (output_max - output_min) + output_min;


    % Final results
    Tf_final_ANN = output_ANN_denorm_for_solution(:,1);
    Tc_out_final_ANN = output_ANN_denorm_for_solution(:,2);

end
