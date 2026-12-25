% Adım 9: pilot verinin kalite kontrolü ve tek dosyada toplanması (CST gerekmez)
kok    = 'C:\projs\CST_Modeling\otomasyon';
klasor = fullfile(kok, 'veri_pilot');
plan   = readtable(fullfile(kok, 'pilot_plan.csv'));

id = []; kume = {}; X = []; S11 = []; S21 = []; f = [];
for i = 1:height(plan)
    dosya = fullfile(klasor, sprintf('ornek_%04d.mat', plan.id(i)));
    if ~isfile(dosya), continue, end
    s = load(dosya);
    if isempty(f), f = s.f(:); end
    assert(numel(s.f) == numel(f) && max(abs(s.f(:) - f)) < 1e-6, ...
        'Ornek %d: frekans noktalari farkli', plan.id(i));
    id(end+1,1)   = plan.id(i);                     %#ok<*SAGROW>
    kume{end+1,1} = char(plan.kume(i));
    X(end+1,:)    = [s.prm.p, s.prm.a, s.prm.w];
    S11(end+1,:)  = s.S11(:).';
    S21(end+1,:)  = s.S21(:).';
end

dB  = 20*log10(abs(S21));
E   = abs(S11).^2 + abs(S21).^2;
[tepe, k] = max(dB, [], 2);
bant_ici  = min(dB(:, f >= 8 & f <= 12), [], 2);    % 8-12 GHz en kötü S21
alt_dis   = max(dB(:, f <= 7),  [], 2);             % 7 GHz altı en yüksek S21
ust_dis   = max(dB(:, f >= 13), [], 2);             % 13 GHz üstü en yüksek S21
enerji    = max(E, [], 2);
sicrama   = max(abs(diff(abs(S21), 1, 2)), [], 2);  % ani sıçrama var mı

ozet = table(id, X(:,1), X(:,2), X(:,3), kume, tepe, f(k), bant_ici, alt_dis, ...
    ust_dis, enerji, sicrama, 'VariableNames', {'id','p','a','w','kume','tepe_dB', ...
    'tepe_GHz','bant_ici_dB','alt_dis_dB','ust_dis_dB','enerji_max','sicrama_max'});
writetable(ozet, fullfile(kok, 'pilot_ozet.csv'));
save(fullfile(kok, 'pilot_veri.mat'), 'f', 'X', 'S11', 'S21', 'id', 'kume');

fprintf('Ornek: %d (egitim %d, test %d)\n', numel(id), ...
    sum(strcmp(kume, 'egitim')), sum(strcmp(kume, 'test')));
fprintf('Enerji toplami 1''i asan (1.00-1.01): %d ornek, en buyuk %.4f\n', ...
    sum(enerji > 1), max(enerji));
fprintf('Tepe frekansi: %.2f - %.2f GHz\n', min(f(k)), max(f(k)));
[e, j] = max(bant_ici);
fprintf('8-12 GHz en iyi tasarim: id %d (p=%.2f a=%.2f w=%.2f), en kotu nokta %.2f dB\n', ...
    id(j), X(j,:), e);
fprintf('8-12 GHz''te S21 > -1 dB saglayan: %d ornek\n', sum(bant_ici > -1));
fprintf('7 alti ve 13 ustu S21 < -10 dB saglayan: %d ornek\n', ...
    sum(alt_dis < -10 & ust_dis < -10));

figure; plot(f, dB', 'Color', [0.2 0.4 0.8 0.25]); grid on
xline([8 12], 'k--'); xlabel('Frekans (GHz)'); ylabel('S21 (dB)');
title(sprintf('Pilot veri: %d tasarim', numel(id)));