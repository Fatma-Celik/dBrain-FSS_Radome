% Adım 2: kopyada w'yi değiştir, geometriyi yeniden kur
kopya = 'C:\projs\CST_Modeling\otomasyon_test.cst';
invoke(mws, 'SaveAs', kopya, false);      % false: eski sonuçları kopyalama
mws = invoke(cst, 'Active3D');            % kopyaya bağlan

p = invoke(mws, 'RestoreDoubleParameter', 'p');
a = invoke(mws, 'RestoreDoubleParameter', 'a');
w_yeni = 1.2;

% Kısıt kontrolü: geçersiz geometriyi CST'ye hiç gönderme
assert(a < p && w_yeni > 0 && 2*w_yeni < a, 'Gecersiz geometri!');

solid = invoke(mws, 'Solid');
v1 = invoke(solid, 'GetVolume', 'FSS:cu_top');      % önceki bakır hacmi

invoke(mws, 'StoreDoubleParameter', 'w', w_yeni);   % yeni değeri yaz
invoke(mws, 'Rebuild');                             % geometriyi yeniden kur

w = invoke(mws, 'RestoreDoubleParameter', 'w');
v2 = invoke(solid, 'GetVolume', 'FSS:cu_top');      % sonraki bakır hacmi
fprintf('w = %.2f mm, bakir hacmi: %.3f -> %.3f mm^3\n', w, v1, v2);

invoke(mws, 'Save');