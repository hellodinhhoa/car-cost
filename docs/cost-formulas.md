# Công thức chi phí CarCost

## Chi phí mua (một lần)

```
giá_sau_giảm = giá_niêm_yết × (1 - giảm_giá% / 100)
thuế_trước_bạ = giá_sau_giảm × thuế%
tổng_mua = giá_sau_giảm + thuế + phí_đăng_ký + BH_năm_1 + phụ_kiện
```

## Chi phí vận hành (mỗi năm)

```
lít_hoặc_kWh = km_năm × tiêu_thao / 100
chi_phí_nhiên_liệu = lít_hoặc_kWh × đơn_giá
tổng_vận_hành_năm = nhiên_liệu + BH_TNDS + BH_vật_chất + bảo_dưỡng + đường_bộ + đăng_kiểm + lốp + rửa_đỗ
```

## TCO theo N năm

```
tổng_vận_hành_N = tổng_vận_hành_năm × N
giá_trị_bán_lại = giá_sau_giảm × (1 - khấu_hao%/100)^N
TCO_N = tổng_mua + tổng_vận_hành_N - giá_trị_bán_lại
chi_phí_km = TCO_N / (km_năm × N)
```

## Mặc định Việt Nam (có thể chỉnh)

| Khoản | Mặc định |
|-------|----------|
| Thuế trước bạ | 2% |
| Phí đăng ký | 2.000.000 ₫ |
| BH TNDS | 480.700 ₫/năm |
| Phí đường bộ | 1.560.000 ₫/năm |
| Đăng kiểm | 340.000 ₫/năm |
| Km/năm | 15.000 |
| Giá xăng | 23.500 ₫/L |
