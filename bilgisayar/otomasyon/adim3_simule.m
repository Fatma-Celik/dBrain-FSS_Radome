% Adım 3: kopyayı aç, w'yi referans değere al, simülasyonu başlat
kopya = 'C:\projs\CST_Modeling\otomasyon_test.cst';
assert(isfile(kopya), 'Kopya dosya bulunamadi!');

cst = actxserver('CSTStudio.Application');       % CST'ye bağlan
invoke(cst, 'OpenFile', kopya);                  % kopyayı aç
mws = invoke(cst, 'Active3D');

yol = invoke(mws, 'GetProjectPath', 'Project');
assert(contains(yol, 'otomasyon_test'), 'Acik proje kopya degil, durduruldu!');

invoke(mws, 'DeleteResults');                    % eski sonuç yenisiyle karışmasın
invoke(mws, 'StoreDoubleParameter', 'w', 0.8);
invoke(mws, 'Rebuild');

cozucu = invoke(mws, 'FDSolver');                % frekans domeni çözücüsü
tic
durum = invoke(cozucu, 'Start');                 % bitene kadar MATLAB bekler
sure = toc;

fprintf('Cozucu donus degeri: %s\n', num2str(durum));
fprintf('Sure: %.1f dakika\n', sure/60);

invoke(mws, 'Save');