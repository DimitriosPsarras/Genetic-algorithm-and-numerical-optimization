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
n1Data = [];    %f1 calls
n2Data = [];    %f2 calls
n3Data = [];    %f3 calls
lData = [];

for l = 0.01:0.002:0.03
    [n1] = golden_section(f1, -1, 3, l);
    [n2] = golden_section(f2, -1, 3, l);
    [n3] = golden_section(f3, -1, 3, l);
    
    %Storing data
    n1Data = [n1Data n1];
    n2Data = [n2Data n2];
    n3Data = [n3Data n3];
    lData = [lData l];
end

figure(1)
plot(lData, n1Data, 'm-o')
grid on
title('f_1(x) vs l')
xlabel('l axis')
ylabel('Number of f_1(x) evaluations')

figure(2)
plot(lData, n2Data, 'k-o')
grid on
title('f_2(x) vs l')
xlabel('l axis')
ylabel('Number of f_2(x) evaluations')

figure(3)
plot(lData, n3Data, 'b-o')
grid on
title('f_3(x) vs l')
xlabel('l axis')
ylabel('Number of f_3(x) evaluations')

%%
%Task 2
fig = 4;
for j = 1:1:3
    %   picks function
    f = functions{j};

    %   creates figure
    figure(fig)

    %   subplot index
    i = 1;

    for l = 0.005:0.005:0.02
        %   genarates data
        [~, aData, bData, kData] = golden_section(f, -1, 3, l);

        %   plotting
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

        %   creates new subplot
        i = i + 1;
    end
    %   creates new figure
    fig = fig + 1;
end
%%
%algorithm for golden section function

function[n, aMat, bMat, kMat] = golden_section(f , a, b, l)

    k = 1;  %iterations
    n = 2;  %f calls
    gamma = 0.618;   %constant

    % calculation of x_1k and x_2k
    x_1k = a + (1 - gamma)*(b - a);
    x_2k = a + gamma*(b - a);
    
    % calculates and stores f(x1_k) and f(x2_k)
    f1 = f(x_1k);
    f2 = f(x_2k);

    kMat = [];
    aMat = [];
    bMat = [];

    while b - a  >= l

        kMat = [kMat k];
        aMat = [aMat a];
        bMat = [bMat b];
        if f1 > f2
            a = x_1k;
            x_1k = x_2k;    %x_1k+1
            x_2k = a + gamma*(b - a);   %x_2k+1
            %   calculates f(x_2k+1)
            f1 = f2;
            f2 = f(x_2k);
        else
            b = x_2k;
            x_2k = x_1k;
            x_1k = a + (1 - gamma)*(b - a);
            %   calculates f(x_1k+1)
            f2 = f1;
            f1 = f(x_1k);
        end
        k = k + 1;
        n = n + 1;
    end
end