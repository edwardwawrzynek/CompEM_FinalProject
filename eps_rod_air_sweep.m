clc; clear; close all;

c0 = 3*1e8; % speed of light
geo_a = 2.3e-2;
geo_d = 5e-2;

eps_sweep = [1 4 7 10 13];


fig1 = figure;
fig1.Units = 'inches';
fig1.Position = [1, 1, 4, 3]; % [left, bottom, width, height]
t = tiledlayout(1, 1, 'Padding', 'tight', 'TileSpacing', 'tight');
nexttile;

fig2 = figure;
fig2.Units = 'inches';
fig2.Position = [1, 1, 4, 3]; % [left, bottom, width, height]
t = tiledlayout(1, 1, 'Padding', 'tight', 'TileSpacing', 'tight');
nexttile;

colors = inferno(numel(eps_sweep));

for ep_i=1:numel(eps_sweep)
    eps_r = eps_sweep(ep_i);

    % TM problem
    beta = @(rad) (1 + (eps_r-1)*(rad < geo_a));
    alpha = 1;
    % setup problem and mesh
    tm_prob = PeriodicFEMProblem(alpha, beta);
    tm_prob = tm_prob.rodVeinMesh(geo_a, geo_d);
    tm_prob = tm_prob.constructDOFs();
    
    % TE problem
    beta = 1; % beta
    alpha = @(rad) 1./(1 + (eps_r-1)*(rad < geo_a)); % alpha
    te_prob = PeriodicFEMProblem(alpha, beta);
    te_prob = te_prob.rodVeinMesh(geo_a, geo_d);
    te_prob = te_prob.constructDOFs();
    
    
    figure(fig1);
    plot_sym_points(tm_prob, 3, colors(ep_i, :));
    figure(fig2);
    plot_sym_points(te_prob, 3, colors(ep_i, :));
    
end

figure(fig1);
colormap(gca, colors);
clim([min(eps_sweep), max(eps_sweep)]);
cb = colorbar;
cb.Label.String = "\epsilon_r";
legend off;
ylim([0 2.3]);

exportgraphics(gcf, "tm_ep_sweep_air.png", Resolution=500);
exportgraphics(gcf, "tm_ep_sweep_air.pdf");

figure(fig2);
colormap(gca, colors);
clim([min(eps_sweep), max(eps_sweep)]);
cb = colorbar;
cb.Label.String = "\epsilon_r";
legend off;
ylim([0 2.3]);

exportgraphics(gcf, "te_ep_sweep_air.png", Resolution=500);
exportgraphics(gcf, "te_ep_sweep_air.pdf");