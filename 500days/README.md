# 500 天庆典 · 代码与数据交付包

解压后是一个总文件夹 `500天庆典-交付包`，里面两个子文件夹：

```
500天庆典-交付包/
├── code/   源代码
│   ├── 500天庆典.html     完整单页网站（HTML/CSS/JS/SVG 全内联，无外部依赖）
│   └── 重建说明.md        本文件
└── data/   数据库
    ├── accounts.json      账号表（可直接 PUT 回云端）
    ├── notes.json         留言表（可直接 PUT 回云端）
    ├── 账号名单.md        账号可读清单
    ├── 留言列表.md        留言可读清单
    └── restore.sh         一键写回脚本
```

## 一、把网站跑起来

1. `code/500天庆典.html` 双击即可在浏览器打开，或丢到任意静态服务器（Nginx / OSS / GitHub Pages 都行）。
2. 放到豆包：用豆包网页应用上传这个 html，得到的公网地址就是站点地址。

## 二、数据和网页的对应关系

页面里有两个云端存储地址常量，登录与留言都依赖它们：

| 用途 | 代码里的常量 | 数据结构 |
|---|---|---|
| 账号表 | `CLOUD_URL` | `{"name":"yj500_accounts","data":{"v":1,"users":[{"i":"账号","h":"哈希"}]}}` |
| 留言表 | `NOTES_URL` | `{"name":"yj500_notes","data":{"v":1,"notes":[{"t":"内容","i":"署名","at":时间戳毫秒}]}}` |

当前线上对象（这两个 ID 属于原作者的存储，删了就没法恢复）：

- 账号库：`ff808181a2289a8e01a24b4bb7587092`
- 留言库：`ff808181a2289a8e01a24fdee0062361`

## 三、完全重建一份一模一样的站

沿用原作者的对象 ID，直接执行：

```sh
cd data
./restore.sh ff808181a2289a8e01a24b4bb7587092 ff808181a2289a8e01a24fdee0062361
```

自己独立部署（推荐，不受原作者删除影响）：

1. 新建两个空对象：

```sh
curl -s -X POST https://api.restful-api.dev/objects \
  -H 'Content-Type: application/json' \
  -d '{"name":"yj500_accounts","data":{"v":1,"users":[]}}'
curl -s -X POST https://api.restful-api.dev/objects \
  -H 'Content-Type: application/json' \
  -d '{"name":"yj500_notes","data":{"v":1,"notes":[]}}'
```

2. 记下返回的 `id`，用 `./restore.sh <账号ID> <留言ID>` 把数据灌进去。
3. 把 `500天庆典.html` 里的 `CLOUD_URL`、`NOTES_URL` 换成新对象地址（`https://api.restful-api.dev/objects/<id>`）。
4. 部署 html，完成。

该服务只持久化 `data` 字段，PUT 的 body 顶层只认 `name` 和 `data`。

## 四、账号规则

- 管理员：`WeiChenrui` / `qwerty123456`，写在代码里（`rootUser`），不写入云端账号表。
- 普通账号：由管理员在页面 06 面板添加，存云端 `users`；账号比对大小写不敏感。
- 密码哈希：FNV-1a 32 位，输入 `yj500|小写账号|去空格密码`，输出转 36 进制，只能校验不能反推。
- 管理员可在留言卡右上角删除任意留言（点一次变「确认删除」，再点一次生效）。

## 五、可改的文案与配置

在 `500天庆典.html` 里搜索这些常量：

- `const SITE_NAME = "研究 OJ";`
- `const COPY_TEXT = ...`（分享文案）
- `const rootUser = { i: 'WeiChenrui', h: pwHash(...) }`
- 历程数据在「02 我们的历程」区块的数组里，来源是 YJ Oauth 公告「Our growth」

## 六、已知限制

账号库/留言库是公开的匿名 JSON 接口：知道地址的人可以读、也可以改，没有鉴权，也没有长期可用性承诺。适合典礼这种轻量场景，别放敏感信息。
