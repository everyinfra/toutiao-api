# Toutiao API（今日头条 API）

[English](#english) · [中文](#中文)

## English

This repo reads public Toutiao data with Python or curl. You can read a user's profile, the user's posts, and an article's details. You need one EveryInfra API key. You do not need a Toutiao account or cookie. The same API also works as an MCP tool in Claude and Cursor. Billing is per call: these 3 capabilities cost $0.56 per 1,000 calls (about $0.00056 per call). Failed calls and empty results are not charged. The EveryInfra Toutiao API has 6 capabilities, all listed on the platform page: <https://everyinfra.com/en/toutiao-api?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_intro>

### Quick start

```bash
git clone https://github.com/everyinfra/toutiao-api.git
cd toutiao-api
pip install -r requirements.txt
export EVERYINFRA_API_KEY=<your API key>
python main.py profile MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw
python main.py posts MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw --out posts.csv
python main.py article https://www.toutiao.com/article/7450114952884503059/ --out article.json
```

- For `profile` and `posts`, pass the user's page token (usually starting with MS4w) or the full profile link, not a nickname or numeric UID.
- For `article`, pass an /article/<id>/ link; a video link also works.
- Without `--out`, the command prints the first 3 rows as JSON. With `--out`, it saves a .csv or .json file. The CSV has a BOM, so Excel opens it without garbled text.
- Register at everyinfra.com, then create the API key in the console. Steps: <https://everyinfra.com/en/docs?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_quickstart#quickstart>

### curl

```bash
curl -X POST https://api.everyinfra.com/api/v1/social \
  -H "Authorization: Bearer $EVERYINFRA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"platform":"toutiao","action":"profile","params":{"user_id":"MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw"}}'
```

All capabilities use the same URL. Change `action` and `params` to call another one. Examples for `user_posts` and `article` are in [examples/curl.sh](examples/curl.sh).

### Claude and Cursor (MCP)

The remote MCP URL is <https://api.everyinfra.com/mcp>. Add the `Authorization: Bearer` header with your API key. EveryInfra runs the server, so you install no local program.

Claude Code:

```bash
claude mcp add --transport http everyinfra https://api.everyinfra.com/mcp --header "Authorization: Bearer <API Key>"
```

Cursor and other clients that read `mcp.json` ([examples/mcp.json](examples/mcp.json)):

```json
{
  "mcpServers": {
    "everyinfra": {
      "url": "https://api.everyinfra.com/mcp",
      "headers": {
        "Authorization": "Bearer <API Key>"
      }
    }
  }
}
```

Custom connectors in Claude on the web and desktop, and ChatGPT, accept only a URL. Enter <https://api.everyinfra.com/mcp/all>, sign in to EveryInfra when asked, and allow access. You do not need to enter a key. Full steps: <https://everyinfra.com/en/mcp-server?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_mcp>

### Price

| `action` | Per 1,000 calls |
|---|---|
| `profile` | $0.56 |
| `user_posts` | $0.56 |
| `article` | $0.56 |

- Billing is per call, about $0.00056 each. Failed calls, empty results, parameter errors, and authentication failures are not charged.
- A new account gets a $1 trial allowance, valid for 24 hours. No credit card is needed. How to claim it: <https://everyinfra.com/en/pricing?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_pricing>
- Prices for the other 3 Toutiao capabilities are on the platform page: <https://everyinfra.com/en/toutiao-api?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_pricing>

### Fields

These are the fields that the 3 capabilities returned in our test. Each meaning is the first sentence of the field's entry in the API documentation. The link under each table has the full text.

#### `profile` (profile or object details)

| Field | Meaning |
|---|---|
| `user_id` | User's unique ID on the platform. |
| `nickname` | Author nickname. |
| `bio` | Profile bio written by the account; may contain line breaks and emoji. |
| `url` | Link to the record on the platform. |
| `avatar_url` | Avatar image link. |
| `is_verified` | Whether the platform verified the account. null means it cannot be determined. |
| `verify_reason` | Verification description. |
| `platform` | Source platform identifier, the same as platform in the request (for example xiaohongshu, tiktok). |

All parameters and fields: <https://everyinfra.com/en/toutiao-api/profile?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_fields_profile>

#### `user_posts` (user content)

| Field | Meaning |
|---|---|
| `id` | The record's unique ID on the platform. |
| `url` | Link to the record on the platform. |
| `type` | Record type; values depend on the capability (for example video / image / text). |
| `title` | Title. null when the platform has no titles (for example text-only posts). |
| `text` | Body text with HTML removed, returned in full and never cut short (on a few platforms the list results themselves carry only an excerpt; the platform's field notes say so). |
| `cover` | Cover image. |
| `read_count` | Read count. |
| `like_count` | Likes. null means the platform or this capability does not disclose it; it is not 0. |
| `comment_count` | Comments. null means not disclosed, not 0. |
| `share_count` | Shares. null means not disclosed, not 0. |
| `source` | Source. |
| `author_name` | Author's display name. |
| `author_id` | The author's MS4w profile token (video, landscape videos only); pass it as `user_id` to profile or user_posts. |
| `author_verified` | Whether the author is verified; on comments, the commenter. |
| `author_auth_info` | Verification description, such as a field creator; on comments, the commenter's, such as an official account. |
| `posted_at` | Publish time in ISO 8601, UTC (for example 2026-08-07T12:34:56+00:00). |
| `platform` | Source platform identifier, the same as platform in the request (for example xiaohongshu, tiktok). |
| `play_count` | Play count. |
| `duration_sec` | Video length in seconds, the same value as duration_seconds (both names are returned); present only for video content. |
| `duration_seconds` | Duration in seconds. null for content that is not video or audio. |

All parameters and fields: <https://everyinfra.com/en/toutiao-api/user_posts?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_fields_user_posts>

#### `article` (article details)

| Field | Meaning |
|---|---|
| `id` | The record's unique ID on the platform. |
| `url` | Link to the record on the platform. |
| `type` | Record type; values depend on the capability (for example video / image / text). |
| `title` | Title. null when the platform has no titles (for example text-only posts). |
| `text` | Body text with HTML removed, returned in full and never cut short (on a few platforms the list results themselves carry only an excerpt; the platform's field notes say so). |
| `content_text` | Body text. |
| `cover` | Cover image. |
| `read_count` | Read count. |
| `like_count` | Likes. null means the platform or this capability does not disclose it; it is not 0. |
| `comment_count` | Comments. null means not disclosed, not 0. |
| `share_count` | Shares. null means not disclosed, not 0. |
| `source` | Source. |
| `author_name` | Author's display name. |
| `author_id` | The author's MS4w profile token (video, landscape videos only); pass it as `user_id` to profile or user_posts. |
| `author_verified` | Whether the author is verified; on comments, the commenter. |
| `author_auth_info` | Verification description, such as a field creator; on comments, the commenter's, such as an official account. |
| `region` | Region. |
| `posted_at` | Publish time in ISO 8601, UTC (for example 2026-08-07T12:34:56+00:00). |
| `platform` | Source platform identifier, the same as platform in the request (for example xiaohongshu, tiktok). |
| `image_urls` | Array of image links in the platform's display order; absent when there are no images. |

All parameters and fields: <https://everyinfra.com/en/toutiao-api/article?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_fields_article>

### FAQ

**Do I need a Toutiao account or cookie to call the API?**

No. Send the `Authorization: Bearer` header with your API key. The request body holds `platform`, `action`, and the capability parameters. You do not scan a QR code, keep a login session, or open a browser.

**How much does it cost? Are failed calls charged? Is there a free allowance?**

Billing is per call, from $0.56 per 1,000 calls. Failed calls, empty results, parameter errors, and authentication failures are not charged. A new account gets a $1 trial allowance, valid for 24 hours. No credit card is needed. How to claim it: <https://everyinfra.com/en/pricing?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_faq>

**Can I connect the Toutiao API to Claude or Cursor?**

Yes. The remote MCP URL is <https://api.everyinfra.com/mcp>. Add the `Authorization: Bearer` header with your API key. You install no local program. Setup for Claude, Cursor, ChatGPT, and Claude Code: <https://everyinfra.com/en/mcp-server?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_faq>.

**What legal points apply when I use Toutiao data?**

The EveryInfra Terms of Service require you to make sure your use of the data follows applicable law and the terms of the relevant platform. Do not use the data for anything illegal or anything that violates privacy or intellectual property rights. Do not use bulk scraping for harassment, fraud, or other abuse. When you use personal information such as nicknames and avatars, keep only the fields your business needs.

**Which Toutiao data can I get?**

The EveryInfra Toutiao API has 6 capabilities:

- article details
- profile or object details
- user content
- profile search
- comments
- video details

Parameters and return fields for each capability are on the platform page: <https://everyinfra.com/en/toutiao-api?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=en_faq>

### Tested

Before release, we ran the 3 commands in Quick start against the live API with this repo's code.

| Command | Time (Singapore, UTC+8) | Rows | Charged |
|---|---|---|---|
| `python main.py profile MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw` | 2026-11-29 19:21 | 1 | $0.000556 |
| `python main.py posts MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw --out posts.csv` | 2026-11-29 19:21 | 20 | $0.000556 |
| `python main.py article https://www.toutiao.com/article/7450114952884503059/ --out article.json` | 2026-11-29 19:22 | 1 | $0.000556 |

## 中文

本仓库用 Python 或 curl 读今日头条公开数据：读用户资料、用户的发文列表和文章详情。只需一把 EveryInfra API Key，不用今日头条账号和 Cookie，也能作为 MCP 工具接进 Claude、Cursor。按调用次数计费，这 3 个能力每千次 $0.56（每次约 $0.00056），失败和空结果不收费。今日头条共 6 个能力：<https://everyinfra.com/toutiao-api?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_intro>

### 快速开始

```bash
git clone https://github.com/everyinfra/toutiao-api.git
cd toutiao-api
pip install -r requirements.txt
export EVERYINFRA_API_KEY=<你的 API Key>
python main.py profile MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw
python main.py posts MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw --out posts.csv
python main.py article https://www.toutiao.com/article/7450114952884503059/ --out article.json
```

- `profile` 和 `posts` 传用户主页的 token（通常 MS4w 开头），也可以传完整头条主页链接；不是昵称或数字 UID。
- `article` 传 /article/<ID>/ 文章链接，也可以传视频链接。
- 不加 `--out` 时打印前 3 条 JSON；加 `--out` 存成 .csv 或 .json。CSV 带 BOM，Excel 直接打开不乱码。
- API Key 在 everyinfra.com 注册后到控制台创建，步骤见 <https://everyinfra.com/docs?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_quickstart#quickstart>

### 用 curl 调

```bash
curl -X POST https://api.everyinfra.com/api/v1/social \
  -H "Authorization: Bearer $EVERYINFRA_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"platform":"toutiao","action":"profile","params":{"user_id":"MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw"}}'
```

所有能力都发到同一个地址，换 `action` 和 `params` 就行；`user_posts`、`article` 的写法见 [examples/curl.sh](examples/curl.sh)。

### 接进 Claude、Cursor（MCP）

远程 MCP 地址是 <https://api.everyinfra.com/mcp>，请求头加 `Authorization: Bearer` 和 API Key；服务器由 EveryInfra 运行，不用装本地程序。

Claude Code：

```bash
claude mcp add --transport http everyinfra https://api.everyinfra.com/mcp --header "Authorization: Bearer <API Key>"
```

Cursor 等读 `mcp.json` 的客户端（[examples/mcp.json](examples/mcp.json)）：

```json
{
  "mcpServers": {
    "everyinfra": {
      "url": "https://api.everyinfra.com/mcp",
      "headers": {
        "Authorization": "Bearer <API Key>"
      }
    }
  }
}
```

Claude 网页版和桌面版的自定义连接器、ChatGPT 只能填网址：填 <https://api.everyinfra.com/mcp/all>，连接时登录 EveryInfra 并允许，不用填 Key。完整步骤见 <https://everyinfra.com/mcp-server?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_mcp>

### 价格

| 能力 | `action` | 每千次 |
|---|---|---|
| 主页或对象详情 | `profile` | $0.56 |
| 用户内容 | `user_posts` | $0.56 |
| 文章详情 | `article` | $0.56 |

- 按调用次数计费，每次约 $0.00056；失败、空结果、参数错误和鉴权失败都不收费。
- 新账号有 $1 试用额度，24 小时内有效，不用信用卡，领取方式见 <https://everyinfra.com/pricing?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_pricing>
- 今日头条其他 3 个能力的单价见平台页 <https://everyinfra.com/toutiao-api?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_pricing>

### 返回字段

下面是这 3 个能力实测返回的字段，含义取自接口文档每条说明的第一句，完整说明在每张表下面的链接里。

#### `profile`（主页或对象详情）

| 字段 | 含义 |
|---|---|
| `user_id` | 用户在原平台的唯一 ID。 |
| `nickname` | 作者昵称。 |
| `bio` | 个人简介，账号自己填写的文本。 |
| `url` | 该记录在原平台上的可访问链接。 |
| `avatar_url` | 头像图片链接。 |
| `is_verified` | 是否为平台认证账号（蓝V等）。 |
| `verify_reason` | 认证说明。 |
| `platform` | 数据来源平台标识，与请求里的 platform 一致（如 xiaohongshu、tiktok）。 |

完整参数和字段：<https://everyinfra.com/toutiao-api/profile?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_fields_profile>

#### `user_posts`（用户内容）

| 字段 | 含义 |
|---|---|
| `id` | 该记录在原平台上的唯一标识。 |
| `url` | 该记录在原平台上的可访问链接。 |
| `type` | 记录类型，取值随能力而定（如 video / image / text）。 |
| `title` | 标题。 |
| `text` | 正文内容，已去除 HTML 标签，全文返回、不截断（个别平台的列表结果本身只有摘要，以该平台的字段说明为准）。 |
| `cover` | 封面图。 |
| `read_count` | 阅读量。 |
| `like_count` | 点赞数。 |
| `comment_count` | 评论数。 |
| `share_count` | 分享/转发数。 |
| `source` | 来源。 |
| `author_name` | 作者昵称（显示名）。 |
| `author_id` | 作者在原平台的唯一 ID。 |
| `author_verified` | 作者是否认证（comments 上是评论者）。 |
| `author_auth_info` | 认证信息（如「XX领域创作者」；comments 上是评论者的，如「…官方账号」）；没认证时没有，多数评论者没有。 |
| `posted_at` | 发布时间，ISO 8601 格式、UTC 时区（如 2026-08-07T12:34:56+00:00）。 |
| `platform` | 数据来源平台标识，与请求里的 platform 一致（如 xiaohongshu、tiktok）。 |
| `play_count` | 播放量。 |
| `duration_sec` | 视频时长，单位秒，与 duration_seconds 同值（两个名字都返回）；只有视频内容有。 |
| `duration_seconds` | 时长，单位秒。 |

完整参数和字段：<https://everyinfra.com/toutiao-api/user_posts?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_fields_user_posts>

#### `article`（文章详情）

| 字段 | 含义 |
|---|---|
| `id` | 该记录在原平台上的唯一标识。 |
| `url` | 该记录在原平台上的可访问链接。 |
| `type` | 记录类型，取值随能力而定（如 video / image / text）。 |
| `title` | 标题。 |
| `text` | 正文内容，已去除 HTML 标签，全文返回、不截断（个别平台的列表结果本身只有摘要，以该平台的字段说明为准）。 |
| `content_text` | 正文文本。 |
| `cover` | 封面图。 |
| `read_count` | 阅读量。 |
| `like_count` | 点赞数。 |
| `comment_count` | 评论数。 |
| `share_count` | 分享/转发数。 |
| `source` | 来源。 |
| `author_name` | 作者昵称（显示名）。 |
| `author_id` | 作者在原平台的唯一 ID。 |
| `author_verified` | 作者是否认证（comments 上是评论者）。 |
| `author_auth_info` | 认证信息（如「XX领域创作者」；comments 上是评论者的，如「…官方账号」）；没认证时没有，多数评论者没有。 |
| `region` | 地区。 |
| `posted_at` | 发布时间，ISO 8601 格式、UTC 时区（如 2026-08-07T12:34:56+00:00）。 |
| `platform` | 数据来源平台标识，与请求里的 platform 一致（如 xiaohongshu、tiktok）。 |
| `image_urls` | 图片链接数组，按平台展示顺序；没有图片时不出现这个字段。 |

完整参数和字段：<https://everyinfra.com/toutiao-api/article?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_fields_article>

### 常见问题

**调用时要不要提供今日头条账号或 Cookie？**

不用，请求头带 `Authorization: Bearer` 和 API Key 就能调，请求体写 `platform`、`action` 和能力参数。不用扫码、维护登录状态，也不用开浏览器。

**怎么收费？失败了收不收钱？有免费额度吗？**

按调用次数计费，每千次 $0.56 起。失败、空结果、参数错误和鉴权失败都不收费。新账号有 $1 试用额度，24 小时内有效，不用信用卡，领取方式见定价页 <https://everyinfra.com/pricing?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_faq>

**能把今日头条接口接进 Claude、Cursor 吗？**

能，远程 MCP 地址是 <https://api.everyinfra.com/mcp>，请求头加 `Authorization: Bearer` 和 API Key，不用装本地程序。Claude、Cursor、ChatGPT、Claude Code 配置见 <https://everyinfra.com/mcp-server?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_faq>。

**用今日头条数据要注意哪些合规问题？**

EveryInfra 服务条款要求你自行确保数据用法符合适用法律和相关平台条款，禁止用于违法、侵犯隐私或知识产权，或批量抓取用于骚扰、欺诈等恶意用途。用到昵称、头像等个人信息时，只留业务用得上的字段。

**可以拿到今日头条的哪些数据？**

今日头条有 6 个能力：文章详情、主页或对象详情、用户内容、账号搜索、评论、视频详情。每个能力的参数和返回字段见平台页 <https://everyinfra.com/toutiao-api?utm_source=github&utm_medium=example_repo&utm_campaign=toutiao-api&utm_content=zh_faq>

### 实测记录

发布前用本仓的代码对线上接口跑过一遍，命令就是「快速开始」里的 3 条。

| 命令 | 时间（新加坡时间） | 返回条数 | 扣费 |
|---|---|---|---|
| `python main.py profile MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw` | 2026-11-29 19:21 | 1 | $0.000556 |
| `python main.py posts MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw --out posts.csv` | 2026-11-29 19:21 | 20 | $0.000556 |
| `python main.py article https://www.toutiao.com/article/7450114952884503059/ --out article.json` | 2026-11-29 19:22 | 1 | $0.000556 |

`article` 返回的一条（正文截到 60 字，作者字段没放进来）：

```json
{
  "id": "7450114952884503059",
  "type": "article",
  "title": "“海阳船”再发“海阳箭”——谷神星一号海遥四运载火箭发射成功",
  "read_count": 96,
  "like_count": 4,
  "comment_count": 1,
  "share_count": 9,
  "region": "北京",
  "posted_at": "2024-12-19 21:31"
}
```

<!-- company-info -->
## Company

EveryInfra LLC · 30 N Gould St, Ste N, Sheridan, WY 82801, USA · +1 (307) 418-3419 · [everyinfra.com](https://everyinfra.com)
<!-- /company-info -->

## License

MIT
