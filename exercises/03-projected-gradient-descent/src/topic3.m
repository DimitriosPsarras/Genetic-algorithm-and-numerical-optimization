syms x y;
f = (1/3)*x^2 + 3*y^2;
str_f = '(1/3)*x^2 + 3*y^2';

x_start = [-5; 10];
[point, k, kData, fData, xkData] = steepest_descent_projection(f, 0.01, 15, 0.1, x_start);

figure(1)
plot(kData, fData, 'r-o', 'MarkerFaceColor', 'auto')
grid on
title('Σύγκλιση για s_k = 15 και γ_k = 0,1 της f(x) =',str_f)
ylabel('Τιμές αντικειμενικής συνάρτησης f(x)')
xlabel('Επαναλήψεις')


% ισοβαρείς καμπύλες αλγόριθμος
[X, Y] = meshgrid(linspace(-10, 10, 100), linspace(-10, 10, 100));

f_anonymous = matlabFunction(f, 'Vars', {[x; y]});

Z = NaN(100, 100);
for i = 1:1:100
    for j = 1:1:100
        point = [X(i, j); Y(i, j)];
        Z(i, j) = f_anonymous(point);
    end
end

figure(2)
contourf(X, Y, Z, 10)
grid on
colormap parula
colorbar

hold on
plot(xkData(1, :), xkData(2, :), 'r-o')

title('Σύγκλιση με ισοβαρείς καμπύλες')







