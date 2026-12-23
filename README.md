# DSTTTBL - Đánh số thứ tự theo block

Lisp cho AutoCAD / ZWCAD: rải text hoặc số thứ tự (A1, B1, 5, K-01...) vào các block đã vẽ sẵn.

Lệnh: `DSTTTBL` hoặc `DANHSOTHUTUTHEOBLOCK`

## Cách dùng
1. `APPLOAD` và nạp `DSTTTBL.lsp`.
2. Gõ `DSTTTBL`, chọn text/số mẫu, chọn block mẫu.
3. Chọn kiểu đánh số trong bảng, bấm OK rồi quét chọn vùng block.

## Tự động commit (Windows, cần cài Git)
Bấm đúp `CAI-DAT-tu-dong-commit.bat` một lần. Từ đó, mỗi khi lưu file `.lsp`
trong thư mục này, thay đổi được tự commit và đẩy lên GitHub sau khoảng 10-20 giây.
Công cụ tự chạy lại mỗi khi đăng nhập Windows.

Lưu ý: repo công khai, mọi file `.lsp` đặt trong thư mục này đều sẽ được đưa lên.

Tắt: đóng cửa sổ PowerShell đang chạy, rồi xóa `Tu dong commit DSTTTBL` trong `shell:startup`.
