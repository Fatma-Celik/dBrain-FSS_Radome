% Adım 11: iki katmanlı kare yarık (FR-4'ün iki yüzünde aynı desen), 6 tasarım denemesi
kok    = 'C:\projs\CST_Modeling';
kaynak = fullfile(kok, 'kare_yarik_xbandi.cst');
hedef  = fullfile(kok, 'kare_yarik_iki_katman.cst');
klasor = fullfile(kok, 'otomasyon', 'iki_katman_deneme');
if ~isfolder(klasor), mkdir(klasor); end

cst = actxserver('CSTStudio.Application');
if isfile(hedef)
    invoke(cst, 'OpenFile', hedef);
    mws = invoke(cst, 'Active3D');
else
    invoke(cst, 'OpenFile', kaynak);
    mws = invoke(cst, 'Active3D');
    invoke(mws, 'SaveAs', hedef, false);          % tek katmanlı model korunur
    mws = invoke(cst, 'Active3D');
    invoke(mws, 'DeleteResults');
    % Üst bakırı (yarığıyla birlikte) alt yüze kopyala
    komut = strjoin({ ...
        'With Transform', ...
        '     .Reset', ...
        '     .Name "FSS:cu_top"', ...
        '     .Vector "0", "0", "-(h+t)"', ...
        '     .UsePickedPoints "False"', ...
        '     .InvertPickedPoints "False"', ...
        '     .MultipleObjects "True"', ...
        '     .GroupObjects "False"', ...
        '     .Repetitions "1"', ...
        '     .MultipleSelection "False"', ...
        '     .Destination ""', ...
        '     .Material ""', ...
        '     .Transform "Shape", "Translate"', ...
        'End With'}, newline);
    invoke(mws, 'AddToHistory', 'alt bakir katmani', komut);
end
kati = invoke(mws, 'Solid');
assert(invoke(kati, 'GetVolume', 'FSS:cu_top_1') > 0, 'Alt bakir (cu_top_1) bulunamadi');

% Ayarları önce göster, sonra açıkça yaz (kopyada eksik kalmış olabilir)
invoke(mws, 'DeleteResults');                     % eski 6 GHz'lik sonuçlar silinsin
adlar = {'h', 'eps', 'lossT', 't'};
deger = [1.6, 4.4, 0.02, 0.035];
for j = 1:numel(adlar)
    fprintf('%s: dosyada %g, istenen %g\n', adlar{j}, ...
        invoke(mws, 'RestoreDoubleParameter', adlar{j}), deger(j));
    invoke(mws, 'StoreDoubleParameter', adlar{j}, deger(j));
end
invoke(mws, 'AddToHistory', 'frekans araligi 2-18 GHz', ...
    'Solver.FrequencyRange "2", "18"');

m = [4.4 4.4 4.4 5.0 5.0 5.0];                    % m = a - w
w = [0.4 0.8 1.4 0.4 0.8 1.4];
figure; hold on; grid on
for i = 1:numel(m)
    a = m(i) + w(i);  p = a + 0.4;
    try
        s = run_one(mws, struct('p', p, 'a', a, 'w', w(i)));
    catch hata
        if ~contains(hata.message, 'Enerji')
            fprintf('%d: %s\n', i, hata.message);
            continue
        end
        s = oku(mws);                             % 2-4 GHz aşımı olabilir, aşağıda bak
    end
    fprintf('Cozulen aralik: %.2f - %.2f GHz\n', min(s.f), max(s.f));
    assert(abs(min(s.f) - 2) < 0.01 && abs(max(s.f) - 18) < 0.01, ...
        'Frekans araligi 2-18 GHz degil, durduruldu');
    q = s.f >= 3.999;
    f = s.f(q);  dB = 20*log10(abs(s.S21(q)));
    E = max(abs(s.S11(q)).^2 + abs(s.S21(q)).^2);
    fprintf(['p=%.2f a=%.2f w=%.2f | 8-12 en kotu %.2f | 7 alti en yuksek %.2f | ' ...
        '13 ustu en yuksek %.2f dB | enerji(4-18) %.4f\n'], p, a, w(i), ...
        min(dB(f >= 8 & f <= 12)), max(dB(f <= 7)), max(dB(f >= 13)), E);
    s.prm = struct('p', p, 'a', a, 'w', w(i));
    save(fullfile(klasor, sprintf('deneme_%02d.mat', i)), '-struct', 's');
    plot(f, dB, 'LineWidth', 1.5, 'DisplayName', sprintf('a=%.1f w=%.1f', a, w(i)));
end
xline([8 12], 'k--', 'HandleVisibility', 'off');
yline([-1 -10], 'r:', 'HandleVisibility', 'off');
xlabel('Frekans (GHz)'); ylabel('S21 (dB)'); legend('Location', 'southwest')
title('Iki katman, FR-4 1,6 mm');
invoke(mws, 'Save');

function s = oku(mws)
    agac = invoke(mws, 'Resulttree');
    yol  = '1D Results\S-Parameters\';
    r11 = invoke(agac, 'GetResultFromTreeItem', [yol 'SZmax(1),Zmax(1)'], '3D:RunID:0');
    r21 = invoke(agac, 'GetResultFromTreeItem', [yol 'SZmin(1),Zmax(1)'], '3D:RunID:0');
    al  = @(r, ad) reshape(double(invoke(r, 'GetArray', ad)), [], 1);
    s.f   = al(r21, 'x');
    s.S11 = complex(al(r11, 'yre'), al(r11, 'yim'));
    s.S21 = complex(al(r21, 'yre'), al(r21, 'yim'));
end