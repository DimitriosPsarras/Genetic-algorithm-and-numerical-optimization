% symbolic function
syms x y;
fs = (x^3)*exp(-x^2-y^4);
% τα αρχικά σημεία αλλάζουν χειροκίνητα
[std1, it1] = newton(fs, [-1; -1]);
[std2, it2] = newton_golden_section(fs, [-1; -1]);
[std3, it3] = newton_armijo(fs, [-1; -1]);

% newton method gamma_k const
function[min, k] = newton(f, x0)
    
    epsilon = 0.001; % gradient < 0.001 stops algorithm
    k = 1; % num of iterations
    
    syms x y; % symbolic variables
    gradsym = gradient(f, [x; y]); % symbolic gradient of f(x)
    grad = matlabFunction(gradsym, 'Vars', {[x; y]}); % anonymous gradient
    g = grad(x0); % evaluate gradient at x0
    
    hes_sym = hessian(f, [x; y]); % hessian matrix
    hes_anonymous = matlabFunction(hes_sym, 'Vars', {[x;y]});

    dk_sym = - inv(hes_sym) * gradsym; % symbolic direction of algorithm
    dk = matlabFunction(dk_sym, 'Vars', {[x; y]});

    x_k = x0;
    gamma_k = 1; % gamma const

     while norm(g) > epsilon

        [~, flag] = chol(hes_anonymous(x_k));

        if flag == 0

            x_k = x_k + gamma_k * dk(x_k);

            g = grad(x_k);
            k = k + 1;

        else

            disp('Hessian not positive definite')
            break

        end

    end
   
    min = x_k;

end


% newton method gamma_k minimizes f( xk + gamma_k * dk ) 
% with golden section algorithm
function[min, k] = newton_golden_section(f, x0)
    
    epsilon = 0.005; % gradient < epsilon stops algorithm
    k = 1; % initialize num of iterations
    
    syms x y; % symbolic variables
    gradsym = gradient(f, [x; y]); % symbolic gradient of f(x)
    grad = matlabFunction(gradsym, 'Vars', {[x; y]}); % anonymous gradient
    g = grad(x0); % evaluate gradient at x0
    
    hes_sym = hessian(f, [x; y]); % hessian matrix
    hes_anonymous = matlabFunction(f, 'Vars', {[x;y]});

    dk_sym = - inv(hes_sym) * gradsym; % symbolic direction of algorithm
    dk = matlabFunction(dk_sym, 'Vars', {[x; y]});
    
    % initialize algorithm
    x_k = x0;

    % gamma for f(xk + gamma * dk) --> min
    f_anonymous = matlabFunction( f, 'Vars', {[x;y]} );
    
    while norm(g) > epsilon


        [~, flag] = chol(hes_anonymous(x_k));
        if flag == 0
            phi =@(gk) f_anonymous( x_k + gk * dk(x_k) );
            gamma_k = Golden_Section(phi, 0, 4, 0.01);

            x_k = x_k + gamma_k * dk(x_k);

            g = grad(x_k);
            k = k + 1;
        else
            disp('Hessian not positive definite')
            break
        end


    end

    min = x_k;

end

% neaton method with armijo rule
function[min, k] = newton_armijo(f, x0)
    
    epsilon = 0.005;
    k = 1;
    
    syms x y;
    gradsym = gradient(f, [x; y]);
    grad = matlabFunction(gradsym, 'Vars', {[x; y]});
    
    hes_sym = hessian(f, [x; y]);
    hes_anonymous = matlabFunction( hes_sym, 'Vars', {[x;y]});

    dk_sym = - inv(hes_sym) * gradsym;
    dk = matlabFunction(dk_sym, 'Vars', {[x; y]});
    
    tran_dk_sym = transpose(dk_sym);
    tran_dk = matlabFunction(tran_dk_sym, 'Vars', {[x; y]});

    % armijo variables
    a = 0.001;
    b = 0.3;
    s = 1.1;

    f_anonymous = matlabFunction(f, 'Vars', {[x; y]});
    x_k = x0;
    g = grad(x_k);

    while norm(g) > epsilon

        [~, flag] = chol(hes_anonymous(x_k));
        if flag == 0
            % armijo
            mk = 0;
            gamma_k = s * (b ^ mk);

            x_k1 = x_k + gamma_k * dk(x_k);
            
            while f_anonymous(x_k1) > f_anonymous(x_k) - a * gamma_k * tran_dk(x_k) * g
                %
                mk = mk + 1;
                gamma_k = s * (b ^ mk);
                x_k1 = x_k + gamma_k * dk(x_k);
            end

        else
            disp('Hessian not positive definite')
            break
        end
  
        x_k = x_k1;
        g = grad(x_k);
        k = k + 1;

    end

    min = x_k;

end




