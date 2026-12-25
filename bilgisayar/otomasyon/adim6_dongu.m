% Adım 6: plandaki örnekleri sırayla çalıştır
proje  = 'C:\projs\CST_Modeling\otomasyon_test.cst';
klasor = 'C:\projs\CST_Modeling\otomasyon\veri_test';
if ~isfolder(klasor), mkdir(klasor); end

% Deneme planı (ileride Zuhal'in LHS tablosu gelecek)
plan = table((1:5)', [17.86 17 14 18.5 16]', [16 15 16 16.5 14]', ...
    [0.8 1.0 0.8 1.5 0.6]', 'VariableNames', {'id','p','a','w'});
writetable(plan, fullfile(klasor, 'plan.csv'));

cst = []; mws = [];
for i = 1:height(plan)
    dosya = fullfile(klasor, sprintf('ornek_%04d.mat', plan.id(i)));
    if isfile(dosya)
        fprintf('%d: zaten var, atlandi\n', plan.id(i));
        continue
    end
    prm = struct('p', plan.p(i), 'a', plan.a(i), 'w', plan.w(i));
    try
        if ~bagli_mi(mws), [cst, mws] = baglan(proje); end
        s = run_one(mws, prm);
        s.prm = prm;
        gecici = fullfile(klasor, 'gecici.mat');  % yarım dosya kalmasın
        save(gecici, '-struct', 's');
        movefile(gecici, dosya);
        mesaj = sprintf('tamam (%.1f dk)', s.sure/60);
    catch hata
        mesaj = ['HATA: ' hata.message];
    end
    fprintf('%d: %s\n', plan.id(i), mesaj);
    fid = fopen(fullfile(klasor, 'gunluk.txt'), 'a');
    fprintf(fid, '%s | %d | %s\n', char(datetime('now')), plan.id(i), mesaj);
    fclose(fid);
end

function ok = bagli_mi(mws)
    try
        invoke(mws, 'RestoreDoubleParameter', 'p');
        ok = true;
    catch
        ok = false;
    end
end

function [cst, mws] = baglan(proje)
    cst = actxserver('CSTStudio.Application');
    invoke(cst, 'OpenFile', proje);
    mws = invoke(cst, 'Active3D');
end