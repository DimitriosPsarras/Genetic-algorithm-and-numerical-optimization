% symbolic function
syms x y;
fs = (x^3)*exp(-x^2-y^4);
% τα αρχικά σημεία αλλάζουν χειροκίνητα
[std1, it1, A] = lavenberg_marquardt(fs, [-1; -1]);
[std2, it2] = lavenberg_marquardt_golden_section(fs, [-1; -1]);
[std3, it3] = lavenberg_marquardt_armijo(fs, [-1; -1]);

% lavenberg_marquardt method gamma_k const
function[minimum, k, xkData] = lavenberg_marquardt(f, x0)
    
    epsilon = 0.01; % gradient < epsilon stops algorithm
    k = 0; % initialize num of iterations
    
    syms x y; % symbolic variables
    gradsym = gradient(f, [x; y]); % symbolic gradient of f(x)
    grad = matlabFunction(gradsym, 'Vars', {[x; y]}); % anonymous gradient
    g = grad(x0); % evaluate gradient at x0
    
    hes_sym = hessian(f, [x; y]); % symbolic hessian matrix
    hes_anonymous = matlabFunction(hes_sym, 'Vars', {[x; y]});
    
    gamma_k = 0.6; % gamma const
    
    x_k = x0;
    f_anonymous = matlabFunction(f, 'Vars', {[x;y]});
    mk = 1e-2; % λ = 0.01

    i = 1;
    itSum = 1000;
    kData = NaN(1, itSum);
    fData = NaN(1, itSum);
    %
    xkData = NaN(2, itSum);

    % f(x0) for k = 0
    kData(i) = k;
    fData(i) = f_anonymous(x_k);
    %
    xkData(:,i) = x_k;

    while norm(g) > epsilon

        % LM algoritm
       
        LM = hes_anonymous(x_k) + mk * eye(2);

        [~, flag] = chol(LM);

        while flag ~= 0

            mk = mk * 10;
            LM = hes_anonymous(x_k) + mk * eye(2);
            [~, flag] = chol(LM);

        end
        
        B = - g;
        dk = double(linsolve(LM, B));

        x_k1 = x_k + gamma_k * dk;

        if f_anonymous(x_k1) < f_anonymous(x_k)
            mk = mk / 10;
            x_k = x_k1;
        else
            mk = mk * 10;
        end

        g = grad(x_k);
        k = k + 1;

        i = i + 1;
        kData(i) = k;
        fData(i) = f_anonymous(x_k);
        %
        xkData(:,i) = x_k;
    end

    minimum = x_k;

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

% LM method gamma_k minimizes f( xk + gk * dk )
% with golden section
function[minimum, k] = lavenberg_marquardt_golden_section(f, x0)
    
    epsilon = 0.01; % gradient < epsilon stops algorithm
    k = 0; % num of iterations
    
    syms x y; % symbolic variables
    gradsym = gradient(f, [x; y]); % symbolic gradient of f(x)
    grad = matlabFunction(gradsym, 'Vars', {[x; y]}); % anonymous gradient
    g = grad(x0); % evaluate gradient at x0
    
    hes_symbolic = hessian(f, [x; y]); % symbolic hessian matrix
    hes_anonymous = matlabFunction(hes_symbolic, 'Vars', {[x; y]});

    % initialize algorithm
    x_k = x0;

    f_anonymous = matlabFunction(f, 'Vars', {[x;y]});

    mk = 1e-1; % λ = 0.01

    i = 1;
    itSum = 1000;
    kData = NaN(1, itSum);
    fData = NaN(1, itSum);

    % f(x0) for k = 0
    kData(i) = k;
    fData(i) = f_anonymous(x_k);

    while norm(g) > epsilon

        % LM algoritm

        LM = hes_anonymous(x_k) + mk * eye(2);

        [~, flag] = chol(LM);

        while flag ~= 0

            mk = mk * 10;
            LM = hes_anonymous(x_k) + mk * eye(2);
            [~, flag] = chol(LM);

        end

        B = - g;
        dk = double(linsolve(LM, B));

        % gamma_k for f(xk + gamma * dk) --> min
        phi =@(gk) f_anonymous( x_k + gk * dk );
        gamma_k = Golden_Section(phi, 0, 2, 1e-3);
        x_k = x_k + gamma_k * dk;

        g = grad(x_k);
        k = k + 1;

        i = i + 1;
        kData(i) = k;
        fData(i) = f_anonymous(x_k);
    end
   
    minimum = x_k;

    kData = kData(1:i);
    fData = fData(1:i);

    figure()
    plot(kData, fData, 'r-o', 'MarkerFaceColor', 'r')
    title('Σύγκλιση της f(x) = (x^3)*exp(-x^2-y^4) με μέθοδο χρυσού τομέα')
    xlabel('Επαναλήψεις')
    ylabel('Αντικειμενική συνάρτηση f(x)')
end

% LM method with armijo rule
function[minimum, k] = lavenberg_marquardt_armijo(f, x0)
    
    epsilon = 0.01;
    k = 0;
    
    syms x y;
    gradsym = gradient(f, [x; y]);
    grad = matlabFunction(gradsym, 'Vars', {[x; y]});
    g = grad(x0);
    
    hes_sym = hessian(f, [x; y]);
    hes_anonymous = matlabFunction(hes_sym, 'Vars', {[x; y]});
    
    x_k = x0; % x_k given
    mk = 1e-2; % λ = 0.01

    % variables for f(x_k) - f(x_{k+1}) >= 
    %  - a*(b^mk)*s*(dk^T)*gradient(x_k)

    a = 0.1;
    b = 0.5;
    s = 2; % initial step

    f_anonymous = matlabFunction(f, 'Vars', {[x; y]});


    i = 1;
    itSum = 1000;
    kData = NaN(1, itSum);
    fData = NaN(1, itSum);

    % f(x0) for k = 0
    kData(i) = k;
    fData(i) = f_anonymous(x_k);

    while norm(g) > epsilon

        % LM algoritm

        LM = hes_anonymous(x_k) + mk * eye(2);

        [~, flag] = chol(LM);

        while flag ~= 0

            mk = mk * 10;
            LM = hes_anonymous(x_k) + mk * eye(2);
            [~, flag] = chol(LM);

        end

        B = - g;
        dk = double(linsolve(LM, B));

        mk = 0;
        gamma_k = s * ( b ^ mk );
        x_k1 = x_k + gamma_k * dk;

        % armijo algorithm
        while f_anonymous(x_k1) > f_anonymous(x_k) + a * gamma_k * transpose(dk) * grad(x_k)
            
            mk = mk + 1;
            gamma_k = s * ( b ^ mk ) ;
            x_k1 = x_k + gamma_k * dk;

        end

        x_k = x_k1;

        g = grad(x_k);
        k = k + 1;

        i = i + 1;
        kData(i) = k;
        fData(i) = f_anonymous(x_k);

    end

    minimum = x_k;
    
    kData = kData(1:i);
    fData = fData(1:i);

    figure()
    plot(kData, fData, 'r-o', 'MarkerFaceColor', 'r')
    title('Σύγκλιση της f(x) = (x^3)*exp(-x^2-y^4) με armijo κανόνα')
    xlabel('Επαναλήψεις')
    ylabel('Αντικειμενική συνάρτηση f(x)')
end




