% plot dispersion along points of high symmetry (Gamma, X, M) for Brillouin
% zone of square lattice
function plot_sym_points(prob, n_bands, band_color, label)
    if nargin < 4
        label = "";
        if nargin < 3
            band_color="black";
            if nargin < 2
                n_bands=2;
            end
        end
    end
    % kd spacing
    Nstep = 10;
    k_axis = linspace(0, 1, Nstep*3);
    beta_d = zeros(n_bands, Nstep*3);
    % gamma to x
    theta1 = linspace(0, pi, Nstep);
    for i=1:numel(theta1)
        prob = prob.setPhase(theta1(i), 0.0);
        prob = prob.assemble();
        beta = prob.solveEig(n_bands);
        beta_d(:, i) = beta * prob.geo_d;
    end
    % x to m
    theta2 = linspace(0, pi, Nstep);
    for i=1:numel(theta2)
        prob = prob.setPhase(pi, theta2(i));
        prob = prob.assemble();
        beta = prob.solveEig(n_bands);
        beta_d(:, i+Nstep) = beta * prob.geo_d;
    end
    % m to gamma
    theta = linspace(pi, 0, Nstep+1);
    theta = theta(2:end);
    for i=1:numel(theta)
        prob = prob.setPhase(theta(i), theta(i));
        prob = prob.assemble();
        beta = prob.solveEig(n_bands);
        beta_d(:, i+2*Nstep) = beta * prob.geo_d;
    end

   for n=1:n_bands
       vis = "off";
       if label ~= "" && n==1
           vis = "on";
       end
       plot(k_axis, beta_d(n, :)/pi, Color=band_color, LineWidth=1.5, DisplayName=label, HandleVisibility=vis);
       hold on;
   end

    ylim([0 max(max(real(beta_d/pi)))]);

    plot([k_axis(Nstep), k_axis(Nstep)], [0, 100], "k--", HandleVisibility="off");
    plot([k_axis(2*Nstep), k_axis(2*Nstep)], [0, 100], "k--", HandleVisibility="off");
    
    xticks([0, k_axis(Nstep), k_axis(2*Nstep), 1]);
    xticklabels({'\Gamma', 'X', 'M', '\Gamma'});
   xlabel("k");
   ylabel("\beta d/\pi");
   legend();
end