clc; clear; close all;

c0 = 3*1e8; % speed of light
eps_r = 9; % dielectric permittivity
geo_a = 1.5e-2;
geo_d = 5e-2;

% TM problem
beta = @(x, y) (1 + (eps_r-1)*(x < geo_d/2));
alpha = 1;
% setup problem and mesh
tm_prob = PeriodicFEMProblem(alpha, beta);
tm_prob = tm_prob.braggMesh(geo_a, geo_d);
tm_prob = tm_prob.constructDOFs();

% TE problem
beta = 1; % beta
alpha = @(x, y) 1./(1 + (eps_r-1)*(x < geo_d/2)); % alpha
te_prob = PeriodicFEMProblem(alpha, beta);
te_prob = te_prob.braggMesh(geo_a, geo_d);
te_prob = te_prob.constructDOFs();

%% compare analytic and numeric
% refractive indices and slab widths
n1 = 1;
n2 = sqrt(eps_r);
d1 = geo_d/2;
d2 = geo_d/2;

Z1 = 1/n1;
Z2 = 1/n2;

theta1 = linspace(-pi, pi, 101);
beta_anal = zeros(size(theta1));
beta_num_tm = zeros(size(theta1));
beta_num_te = zeros(size(theta1));

for ti=1:numel(theta1)
    tm_prob = tm_prob.setPhase(theta1(ti), 0.0);
    te_prob = te_prob.setPhase(theta1(ti), 0.0);
    tm_prob = tm_prob.assemble();
    te_prob = te_prob.assemble();

    beta_tm = tm_prob.solveEig(1)*geo_d;
    beta_te = tm_prob.solveEig(1)*geo_d;

    beta_num_tm(ti) = beta_tm;
    beta_num_te(ti) = beta_te;

    % solve analytic numerically
    syms beta_e;
    f = cos(theta1(ti)) - (cos(beta_e*n1*d1)*cos(beta_e*n2*d2)-0.5*(Z1/Z2 + Z2/Z1)*sin(beta_e*n1*d1)*sin(beta_e*n2*d2));

    sol=vpasolve(f,beta_e,[0 0.45*pi/geo_d]);
    disp(sol);

    if numel(sol)>0
        beta_anal(ti) = double(sol)*geo_d;
    end
end

figure;
legend();
plot(theta1/pi, beta_anal/pi, "k-", "DisplayName", "Analytic", "LineWidth", 3);
hold on;
plot(theta1/pi, beta_num_tm/pi, "b--", "DisplayName", "FEM TM", "LineWidth", 3);
plot(theta1/pi, beta_num_te/pi, "r:", "DisplayName", "FEM TE", "LineWidth", 3);

%% compute convergence with mesh size
h_sweep = [2 1 1/2 1/4 1/8 1/16];
err = zeros(size(h_sweep));

theta1 = linspace(-pi, pi, 20);
for hi = 1:numel(h_sweep)
    disp(hi);
    c0 = 3*1e8; % speed of light
    eps_r = 9; % dielectric permittivity
    geo_a = 1.5e-2;
    geo_d = 5e-2;

    % TM problem
    beta = @(x, y) (1 + (eps_r-1)*(x < geo_d/2));
    alpha = 1;
    % setup problem and mesh
    tm_prob = PeriodicFEMProblem(alpha, beta);
    tm_prob = tm_prob.braggMesh(geo_a, geo_d, hi-1);
    tm_prob = tm_prob.constructDOFs();

    % TE problem
    beta = 1; % beta
    alpha = @(x, y) 1./(1 + (eps_r-1)*(x < geo_d/2)); % alpha
    te_prob = PeriodicFEMProblem(alpha, beta);
    te_prob = te_prob.braggMesh(geo_a, geo_d, hi-1);
    te_prob = te_prob.constructDOFs();

    if hi == 6
        theta1 = linspace(-pi, pi, 6);
    end

    beta_anal = zeros(size(theta1));
    beta_num_tm = zeros(size(theta1));
    beta_num_te = zeros(size(theta1));

    for ti=1:numel(theta1)
        if hi > 4
            disp(ti);
        end
        tm_prob = tm_prob.setPhase(theta1(ti), 0.0);
        te_prob = te_prob.setPhase(theta1(ti), 0.0);
        tm_prob = tm_prob.assemble();
        te_prob = te_prob.assemble();

        beta_tm = tm_prob.solveEig(1)*geo_d;
        beta_te = tm_prob.solveEig(1)*geo_d;

        beta_num_tm(ti) = beta_tm;
        beta_num_te(ti) = beta_te;

        % solve analytic numerically
        syms beta_e;
        f = cos(theta1(ti)) - (cos(beta_e*n1*d1)*cos(beta_e*n2*d2)-0.5*(Z1/Z2 + Z2/Z1)*sin(beta_e*n1*d1)*sin(beta_e*n2*d2));

        sol=vpasolve(f,beta_e,[0 0.45*pi/geo_d]);

        if numel(sol)>0
            beta_anal(ti) = double(sol)*geo_d;
        end
    end

    err(hi) = max(abs(beta_anal-beta_num_tm));
    disp(err(hi));
end

figure;
loglog(geo_d./h_sweep*1e2, err, "k-", "LineWidth", 3);
grid on;
xlabel("Mesh elements per axis d/h");
ylabel("Dispersion error ||\beta_{analytic}-\beta_{num}||_{\infty}");