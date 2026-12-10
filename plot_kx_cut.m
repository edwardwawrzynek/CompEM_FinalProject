% plot dispersion curve along kx cut
function plot_kx_cut(prob, n_bands)
    if nargin < 2
        n_bands=2;
    end

    % kd spacing
    Nstep = 36;
    theta1 = linspace(-pi, pi, 0);
    beta_d = zeros(numel(theta1), n_bands);
   

    for i=1:numel(theta1)
        prob = prob.setPhase(theta1(i), 0);
        prob = prob.assemble();
        beta_d(i,:) = prob.solveEig(n_bands) * prob.geo_d;
    end

   for n=1:n_bands
       label = ['k_x \in ' char(8477)];
       vis="off";
       if n == 1
           vis="on";
       end
       plot(theta1/pi, real(beta_d(:,n))/pi, 'k-', DisplayName=label, HandleVisibility=vis);
       hold on;
   end

   Nstep = 36;
   theta1 = 1j*linspace(0, 100, Nstep);
   beta_d = zeros(numel(theta1), n_bands);


   for i=1:numel(theta1)
       prob = prob.setPhase(theta1(i), 0);
       prob = prob.assemble();
       beta_d(i,:) = prob.solveEig(n_bands) * prob.geo_d;
   end

   for n=1:n_bands
       label = ['jk_x \in ' char(8477)];
       vis="off";
       if n == 1
           vis="on";
       end
       plot(imag(theta1/pi), real(beta_d(:,n))/pi, 'k--', DisplayName=label, HandleVisibility=vis);
       hold on;
   end



    xlabel("k_xd/\pi");
    ylabel("\beta d/\pi");
    legend();

end