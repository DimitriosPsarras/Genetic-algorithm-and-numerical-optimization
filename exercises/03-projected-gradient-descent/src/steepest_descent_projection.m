function[mini, k, kData, fData, xkData] = steepest_descent_projection(f, epsilon, sk ...
    , gamma_k, x0)
    %
    k = 1; % initialize num of iterations

    syms x y;       % creates symbolic variables for the gradient function

    f_anonymous = matlabFunction(f, 'Vars', {[x;y]});
    
    gradi_sym = gradient(f, [x; y]);       % evaluates symbolic gradient
    % anonymous gradient for evaluations
    gradi_handle = matlabFunction(gradi_sym, 'Vars', {[x; y]});

    x_k = x0;
    dk = - gradi_handle(x_k); % κατεύθηνση αρνητικής κλίσης

    % αρχικοποίηση πινάκων για αποθήκευση δεδομένων
    itSum = 500;
    kData = NaN(1, itSum);
    fData = NaN(1, itSum);
    xkData = NaN(2, itSum);

    i = 1;
    kData(i) = k;
    fData(i) = f_anonymous(x_k);
    xkData(:, i) = x_k; % βάζουμε : και όχι 2 γιατί με αριθμό δείχνουμε σε μία
    % θέση ενώ θέλουμε να βάλουμε διάνυσμα

    while true
        x_proj = x_k + sk * dk; % ψαχνουμε την προβολή του

        % ελέγχουμε αν είναι εφικτό
        x_proj(1) = max(-10, min(x_proj(1), 5)); % -10 <= x(1) <= 5
        x_proj(2) = max(-8, min(x_proj(2), 12)); % -8 <= x(2) <= 12


        x_bar = [x_proj(1); x_proj(2)]; 

        if norm(x_k - x_bar) <= epsilon || k > 500
            break;
        end

        x_k = x_k + gamma_k * (x_bar - x_k); % υπολογίζουμε το τελικό x_{k + 1}

        dk = -gradi_handle(x_k);

        k = k + 1;

        i = i + 1;
        kData(i) = k;
        fData(i) = f_anonymous(x_k);
        xkData(:, i) = x_k;
    end

    mini = x_k;
    kData = kData(1:i);
    fData = fData(1:i);
    xkData = xkData(:, 1:i);

end






