# 課題68：認証が必要なページ／API

ログインしていないとアクセスできない API エンドポイント（`GET /api/me`）を、**ミドルウェア関数 `requireAuth`** として実装した。

- 認証チェックをミドルウェアとして分離し、ルートの前に挟む。保護対象が増えても同じ関数を使い回せる
- 未認証には 401 を返す。401 は「認証されていない」ことを示すステータスコード
- ログイン成功時に `req.session.userId` をセッションへ保存する。セッション管理（express-session）と登録・ログイン API は前提として用意済みで、秘密鍵は環境変数 `SESSION_SECRET` から読み込む

## 各部分の役割

| 部分 | 役割 |
|------|------|
| `requireAuth` | `req.session.userId` がなければ **401 `Authentication required`** を返して処理を止めるミドルウェア |
| `app.get('/api/me', requireAuth, …)` | 保護対象エンドポイント。ミドルウェアを通過した場合のみ、ログイン中ユーザの情報を返す |

## コード（server.js の該当部分）

```js
const requireAuth = (req, res, next) => {
  if (!req.session.userId) {
    return res.status(401).json({ error: 'Authentication required' });
  }
  next();
};

app.get('/api/me', requireAuth, (req, res) => {
  const user = db
    .prepare('SELECT id, username FROM users WHERE id = ?')
    .get(req.session.userId);
  if (!user) {
    return res.status(401).json({ error: 'Authentication required' });
  }
  res.json(user);
});
```

## 動作確認（curl コマンド例と結果）

### 前提：ユーザを登録してログイン

```bash
$ curl -X POST -H "Content-Type: application/json" \
    -d '{"username":"alice","password":"pass1234"}' http://localhost:3003/api/register
{"message":"registered"}

$ curl -c cookies.txt -X POST -H "Content-Type: application/json" \
    -d '{"username":"alice","password":"pass1234"}' http://localhost:3003/api/login
{"message":"logged in","userId":1}
```

### ① 未認証でアクセス → 401

```bash
$ curl -i http://localhost:3003/api/me
HTTP/1.1 401 Unauthorized
{"error":"Authentication required"}
```

### ② ログイン済みでアクセス → 200

```bash
$ curl -i -b cookies.txt http://localhost:3003/api/me
HTTP/1.1 200 OK
{"id":1,"username":"alice"}
```

### ③ ログアウト後にアクセス → 401

```bash
$ curl -b cookies.txt -X POST http://localhost:3003/api/logout
{"message":"logged out"}

$ curl -i -b cookies.txt http://localhost:3003/api/me
HTTP/1.1 401 Unauthorized
{"error":"Authentication required"}
```

## 実行方法

```bash
npm install
SESSION_SECRET=$(node -e "console.log(require('crypto').randomBytes(32).toString('hex'))") \
  npm start      # http://localhost:3003
```