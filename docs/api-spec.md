# API 设计（V1）

Base URL: `/api/v1`

## 1. 鉴权

### 1.1 微信登录
- `POST /auth/wx-login`
- 入参：`code`
- 出参：`access_token`, `refresh_token`, `user_profile`

## 2. 文件上传与配置

### 2.1 创建上传任务
- `POST /files/upload/init`
- 入参：`file_name`, `file_size`, `file_type`, `md5`
- 出参：`upload_id`, `chunk_size`, `cos_temp_credential`

### 2.2 完成上传
- `POST /files/upload/complete`
- 入参：`upload_id`, `cos_object_key`
- 出参：`file_id`

### 2.3 设置权限策略
- `PUT /files/{file_id}/policy`
- 入参：
  - `access_password`（可选）
  - `max_views`
  - `effective_at`, `expire_at`
  - `allow_download/copy/print/forward`
  - `watermark_enabled`, `watermark_text_tpl`
  - `whitelist_openids[]`, `whitelist_mobiles[]`

### 2.4 文件列表
- `GET /files?status=normal|expired|burned|blocked&page=1&page_size=20`

### 2.5 文件详情
- `GET /files/{file_id}`

### 2.6 销毁文件
- `POST /files/{file_id}/destroy`

## 3. 分享与预览

### 3.1 生成分享信息
- `POST /files/{file_id}/share`
- 出参：`share_code`, `mini_program_path`, `qr_code_url`

### 3.2 分享码解析
- `GET /share/{share_code}`
- 返回基础信息，不返回源文件地址

### 3.3 预览前校验
- `POST /preview/authorize`
- 入参：`share_code`, `password`, `device_fingerprint`
- 出参：`preview_token`, `expires_in`, `render_mode`

### 3.4 拉取预览资源
- `GET /preview/resource?token=xxx&page=1`
- 返回：短时签名 URL（图片页/PDF流/HLS m3u8）

### 3.5 上报访问日志
- `POST /preview/heartbeat`
- 入参：`token`, `duration_sec`, `event`

## 4. 访问日志

### 4.1 文件访问记录
- `GET /files/{file_id}/visits?page=1&page_size=50`

## 5. 管理后台

### 5.1 用户管理
- `GET /admin/users`
- `POST /admin/users/{user_id}/block`

### 5.2 文件管理
- `GET /admin/files`
- `POST /admin/files/{file_id}/block`
- `DELETE /admin/files/{file_id}`

### 5.3 统计看板
- `GET /admin/stats/overview`
  - `upload_count`
  - `visit_count`
  - `destroy_count`
  - `active_user_count`
