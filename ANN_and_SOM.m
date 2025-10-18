clear all; close all; clc

% Number of new output to create and solve
n_sim_to_solve = 10001;

%%%%%%%%%%%%%%%%%%%%%%%%%%%% MVL generator %%%%%%%%%%%%%%%%%%%%%%%%%%%%
components_id = ["LOFA", "RIA", "2ndCYCLE"];

lambda_t = [2e-2, 2e-2, 2e-2]; % (1/s)

lambda_mag = [0.6, 0.6, 0.6; ...
              0.3, 0.3, 0.3; ...
              0.1, 0.1, 0.1];

% Failure entithies 
%              -    cm    -
magnitudes = [0.3,  10,  0.3; ...
              0.6,  25,  0.5; ...
              0.9,  40,  0.7];

% MonteCarlo failure sample
t_f = 100; % s

for i=1:n_sim_to_solve
    [~, ~, MVL_to_solve(i)] = MonteCarloSample_ContinuousTimes(lambda_t, lambda_mag, magnitudes, components_id, t_f);
end


%%%%%%%%%%%%%%%%%%%% Generating output exploiting the ANN %%%%%%%%%%%%%%%%%%

% Load the MVLs already solved 
load MVLs.mat

% Exploiting these MVLs to train the ANN
MVL_for_training = MVL;


n_neurons = 30;
fixed_seed = "No";
seed = 0;

% Producing new outputs starting from the unsolved MVLs
[Tf_max_ANN, Tc_out_max_ANN, rmse] = ANN_output_generator(MVL_for_training, MVL_to_solve, fixed_seed, seed, n_neurons);



%% Checking the system state after the simulation both of the simulated and the ANN results
data_to_check = [Tf_max_ANN, Tc_out_max_ANN];

n_sim_to_train = length(MVL);
n_sim_total = n_sim_to_train + n_sim_to_solve;

system_state_to_train = repmat("Safe",1,n_sim_to_train);
system_state_to_solve = repmat("Safe",1,n_sim_to_solve);

for i=1:n_sim_to_train
    system_state_to_train(i) = Check_system_state([MVL(i).Tf_max, MVL(i).Tc_out_max]);
end

for i=1:n_sim_to_solve
    system_state_to_solve(i) = Check_system_state(data_to_check(i,:));
end

system_state = [system_state_to_train, system_state_to_solve];

%% SOM analysis 

addpath(genpath('SOM-Toolbox-master')) %install SOM.Toolbox in Matlab 

% Setting failure time to 100 s and magnitude to 0 in case of no failure
for i=1:n_sim_to_train
    MVL_for_training(i).Failure_time(find(MVL_for_training(i).Failure_time=="Safe")) = "100";
    MVL_for_training(i).Magnitude(find(MVL_for_training(i).Magnitude=="None")) = "0"; 
end

for i=1:n_sim_to_solve   
    MVL_to_solve(i).Failure_time(find(MVL_to_solve(i).Failure_time=="Safe")) = "100";
    MVL_to_solve(i).Magnitude(find(MVL_to_solve(i).Magnitude=="None")) = "0";
end


% Changing failure times and magnitudes from string to double
failure_times = zeros(n_sim_to_train+n_sim_to_solve, length(MVL_to_solve(1).Failure_time));
magnitudes = zeros(n_sim_to_train+n_sim_to_solve, length(MVL_to_solve(1).Magnitude));

for i=1:n_sim_to_train
    failure_times(i,:) = str2double(MVL_for_training(i).Failure_time);
    magnitudes(i,:) = str2double(MVL_for_training(i).Magnitude);
end
for i=1:n_sim_to_solve
    failure_times(n_sim_to_train+i,:) = str2double(MVL_to_solve(i).Failure_time);
    magnitudes(n_sim_to_train+i,:) = str2double(MVL_to_solve(i).Magnitude);
end


meas = [failure_times, magnitudes];
species = cellstr(system_state);

% The SOM must be trained with an equal amount of cases belonging to
% different classes in order to be balanced

safe_counter=0;
failed_counter=0;
nearmiss_counter=0;

safe_idx=[];
failed_idx=[];
nearmiss_idx=[];

test_idx=[];

n_safe_cases = sum(species=="Safe");
n_failed_cases = sum(species=="Failed");
n_nearmiss_cases = sum(species=="Near miss");

% The total number of training data is 3 times the lowest number of
% scenarios of a certain class
n_sim_SOM = 3 * min([n_safe_cases, n_failed_cases, n_nearmiss_cases]);

for i=1:n_sim_total
    if species(i)=="Safe" && safe_counter<n_sim_SOM/3
        safe_counter=safe_counter+1;
        safe_idx = [safe_idx, i];
    elseif species(i)=="Failed" && failed_counter<n_sim_SOM/3
        failed_counter=failed_counter+1;
        failed_idx = [failed_idx, i];
    elseif species(i)=="Near miss" && nearmiss_counter<n_sim_SOM/3
        nearmiss_counter=nearmiss_counter+1;
        nearmiss_idx = [nearmiss_idx, i];  
    end
end

n_tr_class = round(0.8*n_sim_SOM/3);
n_ts_class = n_sim_SOM/3 - n_tr_class;

n_tr = n_tr_class*3;
n_ts = n_ts_class*3;


% Only an equal number of scenarios of different classes are selected to
% train the SOM
train_idx = [safe_idx(1:n_tr_class), failed_idx(1:n_tr_class), nearmiss_idx(1:n_tr_class)];
test_idx = [safe_idx(n_tr_class+1:end), failed_idx(n_tr_class+1:end), nearmiss_idx(n_tr_class+1:end)];

%meas = meas(1:n_sim_SOM,:);
%species = species(:,1:n_sim_SOM);

%meas = meas(train_idx,:);
%species = species(train_idx);

% TOLGO TSAT
% meas = [meas(:,1), meas(:,4)];

%%%%%%%%%%%%%%%%%%%%   FILL IN   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Check imported dataset: How many samples are there? How many features are 
% there? How many classes are there? Is the dataset balanced? 
% Are the samples ordered by class?

%dim = size(meas,1) ; %dataset dimension
dim = n_sim_SOM;
feat = size(meas,2) ;%number of features 
cl = length(unique(species)) ; %number of classes
%disp(meas)
%disp(species)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Step 1: Build the training and test data for SOM

% The names of the features:
feat_names = {'FT_LOFA';'FT_RIA';'FT_2ndCYCLE';'MAG_LOFA';'MAG_RIA';'MAG_2ndCYCLE'};
%feat_names = {'FT_LOFA';'MAG_LOFA'};

%%%%%%%%%%%%%%%%%%%%   FILL IN   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%n_tr = round(0.8*n_sim_total); %define the training percentage
%n_ts = n_sim_total-n_tr; %define the test percentage

%hint: use ranperm to generate random permutation of indices for each class
%in the dataset
%r1 = randperm(length(tr)); %random indices for the first class
%r2 = randperm(50); %random indices for the second class
%r3 = randperm(50); %random indices for the third class

%Cutting of the dataset
%input = meas(1:50,:);
%in2=meas(51:100,:);
%in3=meas(101:150,:);

%ut1=species(1:50);
%out2=species(51:100);
%out3=species(101:150);


% Training data with dim*tr rows and 4 features (SL, SW, PL, and PW):
%train = meas((1:n_tr),:);
train = meas(train_idx,:);

%train2 =in2(r2(1:50*tr),:);

%train3 =in3(r3(1:50*tr),:);

%train=[train1; train2; train3];

% Labels of the training data:
%train_labels = species(1:n_tr)';
train_labels = species(train_idx)';

%train_labels2 = out2(r2(1:50*n_tr));
%train_labels3 = out3(r3(1:50*n_tr));

%train_labels=[train_labels1;train_labels2;train_labels3];

% Testing data with dim*ts rows and 4 features (SL, SW, PL, and PW):
%test = meas((n_tr+1:end),:);
test = meas(test_idx,:);

%test2 =in2(r2(50*n_tr+1:end),:);
%test3 =in3(r3(50*n_tr+1:end),:);

%test=[test1; test2;test3];

%test_labels = species(n_tr+1:end)';
test_labels = species(test_idx)';

% test_labels2=out2(r2(50*n_tr+1:end));
% test_labels3=out3(r3(50*n_tr+1:end));
% 
% test_labels=[test_labels1;test_labels2;test_labels3];

% Build the training data struct for SOM (use som_data_struct)
sD_train = som_data_struct(train,'name','train_data','labels',train_labels,'comp_names',feat_names); 

% Normalize the data with variance = 1 for each feature (use som_normalize 
% with option 'var')
sD_train_norm = som_normalize(sD_train,'var');
%
% Build the testing data struct for SOM (use som_data_struct)
sD_test = som_data_struct(test,'name','test_data','comp_names',feat_names);

% Normalize the test set using the mean and variance of the training set for
% each feature
% hint: look at the variable sD_train_norm.comp_norm

sD_test_norm = sD_test;
sD_test_norm.comp_norm(:) = sD_train_norm.comp_norm(:);

train_mean = [sD_train_norm.comp_norm{1}.params(1), sD_train_norm.comp_norm{2}.params(1),sD_train_norm.comp_norm{3}.params(1), sD_train_norm.comp_norm{4}.params(1),sD_train_norm.comp_norm{5}.params(1), sD_train_norm.comp_norm{6}.params(1)];
train_std = [sD_train_norm.comp_norm{1}.params(2),sD_train_norm.comp_norm{2}.params(2),sD_train_norm.comp_norm{3}.params(2),sD_train_norm.comp_norm{4}.params(2),sD_train_norm.comp_norm{5}.params(2),sD_train_norm.comp_norm{6}.params(2)];
% train_mean = [sD_train_norm.comp_norm{1}.params(1), sD_train_norm.comp_norm{2}.params(1)];
% train_std = [sD_train_norm.comp_norm{1}.params(2),sD_train_norm.comp_norm{2}.params(2)];

for k=1:feat
    sD_test_norm.data(:,k) = (sD_test.data(:,k)-train_mean(k)) / train_std(k);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Step 2: Train the SOM (use som_make and som_autolabel)

%%%%%%%%%%%%%%%%%%%%   FILL IN   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
grid_dim = round(sqrt(n_sim_SOM));
sM = som_make(sD_train_norm,'msize',[grid_dim grid_dim]);
sM = som_autolabel(sM,sD_train_norm,'vote');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Step 3: Basic visualization

figure()
som_show(sM,'umat','all','comp','all','empty','Labels','norm','d')
som_show_add('label',sM,'subplot',8)

figure()
% Plot of the U-Matrix and the map units' Labels
colormap(1-gray)
som_show(sM,'umat','all','empty','Labels','norm','d')
som_show_add('label',sM,'subplot',2)

% Step 4: Evaluate the class assigned by the trained SOM to the test 
%          samples (use som_hits)
hits = som_hits(sM,sD_test);

%%%%%%%%%%%%%%%%%%%%   FILL IN   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % Sample #1 (test data of class "Setosa")
% Dsample1 = sD_test_norm.data(1:floor(n_ts/cl),:); 
% h1 = som_hits(sM,Dsample1); 
% 
% % Sample #2 (test data of class "Virginica")
% Dsample2 = sD_test_norm.data(floor(n_ts/cl)+1:end,:); 
% h2 = som_hits(sM,Dsample2); 
% 
% % Sample #3 (test data of class "Versicolor")
% % Dsample3 = sD_test_norm.data(2*dim*n_ts/cl+1:3*dim*n_ts/cl,:); 
% % h3 = som_hits(sM,Dsample3); 

ts = n_ts/n_sim_SOM;

% Sample #1 (test data of class "Setosa")
Dsample1 = sD_test_norm.data(1:dim*ts/cl,:); 
h1 = som_hits(sM,Dsample1); 
 
% Sample #2 (test data of class "Virginica")
Dsample2 = sD_test_norm.data(dim*ts/cl+1:2*dim*ts/cl,:); 
h2 = som_hits(sM,Dsample2); 
 
% Sample #3 (test data of class "Versicolor")
Dsample3 = sD_test_norm.data(2*dim*ts/cl+1:3*dim*ts/cl,:); 
h3 = som_hits(sM,Dsample3); 

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Step 5: Visualize the test set on trained SOM

figure()
colormap(1-gray)
som_show(sM,'umat','all','empty','Labels','norm','d')
% som_show_add('label',sM,'subplot',2)
A1=som_show_add('hit',h1,'Markercolor','g'); % Test Sample 1
A2=som_show_add('hit',h2,'Markercolor','r'); % Test Sample 2
A3=som_show_add('hit',h3,'Markercolor','y'); % Test Sample 3
legend([A1 A2 A3], 'Safe', 'Failed', 'Near miss')

% What could be a strategy for assigning the class to each test samples?


%%

% Step 6: Create confusion matrix and calculate error for the test set

% Predicted labels based on SOM hits on test data
predicted_labels = [];
true_labels = test_labels;

% For each sample in the test set, find the BMU (Best Matching Unit) on the SOM
for i = 1:size(sD_test_norm.data, 1)
    sample = sD_test_norm.data(i, :);
    bmu = som_bmus(sM, sample);  % Get BMU for the sample
    predicted_labels{i} = sM.labels{bmu};  % Use the label of the BMU as predicted label
end

% Convert cell arrays of labels to categorical arrays for comparison
true_labels_categorical = categorical(true_labels);
predicted_labels_categorical = categorical(predicted_labels);

% Create confusion matrix
conf_matrix = confusionmat(true_labels_categorical, predicted_labels_categorical);

% Calculate classification error per class
total_samples = sum(conf_matrix, 2);  % Total samples per true class
correct_predictions = diag(conf_matrix);  % Correct predictions per true class
classification_error = 1 - (correct_predictions ./ total_samples);  % Error per class in percentage

% Display results
disp('Confusion Matrix:')
disp(conf_matrix)
disp('Classification Error per Class (%):')
disp(classification_error*100)


