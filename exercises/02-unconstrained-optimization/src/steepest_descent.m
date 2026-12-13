% symbolic function
syms x y;
fs = (x^3)*exp(-x^2-y^4);
% τα αρχικά σημεία αλλάζουν χειροκίνητα
[std1, it1, A] = steepest_descent_method(fs, [-1; -1]);
[std2, it2] = steepest_descent_method_golden_section(fs, [-1; -1]);
[std3, it3] = steepest_descent_method_armijo(fs, [-1; -1]);

% steepest descent with armijo rule
function[min, k] = steepest_descent_method_armijo(f, x0)
    
    k = 0; % num of iterations
    epsilon = 0.01; % gradient < epsilon stops algorithm
    
    syms x y; % symbolic variables 
    gradi_sym = gradient(f, [x; y]); % symbolic gradient of f(x)
    gradi_f = matlabFunction(gradi_sym, 'Vars', {[x; y]}); % anonymous gradient 

    tran_gradi_sym = transpose(gradi_sym); % symbolic transpose gradient
    tran_gradi_f = matlabFunction(tran_gradi_sym, 'Vars', {[x; y]}); % anonymous transpose gradient

    % initialize algorithm
    x_k = x0;

    grad = gradi_f(x_k); % gradient at x0
    tran_grad = tran_gradi_f(x_k); % transpose gradient at x0

   
    dk = - grad;
    min = x_k; % return value of function


    % armijo conditions
    a = 0.001;
    b = 0.3;
    s = 2;
    m_k = 0;
    gamma_k = s * ( b ^ m_k ); % evaluate gamma_k for m_k = 0
    % if criterio 4 does not comply then changes value in the while loop until it
    % does

    f_anonymous = matlabFunction(f, 'Vars', {[x; y]});

    i = 1;
    itSum = 1000;
    kData = NaN(1, itSum);
    fData = NaN(1, itSum);

    % f(x0) for k = 0
    kData(i) = k;
    fData(i) = f_anonymous(x_k);

    while norm(grad) > epsilon
        
        % armijo
        x_k1 = x_k + gamma_k * dk;
        while f_anonymous(x_k1) > f_anonymous(x_k) + a* gamma_k * tran_grad * grad % criterio 4
            m_k = m_k + 1;
            gamma_k = s * ( b ^ m_k );
            x_k1 = x_k + gamma_k * dk;
        end
        
        x_k = x_k1;

        grad = gradi_f(x_k); % evaluates gradient(x_k)
        dk = -grad;
        tran_grad = tran_gradi_f(x_k); % evaluates transpose gradient(x_k)

        min = x_k; % store new x_k
        k = k + 1;

        i = i + 1;
        kData(i) = k;
        fData(i) = f_anonymous(x_k);
    end

    kData = kData(1:i);
    fData = fData(1:i);

    figure()
    plot(kData, fData, 'r-o', 'MarkerFaceColor', 'r')
    title('Σύγκλιση της f(x) = (x^3)*exp(-x^2-y^4) με κανόνα armijo')
    xlabel('Επαναλήψεις')
    ylabel('Αντικειμενική συνάρτηση f(x)')
end

% steepest descent with golden section
function[min, k] = steepest_descent_method_golden_section(f, x0)
    
    k = 0; % initialize num of iterations
    epsilon = 0.01; % gradient < epsilon stops algorithm
    
    syms x y; % creates symbolic variables for the gradient function
    gradi_sym = gradient(f, [x; y]); % evaluates symbolic gradient
    gradi_f = matlabFunction(gradi_sym, 'Vars', {[x; y]}); % anonymous gradient for evaluations
    grad = gradi_f(x0);
    
    % initialize algorithm
    x_k = x0;
    dk = - grad;

    f_anonymous = matlabFunction(f, 'Vars', {[x; y]});

    itSum = 1000;
    kData = NaN(1, itSum);
    fData = NaN(1, itSum);

    % f(x0) for k = 0
    i = 1;
    kData(i) = k;
    fData(i) = f_anonymous(x_k);
    
    while norm(grad) > epsilon

        % f(xk - gamma_k * gradient_f(x_k)) --> min
        phi =@(gk) f_anonymous(x_k + gk * dk);
        gamma_k = Golden_Section(phi, 0, 6, 0.01);

        x_k = x_k + gamma_k * dk;

        grad = gradi_f(x_k);
        dk = - grad;
        k = k + 1;

        i = i + 1;
        kData(i) = k;
        fData(i) = f_anonymous(x_k);

    end

    min = x_k;

    kData = kData(1:i);
    fData = fData(1:i);

    figure()
    plot(kData, fData, 'r-o', 'MarkerFaceColor', 'r')
    title('Σύγκλιση της f(x) = (x^3)*exp(-x^2-y^4) με golden section')
    xlabel('Επαναλήψεις')
    ylabel('Αντικειμενική συνάρτηση f(x)')
end

% steepest descent with gamma_k const
function[min, k, xkData] = steepest_descent_method(f, x0)
    
    k = 0; % initialize num of iterations
    epsilon = 0.01; % gradient < epsilon stops algorithm
    
    syms x y; % creates symbolic variables for the gradient function
    gradi_sym = gradient(f, [x; y]); % evaluates symbolic gradient
    gradi_f = matlabFunction(gradi_sym, 'Vars', {[x; y]}); % anonymous gradient for evaluations
    grad = gradi_f(x0);
    
    f_anonymous = matlabFunction(f, 'Vars', {[x;y]});

    x_k = x0;
    dk = - grad;
    min = x_k;
    gamma_k = 1; % gamma_k const

    itSum = 1000;
    kData = NaN(1, itSum);
    fData = NaN(1, itSum);
    xkData = NaN(2, itSum); % για τα contour plots
    
    % f(x0) for k = 0
    i = 1;
    kData(i) = k;
    fData(i) = f_anonymous(x_k);
    %
    xkData(:, i) = x_k;
   


    while norm(grad) > epsilon
        x_k = x_k + gamma_k * dk;

        grad = gradi_f(x_k);
        dk = - grad;

        min = x_k;
        k = k + 1;

        i = i + 1;
        kData(i) = k;
        fData(i) = f_anonymous(x_k);
        %
        xkData(:, i) = x_k;
    end

    kData = kData(1:i);
    fData = fData(1:i);
    %
    xkData = xkData(:, 1:i);

    figure()
    plot(kData, fData, 'r-o', 'MarkerFaceColor', 'r')
    title('Σύγκλιση της f(x) = (x^3)*exp(-x^2-y^4) με γ_κ σταθερό')
    xlabel('Επαναλήψεις')
    ylabel('Αντικειμενική συνάρτηση f(x)')
end

