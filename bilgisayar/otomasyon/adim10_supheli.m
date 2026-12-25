% Adım 10: enerji kontrolüne takılan örnekleri tekrar çöz ve eğrisini incele
kok   = 'C:\projs\CST_Modeling';
plan  = readtable(fullfile(kok, 'otomasyon', 'pilot_plan.csv'));
hedef = fullfile(kok, 'otomasyon', 'veri_supheli');
if ~isfolder(hedef), mkdir(hedef); end

cst = actxserver('CSTStudio.Application');
invoke(cst, 'OpenFile', fullfile(kok, 'kare_yarik_xbandi.cst'));
mws = invoke(cst, 'Active3D');

figure; tiledlayout(3, 3);
for n = [25 54 73 113 117 147 174 213 244]
    r = plan(plan.id == n, :);
    try
        run_one(mws, struct('p', r.p, 'a', r.a, 'w', r.w));
        not_ = 'bu kez gecti';
    catch hata
        not_ = hata.message;
        if ~contains(not_, 'Enerji')
            fprintf('%d: %s\n', n, not_);
            continue
        end
    end
    % Sonuç CST'de duruyor, kontrolden geçmese de oku
    agac = invoke(mws, 'Resulttree');
    yol  = '1D Results\S-Parameters\';
    r11 = invoke(agac, 'GetResultFromTreeItem', [yol 'SZmax(1),Zmax(1)'], '3D:RunID:0');
    r21 = invoke(agac, 'GetResultFromTreeItem', [yol 'SZmin(1),Zmax(1)'], '3D:RunID:0');
    al  = @(q, ad) reshape(double(invoke(q, 'GetArray', ad)), [], 1);
    f   = al(r21, 'x');
    S11 = complex(al(r11, 'yre'), al(r11, 'yim'));
    S21 = complex(al(r21, 'yre'), al(r21, 'yim'));
    E   = abs(S11).^2 + abs(S21).^2;
    asan = f(E > 1.01);
    if isempty(asan), asan = NaN; end
    fprintf('%d: %s | en buyuk %.4f, %.2f GHz | 1.01''i asan bolge %.2f-%.2f GHz (%d nokta)\n', ...
        n, not_, max(E), f(find(E == max(E), 1)), min(asan), max(asan), sum(E > 1.01));
    save(fullfile(hedef, sprintf('ornek_%04d.mat', n)), 'f', 'S11', 'S21');
    nexttile; plot(f, 20*log10(abs(S21)), 'b', f, E, 'r'); grid on
    title(sprintf('id %d', n)); drawnow
end
legend('S21 (dB)', '|S11|^2+|S21|^2');