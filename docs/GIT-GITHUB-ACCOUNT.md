# Đổi tài khoản GitHub cho project CarCost

Repo: `https://github.com/hellodinhhoa/car-cost.git`

## Nhanh (PowerShell)

```powershell
cd D:\Users\DinhHoa\PersonalProjects\CarCost
.\scripts\setup-github-account.ps1
git push -u origin master
```

Cửa sổ đăng nhập GitHub → chọn **`hellodinhhoa`** (không dùng `hoanguyen-datag`).

## SSH (không hỏi password HTTPS mỗi lần)

```powershell
.\scripts\setup-github-account.ps1 -UseSsh
ssh -T git@github.com   # phải thấy: Hi hellodinhhoa!
git push -u origin master
```

Thêm SSH key: https://github.com/settings/keys

## Tên người commit (chỉ repo này)

```powershell
git config --local user.name "Dinh Hoa"
git config --local user.email "ID+hellodinhhoa@users.noreply.github.com"
```

Lấy email noreply: GitHub → Settings → Emails.

## Lỗi 403 Permission denied

- Đã đăng nhập sai account → chạy lại `setup-github-account.ps1` rồi push.
- Hoặc dùng PAT: Settings → Developer settings → Personal access tokens → repo scope.

## Kiểm tra account đang dùng

Sau khi push thành công, commit trên GitHub phải hiện dưới `hellodinhhoa/car-cost`.
