syms x y;
f = (1/3)*x^2 + 3*y^2;
str_f = '(1/3)*x^2 + 3*y^2';
gk = [0.1, 0.3, 3, 5];
x_start = [2; 6];

for p = 1:1:4
    gamma_k = gk(p);
    [point, k, kData, fData, xkData] = steepest_descent_method(f, 0.001, gamma_k, x_start);

    figure
    plot(kData, fData, 'r-o', 'MarkerFaceColor', 'r')
    grid on
    title('Διάγραμμα σύγκλισης της f(x) = ', str_f)
    ylabel('Τιμές αντικειμενικής συνάρτησης f(x)')
    xlabel(['Επαναλήψεις για γ_k = ', num2str(gamma_k)])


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

    figure
    contourf(X, Y, Z, 10)
    grid on
    colormap parula
    colorbar

    hold on
    plot(xkData(1, :), xkData(2, :), 'r-o')

    title('Σύγκλιση σε ισοβαρείς καμπύλες')
end




