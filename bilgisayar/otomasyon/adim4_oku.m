% Adım 4: S11 ve S21'i CST'den oku, kontrol et, CSV'ye yaz
if ~exist('mws', 'var')
    cst = actxserver('CSTStudio.Application');
    invoke(cst, 'OpenFile', 'C:\projs\CST_Modeling\otomasyon_test.cst');
    mws = invoke(cst, 'Active3D');
end

agac = invoke(mws, 'Resulttree');
kok  = '1D Results\S-Parameters\';
kosu = '3D:RunID:0';                              % 0 = güncel koşu

r11 = invoke(agac, 'GetResultFromTreeItem', [kok 'SZmax(1),Zmax(1)'], kosu);
r21 = invoke(agac, 'GetResultFromTreeItem', [kok 'SZmin(1),Zmax(1)'], kosu);

al  = @(r, ad) reshape(double(invoke(r, 'GetArray', ad)), [], 1);
f   = al(r21, 'x');                               % GHz
S11 = complex(al(r11, 'yre'), al(r11, 'yim'));
S21 = complex(al(r21, 'yre'), al(r21, 'yim'));
assert(numel(S11) == numel(S21), 'S11 ve S21 uzunluklari farkli!');

S11dB = 20*log10(abs(S11));
S21dB = 20*log10(abs(S21));

[tepe, k] = max(S21dB);
bant = f(S21dB >= -3);
fprintf('Nokta sayisi: %d\n', numel(f));
fprintf('S21 tepesi: %.2f dB, %.3f GHz\n', tepe, f(k));
fprintf('-3 dB bandi: %.2f - %.2f GHz\n', min(bant), max(bant));
fprintf('En buyuk |S11|^2+|S21|^2: %.4f\n', max(abs(S11).^2 + abs(S21).^2));

T = table(f, real(S11), imag(S11), real(S21), imag(S21), ...
    'VariableNames', {'f_GHz','S11_re','S11_im','S21_re','S21_im'});
writetable(T, 'C:\projs\CST_Modeling\otomasyon\test_sonuc.csv');

figure; plot(f, S11dB, 'r', f, S21dB, 'b', 'LineWidth', 1.5); grid on
xlabel('Frekans (GHz)'); ylabel('dB'); legend('S11', 'S21')