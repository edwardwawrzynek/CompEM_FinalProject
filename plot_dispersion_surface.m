% plot dispersion surface for Brillouin zone of square lattice
function plot_dispersion_surface(prob, n_bands)
    if nargin < 2
        n_bands=2;
    end

    % kd spacing
    Nstep = 36;
    [theta1, theta2] = meshgrid(linspace(-pi, pi, Nstep), linspace(-pi, pi, Nstep));
    beta_d = zeros([size(theta1), n_bands]);
   

    for i=1:size(theta1, 1)
        for j=1:size(theta1, 2)
            disp(theta1(i,j));
            disp(theta2(i,j));
            prob = prob.setPhase(theta1(i,j), theta2(i,j));
            prob = prob.assemble();
            beta_d(i,j,:) = prob.solveEig(n_bands) * prob.geo_d;
        end
    end

   for n=1:n_bands
       surf(theta1/pi, theta2/pi, real(beta_d(:,:,n))/pi, 'EdgeColor', 'none');
       hold on;
   end
    xlabel("k_xd/\pi");
    ylabel("k_yd/\pi");
    zlabel("\beta d/\pi");
   c = colorbar;
   c.Label.String = '\beta d/\pi';
   colormap inferno;
end