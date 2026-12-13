function[min, k, kData, fData, xkData] = steepest_descent_method(f, epsilon ...
    , gamma_k, x0)
    
    k = 1; % initialize num of iterations

    syms x y;       % creates symbolic variables for the gradient function

    f_anonymous = matlabFunction(f, 'Vars', {[x;y]});
    
    gradi_sym = gradient(f, [x; y]);       % evaluates symbolic gradient
    % anonymous gradient for evaluations
    gradi_f = matlabFunction(gradi_sym, 'Vars', {[x; y]});     
    
    % initialize algorithm
    x_k = x0;
    dk = - gradi_f(x0);
  
    % preallocating data arrays
    itSum = 1000; % κατώφλι επναλήψεων
    kData = NaN(1, itSum);
    fData = NaN(1, itSum);
    xkData = NaN(2, itSum); % για τα contour plots
    
    % f(x0) for k = 0
    i = 1;
    kData(i) = k;
    fData(i) = f_anonymous(x_k);
    %
    xkData(:, i) = x_k;
   
    grad = gradi_f(x_k);

    % gradient of f at current x_k < epsilon stops algorithm
    while norm(grad) > epsilon 
        x_k = x_k + gamma_k * dk;

        grad = gradi_f(x_k);
        dk = - grad;

        k = k + 1;

        i = i + 1;
        kData(i) = k;
        fData(i) = f_anonymous(x_k);
        %
        xkData(:, i) = x_k;
    end

    min = x_k;

    kData = kData(1:i);
    fData = fData(1:i);
    %
    xkData = xkData(:, 1:i);
   
end



