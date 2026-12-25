% Adım 5: run_one'ı iki farklı w ile dene
cst = actxserver('CSTStudio.Application');
invoke(cst, 'OpenFile', 'C:\projs\CST_Modeling\otomasyon_test.cst');
mws = invoke(cst, 'Active3D');

figure; hold on; grid on
for w = [0.8 1.2]
    s  = run_one(mws, struct('p', 17.86, 'a', 16, 'w', w));
    dB = 20*log10(abs(s.S21));
    [tepe, k] = max(dB);
    bant = s.f(dB >= -3);
    fprintf('w=%.1f | tepe %.2f dB, %.3f GHz | bant %.2f-%.2f GHz | %.1f dk\n', ...
        w, tepe, s.f(k), min(bant), max(bant), s.sure/60);
    plot(s.f, dB, 'LineWidth', 1.5, 'DisplayName', sprintf('w = %.1f mm', w));
end
xlabel('Frekans (GHz)'); ylabel('S21 (dB)'); legend show