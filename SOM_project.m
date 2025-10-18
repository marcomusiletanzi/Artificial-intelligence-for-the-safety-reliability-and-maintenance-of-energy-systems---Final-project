%% SOM with an application to iris dataset

addpath(genpath('SOM-Toolbox-master')) %install SOM.Toolbox in Matlab 
close all; clear all; clc

load MVLs.mat %load MVL dataset
load System_state.mat %load system state dataset

n_sim = length(MVL);
System_state = System_state(1:n_sim);

% Setting failure time to 100 s and magnitude to 0 in case of no failure
for i=1:n_sim
    MVL(i).Failure_time(find(MVL(i).Failure_time=="Safe")) = "100";
    MVL(i).Magnitude(find(MVL(i).Magnitude=="None")) = "0";
end

% Changing failure times and magnitudes from string to double
failure_times = zeros(n_sim, length(MVL(1).Failure_time));
magnitudes = zeros(n_sim, length(MVL(1).Magnitude));

for i=1:n_sim
    failure_times(i,:) = str2double(MVL(i).Failure_time);
    magnitudes(i,:) = str2double(MVL(i).Magnitude);
end


meas = [failure_times, magnitudes];
%meas = str2double(meas);
species = cellstr(System_state);

% % In order to have half safe and half failed scenarios
% safe_counter=0;
% failed_counter=0;
% safe_idx=[];
% failed_idx=[];
% for i=1:n_sim
%     if species(i)=="Safe" && safe_counter<=160
%         safe_counter=safe_counter+1;
%         safe_idx = [safe_idx, i];
%     elseif species(i)=="Failed" && failed_counter<=160
%         failed_counter=failed_counter+1;
%         failed_idx = [failed_idx, i];
%     end
% end
% 
% n_sim=320;
% meas = meas([safe_idx, failed_idx],:);
% species = species([safe_idx, failed_idx]);

%%%%%%%%%%%%%%%%%%%%   FILL IN   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Check imported dataset: How many samples are there? How many features are 
% there? How many classes are there? Is the dataset balanced? 
% Are the samples ordered by class?

dim = size(meas,1) ; %dataset dimension
feat = size(meas,2) ;%number of features 
cl = length(unique(species)) ; %number of classes
%disp(meas)
%disp(species)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Step 1: Build the training and test data for SOM

% The names of the features:
feat_names = {'FT_Pump';'FT_RIA';'FT_Tsat';'MAG_Pump';'MAG_RIA';'MAG_Tsat'};

%%%%%%%%%%%%%%%%%%%%   FILL IN   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
n_tr = round(0.8*n_sim); %define the training percentage
n_ts = n_sim-n_tr; %define the test percentage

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
train = meas((1:n_tr),:);

%train2 =in2(r2(1:50*tr),:);

%train3 =in3(r3(1:50*tr),:);

%train=[train1; train2; train3];

% Labels of the training data:
train_labels = species(1:n_tr)';
%train_labels2 = out2(r2(1:50*n_tr));
%train_labels3 = out3(r3(1:50*n_tr));

%train_labels=[train_labels1;train_labels2;train_labels3];

% Testing data with dim*ts rows and 4 features (SL, SW, PL, and PW):
test = meas((n_tr+1:end),:);
%test2 =in2(r2(50*n_tr+1:end),:);
%test3 =in3(r3(50*n_tr+1:end),:);

%test=[test1; test2;test3];

test_labels = species(n_tr+1:end)';
% test_labels2=out2(r2(50*n_tr+1:end));
% test_labels3=out3(r3(50*n_tr+1:end));
% 
% test_labels=[test_labels1;test_labels2;test_labels3];

% Build the training data struct for SOM (use som_data_struct)
sD_train = som_data_struct(train,'name','train_data','labels',train_labels,'comp_names',feat_names); 

% Normalize the data with variance = 1 for each feature (use som_normalize 
% with option 'var')
sD_train_norm = som_normalize(sD_train,'var');
%%
% Build the testing data struct for SOM (use som_data_struct)
sD_test = som_data_struct(test,'name','test_data','comp_names',feat_names);

% Normalize the test set using the mean and variance of the training set for
% each feature
% hint: look at the variable sD_train_norm.comp_norm

sD_test_norm = sD_test;
sD_test_norm.comp_norm(:) = sD_train_norm.comp_norm(:);

train_mean = [sD_train_norm.comp_norm{1}.params(1), sD_train_norm.comp_norm{2}.params(1), sD_train_norm.comp_norm{3}.params(1), sD_train_norm.comp_norm{4}.params(1), sD_train_norm.comp_norm{5}.params(1), sD_train_norm.comp_norm{6}.params(1)];
train_std = [sD_train_norm.comp_norm{1}.params(2),sD_train_norm.comp_norm{2}.params(2),sD_train_norm.comp_norm{3}.params(2),sD_train_norm.comp_norm{4}.params(2), sD_train_norm.comp_norm{5}.params(2), sD_train_norm.comp_norm{6}.params(2)];

for k=1:feat
    sD_test_norm.data(:,k) = (sD_test.data(:,k)-train_mean(k)) / train_std(k);
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Step 2: Train the SOM (use som_make and som_autolabel)

%%%%%%%%%%%%%%%%%%%%   FILL IN   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
sM = som_make(sD_train_norm,'msize',[10 10]);
sM = som_autolabel(sM,sD_train_norm,'vote');
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Step 3: Basic visualization

figure()
som_show(sM,'umat','all','comp','all','empty','Labels','norm','d')
som_show_add('label',sM,'subplot',8)

figure()
% Plot of the U-Matrix and the map units' Labels
colormap(1-gray)
som_show(sM,'umat','all','empty','Labels','norm','d')
som_show_add('label',sM,'subplot',2)

%% Step 4: Evaluate the class assigned by the trained SOM to the test 
%          samples (use som_hits)
hits = som_hits(sM,sD_test);

%%%%%%%%%%%%%%%%%%%%   FILL IN   %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Sample #1 (test data of class "Setosa")
Dsample1 = sD_test_norm.data(1:floor(n_ts/cl),:); 
h1 = som_hits(sM,Dsample1); 
 
% Sample #2 (test data of class "Virginica")
Dsample2 = sD_test_norm.data(floor(n_ts/cl)+1:end,:); 
h2 = som_hits(sM,Dsample2); 
 
% Sample #3 (test data of class "Versicolor")
% Dsample3 = sD_test_norm.data(2*dim*n_ts/cl+1:3*dim*n_ts/cl,:); 
% h3 = som_hits(sM,Dsample3); 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Step 5: Visualize the test set on trained SOM

figure()
colormap(1-gray)
som_show(sM,'umat','all','empty','Labels','norm','d')
som_show_add('label',sM,'subplot',2)
A1=som_show_add('hit',h1,'Markercolor','r'); % Test Sample 1
A2=som_show_add('hit',h2,'Markercolor','g'); % Test Sample 2
%A3=som_show_add('hit',h3,'Markercolor','y'); % Test Sample 3
legend([A1 A2], 'Safe', 'Failed')

% What could be a strategy for assigning the class to each test samples?






% Get all field names of the structure
len=length(MVL1.MVL);
fields = fieldnames(MVL1.MVL);
% Loop through each field and add the string
for i = 1:numel(fields)
    fieldName = fields{i};           % Get the current field name
    for j=1:length(MVL6.MVL)
        MVL1.MVL(len+j).(fieldName) = MVL6.MVL(j).(fieldName);
    end
    %S.(fieldName) = [S.(fieldName), strToAdd];  % Concatenate the string to the field value
end
