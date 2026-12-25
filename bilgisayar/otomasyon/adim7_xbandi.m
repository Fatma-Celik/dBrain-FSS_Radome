% Adım 7: X bandı modeli, 3 tasarımla aralık ve süre ölçümü
kaynak = 'C:\projs\CST_Modeling\otomasyon_test.cst';
hedef  = 'C:\projs\CST_Modeling\kare_yarik_xbandi.cst';

cst = actxserver('CSTStudio.Application');
if isfile(hedef)
    invoke(cst, 'OpenFile', hedef);
    mws = invoke(cst, 'Active3D');
else
    invoke(cst, 'OpenFile', kaynak);
    mws = invoke(cst, 'Active3D');
    invoke(mws, 'SaveAs', hedef, false);
    mws = invoke(cst, 'Active3D');
    invoke(mws, 'DeleteResults');
    invoke(mws, 'StoreDoubleParameter', 'h', 1.6);
    invoke(mws, 'StoreDoubleParameter', 'eps', 4.4);
    invoke(mws, 'StoreDoubleParameter', 'tand', 0.02);
    % Geçmişe yazıyoruz, yoksa Rebuild eski aralığa döner
    invoke(mws, 'AddToHistory', 'X bandi frekans araligi', ...
        'Solver.FrequencyRange "2", "18"');
end

D = [5.8 5.2 0.8; 7.2 6.4 1.5; 5.0 4.4 0.4];      % p, a, w
figure; hold on; grid on
for i = 1:size(D,1)
    s  = run_one(mws, struct('p', D(i,1), 'a', D(i,2), 'w', D(i,3)));
    dB = 20*log10(abs(s.S21));
    [tepe, k] = max(dB);
    x = s.f >= 8 & s.f <= 12;
    fprintf(['p=%.1f a=%.1f w=%.1f | tepe %.2f dB, %.2f GHz | ' ...
        '8-12 en kotu %.2f dB | %.0f-%.0f GHz | %.1f dk\n'], ...
        D(i,:), tepe, s.f(k), min(dB(x)), min(s.f), max(s.f), s.sure/60);
    plot(s.f, dB, 'LineWidth', 1.5, 'DisplayName', ...
        sprintf('p=%.1f a=%.1f w=%.1f', D(i,:)));
end
xline([8 12], '--', 'HandleVisibility', 'off');
xlabel('Frekans (GHz)'); ylabel('S21 (dB)'); legend show
invoke(mws, 'Save');