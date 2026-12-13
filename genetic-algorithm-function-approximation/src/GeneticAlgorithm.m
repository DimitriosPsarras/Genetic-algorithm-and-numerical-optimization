%% Input/output data
f = @(u1, u2) sin(u1 + u2) .* sin(u2.^2);

u1_min = -1;
u1_max = 2;
u2_min = -2;
u2_max = 1;

%% training set και validation set
n_training = 15; % επιλογή 15 σημείων 
rng(42); % σταθερή στοχατικότητα αλγορίθμου   

u1_training = u1_min + (u1_max - u1_min) * rand(n_training, 1);
% gia rand = 1 => u1_training = u1_max
u2_training = u2_min + (u2_max - u2_min) * rand(n_training, 1);
y_training = f(u1_training, u2_training);

% validation set με διαφορετικά σημεία
n_validation = 20;
u1_val = u1_min + (u1_max - u1_min) * rand(n_validation, 1);
u2_val = u2_min + (u2_max - u2_min) * rand(n_validation, 1);
y_val = f(u1_val, u2_val);

%% GA και gaussian παράμετροι
% gaussian prameters
n_gaussians = 10; % αριθμός gaussian, αλλάζει από user
gaussian_params = 5; % c1, c2, σ1, σ2, w
chromosome_length = gaussian_params * n_gaussians; % μήκος ατόμου 

% κάθε άτομο έχει δικές του παραμέτρους για τις κατανομές 

% GA parameters
num_generations = 300;
crossover_rate = 0.85;
mutation_rate = 0.15;
elite_count = 4;

%% Genetic Algorithm
% 1. Αρχικοποίηση πληθυσμού
population_size = 100;
population = initialize_population(population_size, chromosome_length, ...
    u1_min, u1_max, u2_min, u2_max, n_gaussians);

% 2. Ορισμός fitness function
% Χρησιμοποιούμε Mean Squared Error (MSE)
fitness_function = @(params) -calculate_mse(params, u1_training, u2_training, ...
    y_training, n_gaussians);
% Αρνητικό MSE γιατί θέλουμε μεγιστοποίηση (μικρότερο error = καλύτερο)

% preallocating data storage arrays
best_fitness_data = zeros(num_generations, 1);
avg_fitness_data = zeros(num_generations, 1);
val_mse_data = zeros(num_generations, 1);
best_params_data = cell(num_generations, 1);

% 3. Generations loop
for generation = 1:num_generations

    fitness = zeros(population_size, 1);

    for i = 1:population_size
        fitness(i) = fitness_function(population(i, :));
    end

    % data plots
    [best_fitness, best_idx] = max(fitness); % max γιατί <0
    avg_fitness = mean(fitness);
    best_fitness_data(generation) = best_fitness;
    avg_fitness_data(generation) = avg_fitness;
    best_params_data{generation} = population(best_idx, :);

    best_mse = -best_fitness;

    % Validation MSE (κάθε 20 γενεές)
    if mod(generation, 20) == 0 || generation == 1
        val_predictions = zeros(n_validation, 1);
        for i = 1:n_validation
            val_predictions(i) = evaluate_rbf(u1_val(i), u2_val(i), ...
                best_params_data{generation}, n_gaussians);
        end
        val_mse = mean((y_val - val_predictions).^2);
        val_mse_data(generation) = val_mse;
    end

    % Υπολογισμός πραγματικού MSE (θετικό)
    best_mse = -best_fitness;
    
    %% ΕΛΕΓΧΟΣ ΣΥΓΚΛΙΣΗΣ-ΣΥΝΘΗΚΗ ΤΕΡΜΑΤΙΣΜΟΥ
    if generation > 50
        recent_improvement = abs(best_fitness_data(generation) - ...
                                  best_fitness_data(generation-50));
        if recent_improvement < 1e-6
            fprintf('Σύγκλιση επιτεύχθηκε στη γενιά %d\n', generation);
            break;
        end
    end

    %% ΔΗΜΙΟΥΡΓΙΑ ΝΕΟΥ ΠΛΗΘΥΣΜΟΥ

    % selection (Tournament)
    selected_population = tournament_selection(population, fitness, population_size);
   
    new_population = zeros(population_size, chromosome_length);
    
    % Elitism
    [~, sorted_idx] = sort(fitness, 'descend');
    for i = 1:elite_count
        new_population(i, :) = population(sorted_idx(i), :);
    end
    
    % Crossover και Mutation
    for i = (elite_count+1):2:population_size
        parent1 = selected_population(i, :);
        if i+1 <= population_size
            parent2 = selected_population(i+1, :);
        else
            parent2 = selected_population(randi(population_size), :);
        end
        
        % sbx crossover
        if rand < crossover_rate
            [offspring1, offspring2] =  sbx_crossover(parent1, parent2, ...
                n_gaussians, u1_min, u1_max, u2_min, u2_max);
        else
            offspring1 = parent1;
            offspring2 = parent2;
        end
        
        % mutation
        offspring1 = mutate(offspring1, mutation_rate, u1_min, u1_max, ...
            u2_min, u2_max, generation, num_generations, n_gaussians);
        offspring2 = mutate(offspring2, mutation_rate, u1_min, u1_max, ...
            u2_min, u2_max, generation, num_generations, n_gaussians);
        
        new_population(i, :) = offspring1;

        if i+1 <= population_size
            new_population(i+1, :) = offspring2;
        end
    end
    
    population = new_population;

end

%% ΑΠΟΤΕΛΕΣΜΑΤΑ KAI ΔΙΑΓΡΑΜΜΑΤΑ
best_params = best_params_data{end};
fprintf('Τελικό MSE (training): %.6f\n', -best_fitness_data(end));

% Validation error
y_pred_val = zeros(n_validation, 1);
for i = 1:n_validation
    y_pred_val(i) = evaluate_rbf(u1_val(i), u2_val(i), best_params, n_gaussians);
end
mse_val = mean((y_val - y_pred_val).^2);
fprintf('MSE (validation): %.6f\n', mse_val);

% Εμφάνιση παραμέτρων κάθε Gaussian
fprintf('\nΠαράμετροι Gaussian συναρτήσεων:\n');
for g = 1:n_gaussians
    idx_start = (g-1)*5 + 1;
    c1 = best_params(idx_start);
    c2 = best_params(idx_start + 1);
    sigma1 = best_params(idx_start + 2);
    sigma2 = best_params(idx_start + 3);
    w = best_params(idx_start + 4);
    fprintf('  Gaussian %d: c1=%.4f, c2=%.4f, σ1=%.4f, σ2=%.4f, w=%.4f\n', ...
        g, c1, c2, sigma1, sigma2, w);
end

% Grid για plots
[U1_grid, U2_grid] = meshgrid(linspace(u1_min, u1_max, 50), ...
                               linspace(u2_min, u2_max, 50));
Z_true = f(U1_grid, U2_grid);
Z_approx = zeros(size(U1_grid));

for i = 1:size(U1_grid, 1)
    for j = 1:size(U1_grid, 2)
        Z_approx(i, j) = evaluate_rbf(U1_grid(i,j), U2_grid(i,j), ...
                                       best_params, n_gaussians);
    end
end

%%%%%%%%%%%%%%%%%%% figure 1
figure('Name', 'Σύγκριση f vs RBF', 'Position', [100, 100, 1400, 600]);

% Subplot 1: Πραγματική συνάρτηση
subplot(1, 2, 1);
surf(U1_grid, U2_grid, Z_true, 'EdgeColor', 'none', 'FaceAlpha', 0.9);
title('Πραγματική Συνάρτηση f(u_1, u_2)', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('u_1', 'FontSize', 12);
ylabel('u_2', 'FontSize', 12);
zlabel('f', 'FontSize', 12);
colorbar;
view(-30, 30);
caxis([-1 1]);  % Σταθερή κλίμακα χρωμάτων
grid on;
set(gca, 'FontSize', 11);

% Subplot 2: Προσέγγιση RBF
subplot(1, 2, 2);
surf(U1_grid, U2_grid, Z_approx, 'EdgeColor', 'none', 'FaceAlpha', 0.9);
title(sprintf('Προσέγγιση RBF (%d Gaussians)', n_gaussians), ...
    'FontSize', 14, 'FontWeight', 'bold');
xlabel('u_1', 'FontSize', 12);
ylabel('u_2', 'FontSize', 12);
zlabel('ŷ', 'FontSize', 12);
colorbar;
view(-30, 30);
caxis([-1 1]);  % Ίδια κλίμακα για σύγκριση
grid on;
set(gca, 'FontSize', 11);

%%%%%%%%%%%%%%%%%%%% figure 2
figure('Name', 'Σφάλμα Προσέγγισης', 'Position', [150, 150, 700, 600]);

error_surf = abs(Z_true - Z_approx);
max_error = max(error_surf(:));
mean_error = mean(error_surf(:));
median_error = median(error_surf(:));
std_error = std(error_surf(:));

surf(U1_grid, U2_grid, error_surf, 'EdgeColor', 'none', 'FaceAlpha', 0.9);
title(sprintf('Απόλυτο Σφάλμα |f - ŷ|\nMax: %.4f, Mean: %.4f', ...
    max_error, mean_error), 'FontSize', 14, 'FontWeight', 'bold');
xlabel('u_1', 'FontSize', 12);
ylabel('u_2', 'FontSize', 12);
zlabel('|Error|', 'FontSize', 12);
colorbar;
colormap('hot');  %  κόκκινο = μεγάλο σφάλμa
view(-30, 30);
grid on;
set(gca, 'FontSize', 11);

%%%%%%%%%%%%%%%%%%% figure 3
figure('Name', 'Κέντρα RBF & Δεδομένα', 'Position', [200, 200, 800, 700]);

contourf(U1_grid, U2_grid, Z_true, 20, 'LineStyle', 'none');
hold on;

% Training points (κόκκινα κύκλοι)
h1 = plot(u1_training, u2_training, 'o', 'MarkerSize', 10, ...
    'MarkerEdgeColor', 'w', 'MarkerFaceColor', 'r', 'LineWidth', 2);

% Validation points (μπλε τετράγωνα)
h2 = plot(u1_val, u2_val, 's', 'MarkerSize', 8, ...
    'MarkerEdgeColor', 'w', 'MarkerFaceColor', 'b', 'LineWidth', 1.5);

% Κέντρα Gaussians (μαύρα αστέρια)
centers_u1 = zeros(n_gaussians, 1);
centers_u2 = zeros(n_gaussians, 1);
for g = 1:n_gaussians
    idx = (g-1)*5 + 1;
    centers_u1(g) = best_params(idx);
    centers_u2(g) = best_params(idx+1);
end
h3 = plot(centers_u1, centers_u2, '*', 'MarkerSize', 15, ...
    'MarkerEdgeColor', 'k', 'LineWidth', 2.5);

% Προσθήκη ελλείψεων γύρω από κέντρα (δείχνει το εύρος σ)
for g = 1:n_gaussians
    idx = (g-1)*5 + 1;
    sigma1 = best_params(idx+2);
    sigma2 = best_params(idx+3);
    
    % Ελλειψη που αντιπροσωπεύει το 1-sigma εύρος
    theta = linspace(0, 2*pi, 50);
    ellipse_u1 = centers_u1(g) + sigma1 * cos(theta);
    ellipse_u2 = centers_u2(g) + sigma2 * sin(theta);
    plot(ellipse_u1, ellipse_u2, 'k--', 'LineWidth', 0.5, ...
        'Color', [0.3 0.3 0.3 0.5]);  % Ημιδιαφανές
end

xlabel('u_1', 'FontSize', 12);
ylabel('u_2', 'FontSize', 12);
title('Κέντρα Gaussian RBF & Σημεία Δεδομένων', ...
    'FontSize', 14, 'FontWeight', 'bold');
legend([h1, h2, h3], {'Training Points', 'Validation Points', 'RBF Centers'}, ...
    'Location', 'best', 'FontSize', 11);
colorbar;
grid on;
axis equal;
xlim([u1_min u1_max]);
ylim([u2_min u2_max]);
set(gca, 'FontSize', 11);

%%%%%%%%%%%%%%%%%% figure 4
figure('Name', 'Σύγκλιση Γενετικού Αλγορίθμου', 'Position', [250, 250, 1100, 800]);

% Υπολογισμός τελικών τιμών
final_best_mse = -best_fitness_data(end);
final_avg_mse = -avg_fitness_data(end);

% ========== ΡΟΗ 1: TRAINING MSE - ΓΡΑΜΜΙΚΗ ΚΛΙΜΑΚΑ ==========
subplot(2, 2, 1);
plot(1:length(best_fitness_data), -best_fitness_data, 'b-', 'LineWidth', 2.5);
hold on;
plot(1:length(avg_fitness_data), -avg_fitness_data, 'r--', 'LineWidth', 2);
xlabel('Γενεά', 'FontSize', 12);
ylabel('MSE (γραμμική κλίμακα)', 'FontSize', 12);
title('Training MSE - Γραμμική Κλίμακα', 'FontSize', 13, 'FontWeight', 'bold');
legend({'Καλύτερο MSE', 'Μέσο MSE'}, 'Location', 'best', 'FontSize', 10);
grid on;
set(gca, 'FontSize', 11);

% Προσθήκη annotation με τελική τιμή
text(length(best_fitness_data)*0.6, max(-best_fitness_data)*0.7, ...
    sprintf('Τελικό: %.6f', final_best_mse), ...
    'FontSize', 10, 'BackgroundColor', 'w', 'EdgeColor', 'k', ...
    'HorizontalAlignment', 'center');

% ========== ΡΟΗ 2: TRAINING MSE - ΛΟΓΑΡΙΘΜΙΚΗ ΚΛΙΜΑΚΑ ==========
subplot(2, 2, 2);
semilogy(1:length(best_fitness_data), -best_fitness_data, 'b-', 'LineWidth', 2.5);
hold on;
semilogy(1:length(avg_fitness_data), -avg_fitness_data, 'r--', 'LineWidth', 2);
xlabel('Γενεά', 'FontSize', 12);
ylabel('MSE (λογαριθμική κλίμακα)', 'FontSize', 12);
title('Training MSE - Λογαριθμική Κλίμακα', 'FontSize', 13, 'FontWeight', 'bold');
legend({'Καλύτερο MSE', 'Μέσο MSE'}, 'Location', 'best', 'FontSize', 10);
grid on;
set(gca, 'FontSize', 11);

% Προσθήκη annotation
ylims = get(gca, 'YLim');
text(length(best_fitness_data)*0.6, 10^(log10(ylims(1)) + 0.3*(log10(ylims(2))-log10(ylims(1)))), ...
    sprintf('Τελικό: %.6f', final_best_mse), ...
    'FontSize', 10, 'BackgroundColor', 'w', 'EdgeColor', 'k', ...
    'HorizontalAlignment', 'center');

subplot(2, 2, 3);
valid_gens = find(val_mse_data > 0);
if ~isempty(valid_gens)
    plot(valid_gens, val_mse_data(valid_gens), 'g-', ...
        'LineWidth', 2.5, 'Marker', 'o', 'MarkerSize', 6, ...
        'MarkerFaceColor', 'g', 'MarkerEdgeColor', 'k');
    xlabel('Γενεά', 'FontSize', 12);
    ylabel('Validation MSE', 'FontSize', 12);
    title('Εξέλιξη Validation Error', 'FontSize', 13, 'FontWeight', 'bold');
    grid on;
    set(gca, 'FontSize', 11);
    
    % Τελική τιμή validation
    final_val_mse = val_mse_data(valid_gens(end));
    text(valid_gens(end)*0.5, max(val_mse_data(valid_gens))*0.7, ...
        sprintf('Τελικό Val MSE: %.6f', final_val_mse), ...
        'FontSize', 10, 'BackgroundColor', 'w', 'EdgeColor', 'k', ...
        'HorizontalAlignment', 'center');
end
%% Βοηθητικές συναρτήσεις 

% Αρχικοποίηση πλυθησμού

function population = initialize_population(pop_size, chrom_length, ...
                                           u1_min, u1_max, u2_min, u2_max, num_gaussians)
    
    population = zeros(pop_size, chrom_length); % population_size = πλήθος γραμμών
    
    for i = 1:pop_size
        for g = 1:num_gaussians
            idx = (g-1)*5 + 1;
            
            % c1, c2 μέσα στα όρια
            population(i, idx) = u1_min + (u1_max - u1_min) * rand;
            population(i, idx + 1) = u2_min + (u2_max - u2_min) * rand;
            
            % σ1, σ2 > 0
            population(i, idx + 2) = 0.3 + 0.8 * rand;
            population(i, idx + 3) = 0.3 + 0.8 * rand;
            
            % -1 <= w <= 1 
            population(i, idx + 4) = -1 + 2 * rand;
        end
    end
end

% Οριμός Fitness function

function output = evaluate_rbf(u1, u2, params, num_gaussians)
    % Υπολογίζει την έξοδο των RBF κάθε ατόμου
    output = 0;
    for g = 1:num_gaussians
        idx = (g-1)*5 + 1;
        c1 = params(idx);
        c2 = params(idx + 1);
        sigma1 = params(idx + 2);
        sigma2 = params(idx + 3);
        w = params(idx + 4);
        
        % Gaussian RBF
        gauss = exp(-((u1 - c1)^2 / (2*sigma1^2) + ...
                      (u2 - c2)^2 / (2*sigma2^2)));
        output = output + w * gauss;
    end
end

% συνάρτηση που υπολογίζει MSE

function mse = calculate_mse(params, u1_data, u2_data, y_data, num_gaussians)
    % Υπολογίζει το Mean Squared Error
    n = length(y_data);
    predictions = zeros(n, 1);
    
    for i = 1:n
        predictions(i) = evaluate_rbf(u1_data(i), u2_data(i), params, num_gaussians);
    end
    
    mse = mean((y_data - predictions).^2);
end

%% Συναρτήσεις loop γενιών

function selected = tournament_selection(population, fitness, pop_size)
    
    selected = zeros(size(population));
    tournament_size = 3; % k=3
    
    for i = 1:pop_size
        % Επιλέγουμε τυχαία 3 άτομα
        candidates = randi(pop_size, tournament_size, 1);
        [~, winner_idx] = max(fitness(candidates));
        selected(i, :) = population(candidates(winner_idx), :);
    end
end

function [offspring1, offspring2] = sbx_crossover(parent1, parent2, num_gaussians, ...
                                                  u1_min, u1_max, u2_min, u2_max)
    eta_c = 15;
    pc = 0.9;
    
    chromosome_length = length(parent1);
    offspring1 = parent1;
    offspring2 = parent2;
    
    lb = zeros(1, chromosome_length);
    ub = zeros(1, chromosome_length);
    
    for g = 1:num_gaussians
        idx = (g-1)*5 + 1;
        lb(idx) = u1_min;      ub(idx) = u1_max;
        lb(idx+1) = u2_min;    ub(idx+1) = u2_max;
        lb(idx+2) = 0.05;      ub(idx+2) = 3.0;
        lb(idx+3) = 0.05;      ub(idx+3) = 3.0;
        lb(idx+4) = -3.0;      ub(idx+4) = 3.0;  
    end
    
    for i = 1:chromosome_length
        if rand <= pc
            if abs(parent1(i) - parent2(i)) > 1e-14
                x1 = min(parent1(i), parent2(i));
                x2 = max(parent1(i), parent2(i));
                
                u = rand;
                if u <= 0.5
                    beta = (2*u)^(1/(eta_c + 1));
                else
                    beta = (1/(2*(1 - u)))^(1/(eta_c + 1));
                end
                
                offspring1(i) = 0.5*((1 + beta)*x1 + (1 - beta)*x2);
                offspring2(i) = 0.5*((1 - beta)*x1 + (1 + beta)*x2);
            else
                offspring1(i) = parent1(i);
                offspring2(i) = parent2(i);
            end
        else
            offspring1(i) = parent1(i);
            offspring2(i) = parent2(i);
        end
        
        offspring1(i) = max(lb(i), min(ub(i), offspring1(i)));
        offspring2(i) = max(lb(i), min(ub(i), offspring2(i)));
    end
end

function offspring = mutate(individual, mut_rate, u1_min, u1_max, ...
                           u2_min, u2_max, generation, max_gen, num_gaussians)

    offspring = individual;
    
    % μειώνουμε την ένταση μετάλλαξης με το χρόνο
    mutation_strength = 1.0 * (1 - generation/max_gen)^2;
    
    for g = 1:num_gaussians
        idx = (g-1)*5 + 1;
        
        % Μετάλλαξη κέντρου c1
        if rand < mut_rate
            offspring(idx) = offspring(idx) + ...
                mutation_strength * (u1_max - u1_min) * 0.1 * randn;
            offspring(idx) = max(u1_min, min(u1_max, offspring(idx)));
        end
        
        % Μετάλλαξη κέντρου c2
        if rand < mut_rate
            offspring(idx+1) = offspring(idx+1) + ...
                mutation_strength * (u2_max - u2_min) * 0.1 * randn;
            offspring(idx+1) = max(u2_min, min(u2_max, offspring(idx+1)));
        end
        
        % Μετάλλαξη σ1
        if rand < mut_rate
            offspring(idx+2) = offspring(idx+2) + ...
                mutation_strength * 0.3 * randn;
            offspring(idx+2) = max(0.05, min(3, offspring(idx+2)));
        end
        
        % Μετάλλαξη σ2
        if rand < mut_rate
            offspring(idx+3) = offspring(idx+3) + ...
                mutation_strength * 0.3 * randn;
            offspring(idx+3) = max(0.05, min(3, offspring(idx+3)));
        end

        if rand < mut_rate
            offspring(idx+4) = offspring(idx+4) + ...
                mutation_strength * 0.5 * randn;
            offspring(idx+4) = max(-3, min(3, offspring(idx+4)));  % w ∈ [-3, 3]
        end

    end
end

