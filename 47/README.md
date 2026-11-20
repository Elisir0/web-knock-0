# 課題47：PUT（またはPATCH）でデータを更新するAPIの作成

`/api/items/:id` への PUT リクエストで、サーバ側の配列で管理しているアイテムの内容を更新して返す API を実装した。
該当するデータがない場合は 404、`name` が空の場合は 400 を返す。

**PUT と PATCH の違い**：PUT はリソースを「全体を置き換え」、PATCH は「一部分だけを変更」する。今回は name の更新のみなので意味的には PATCH に近いが、簡易管理のため PUT で実装した。

## コードの各部分の役割

| 部分 | 役割 |
|------|------|
| `app.use(express.json())` | リクエストの JSON ボディを `req.body` で読めるようにするミドルウェア（課題43） |
| `const items = [...]` | サーバ側で管理する簡易データの配列（課題44・46） |
| `app.put('/api/items/:id', …)` | `:id` のパスパラメータで対象を特定し（課題45）、内容を更新して返す（本課題47） |
| `items.find(…)` | id が一致するアイテムを配列から探す |
| `if (!item) → 404` | 該当するデータがなければ 404 とエラーメッセージ（JSON）を返す |
| `if (!name) → 400` | name が空なら 400 を返す入力チェック（課題46） |
| `item.name = name` → `res.json(item)` | 更新を反映し、更新後のアイテムを返す |

## コード（server.js の該当部分）

```js
import express from 'express';

const app = express();
app.use(express.json());

const items = [
  { id: 1, name: '牛乳' },
  { id: 2, name: 'パン' },
  { id: 3, name: '卵' },
];

app.put('/api/items/:id', (req, res) => {
  const item = items.find((i) => i.id === Number(req.params.id));
  if (!item) {
    return res.status(404).json({ error: 'Item not found' });
  }
  const name = req.body.name?.trim();
  if (!name) {
    return res.status(400).json({ error: 'name is required' });
  }
  item.name = name;
  res.json(item);
});
```

## 動作確認（curl コマンド例と結果）

### ① 更新前

```bash
$ curl http://localhost:3000/api/items/2
{"id":2,"name":"パン"}
```

### ② PUT で更新（name を「パン（6枚切り）」に変更）

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":"パン（6枚切り）"}' http://localhost:3000/api/items/2
HTTP/1.1 200 OK
Content-Type: application/json; charset=utf-8

{"id":2,"name":"パン（6枚切り）"}
```

### ③ 更新後

```bash
$ curl http://localhost:3000/api/items/2
{"id":2,"name":"パン（6枚切り）"}
```

### ④ 存在しない ID の場合（404）

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":"テスト"}' http://localhost:3000/api/items/99
HTTP/1.1 404 Not Found

{"error":"Item not found"}
```

### ⑤ name が空の場合（400）

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":""}' http://localhost:3000/api/items/2
HTTP/1.1 400 Bad Request

{"error":"name is required"}
```

