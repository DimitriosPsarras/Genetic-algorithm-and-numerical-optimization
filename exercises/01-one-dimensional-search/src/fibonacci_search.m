%%
% functions

f1 =@(x) 5^x + (2 - cos(x))^2;

f2 =@(x) (x - 1)^2 + exp(x - 5)*sin(x + 3);

f3 =@(x) exp(-3*x) - (sin(x - 2) - 2)^2;

functions = {f1, f2, f3};

functions_labels = {'5^x + (2 - cos(x))^2',;
    '(x - 1)^2 + exp(x - 5)*sin(x + 3)',;
    'exp(-3*x) - (sin(x - 2) - 2)^2'
    };
%%
%Task1

% Arrays for storage
i1Data = [];    %f1 calls
i2Data = [];    %f2 calls
i3Data = [];    %f3 calls
lData = [];

for l = 0.01:0.002:0.03
    [i1] = fibonacci_method(f1, -1, 3, l, 0.001);
    [i2] = fibonacci_method(f2, -1, 3, l, 0.001);
    [i3] = fibonacci_method(f3, -1, 3, l, 0.001);
    
    %Storing data
    i1Data = [i1Data i1];
    i2Data = [i2Data i2];
    i3Data = [i3Data i3];
    lData = [lData l];
end

figure(1)
plot(lData, i1Data, 'm-o')
grid on
title('f_1(x) vs l')
xlabel('l axis')
ylabel('Number of f_1(x) evaluations')

figure(2)
plot(lData, i2Data, 'k-o')
grid on
title('f_2(x) vs l')
xlabel('l axis')
ylabel('Number of f_2(x) evaluations')

figure(3)
plot(lData, i3Data, 'b-o')
grid on
title('f_3(x) vs l')
xlabel('l axis')
ylabel('Number of f_3(x) evaluations')

%%
%Task 2

fig = 4;    %   figure index
for j = 1:1:3
    f = functions{j};   %   for loop picks function

    figure(fig)

    i = 1;  % subplot index

    for l = 0.005:0.005:0.02
        %   creates data for each l 
        [~, aData, bData, kData] = fibonacci_method(f, -1, 3, l, 0.001);
      
        % plot data
        subplot(1, 4, i)
        plot(kData, aData, 'r-o')
        hold on
        plot(kData, bData, 'g-o')
        grid on
        
        title(['l = ', num2str(l)])
        xlabel('k iterations')
        ylabel('Interval for each k, [a_k, b_k]')
        legend('a_k', 'b_k')
        
        % figure title
        sgtitle(['Diagrams of f_', num2str(j), '(x) = ', functions_labels{j}])

        i = i + 1;  % new subplot
    end

    fig = fig + 1;  % creates new figure
end
%%
%   fibonacci search algorithm
function[i, aMat, bMat, kMat] = fibonacci_method(f, a, b, l, epsilon)

    pr = (b - a)/l;
    [fibonacciSeries] = fibonacci(pr);  % creates fibonacci series

    n = numel(fibonacciSeries); % returns the number of elements

    %   calculation of x1_k and x2_k, k = 1
    x1_k = a + (fibonacciSeries(n - 2)/fibonacciSeries(n))*(b - a);
    x2_k = a + (fibonacciSeries(n - 1)/fibonacciSeries(n))*(b - a);

    %   calculate and store f(x1k) and f(x2k)
    f1 = f(x1_k);
    f2 = f(x2_k);

    i = 2;  % counts f(x) evaluations

    aMat = [];
    bMat = [];
    kMat = [];

    for k = 1:1:n-2

        aMat = [aMat a];
        bMat = [bMat b];
        kMat = [kMat k];

        
        if f2 < f1
            a = x1_k;   %a_{k+1}
            x1_k = x2_k;    %x1_{k+1}
            %
            f1 = f2;
            %
            x2_k = a + (fibonacciSeries((n - k - 1) + 1) ...
                /fibonacciSeries((n - k) + 1))*(b - a); %x2_{k+1}
            % +1 correct indexing for matlab
            f2 = f(x2_k);
            %
            i = i + 1;
        else
            b = x2_k;   %b_{k+1}
            x2_k = x1_k;    %x2_{k+1}
            %
            f2 = f1;
            %
            x1_k = a + (fibonacciSeries((n - k - 2) + 1) ...
                /fibonacciSeries((n - k) + 1))*(b - a); %x1_{k+1}
            %
            f1 = f(x1_k);
            %
            i = i + 1;
        end
    end

    %   k = n -2

    aMat = [aMat a];
    bMat = [bMat b];
    kMat = [kMat k];
    
    x2_k = x1_k + epsilon;
    f2 = f(x2_k);
    i = i + 1;

    if  f1 > f2
        a = x1_k;       
    else
        b = x2_k;
    end

    k = k + 1;
    
    aMat = [aMat a];
    bMat = [bMat b];
    kMat = [kMat k];
end

function[fib_series] = fibonacci(pr)
    %   creates a fibonacci series
    %   depending on precision = pr
    fib_series = [1 1]; % F0 = 1, F1 = 1
                        % fib_series(1) = 1, fib_series(2) = 1

    i = 3;

    while fib_series(end) < pr
        fibonacciNumber = fib_series(i - 1) + fib_series(i - 2);
        fib_series = [fib_series fibonacciNumber];
        i = i + 1;  % for the next fibonacci number
    end
end


