# Server Tool

**Server Tool** là chương trình dòng lệnh (CLI) giúp **báo cáo nhanh trạng thái hệ thống Linux** như CPU, Memory, Disk, Services, Processes, Network,...

Công cụ cung cấp cái nhìn **nhanh, tổng quan và trực quan** về tình trạng hiện tại của máy chủ, phù hợp cho việc kiểm tra hệ thống, chẩn đoán nhanh và giám sát cơ bản.

## Tính năng

Server Tool hỗ trợ kiểm tra các thông tin:

* **CPU** — Thông tin và mức sử dụng CPU
* **Memory** — Thông tin và mức sử dụng bộ nhớ
* **Disk** — Mức độ sử dụng dung lượng lưu trữ
* **Services** — Trạng thái các service trên hệ thống
* **Processes** — Mức sử dụng tài nguyên của các tiến trình
* **Network** — Card mạng, DNS, kết nối Internet và các port đang mở
* **All** — Kiểm tra toàn bộ các thông tin trên

## Cài đặt

Clone repository:

```bash
git clone https://github.com/Khoahocbachkhoa/Linux-System-Monitor
cd Linux-System-Monitor
```

Sau đó chạy script cài đặt:

```bash
chmod +x ./scripts/install.sh
./scripts/install.sh
```

## Sử dụng

Cú pháp:

```text
server-tool [-h] [-p] [--cpu] [--sys] [--memory] [--disk-usage] [--services] [--proc] [--net] [--all]
```

## Các tùy chọn

| Option         | Mô tả                                                    |
| -------------- | -------------------------------------------------------- |
| `-h`, `--help` | In hướng dẫn sử dụng                                     |
| `-p`           | In thông số cấu hình                                     |
| `--cpu`        | Kiểm tra thông số và trạng thái CPU                      |
| `--sys`        | Kiểm tra thông tin hệ thống                              |
| `--memory`     | Kiểm tra thông tin bộ nhớ                                |
| `--disk-usage` | Kiểm tra mức độ sử dụng lưu trữ                          |
| `--services`   | Kiểm tra trạng thái các service                          |
| `--proc`       | Kiểm tra nhanh mức sử dụng tài nguyên của các tiến trình |
| `--net`        | Kiểm tra network, DNS, Internet và các port đang mở      |
| `--all`        | Thực hiện tất cả các kiểm tra                            |


## Gỡ cài đặt


```bash
chmod +x ./scripts/uninstall.sh
./scripts/uninstall.sh
```