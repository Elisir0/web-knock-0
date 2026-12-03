# 課題59：登録データの編集・削除機能の実装

SQLite データベース（`items.db`）で管理している登録データに対し、**編集（PUT）**・**削除（DELETE）** を行う API を実装した。
主な動作：

- `:id` は**正の整数のみ**受け付ける（純数字文字列以外は 400 `Invalid id`。空白混じり・0・負数・小数も不可）
- 該当するデータが存在しない場合は 404
- `name` は**文字列かつ空白のみでないこと**（空・非文字列・本文なしは 400）
- SQL はすべてプレースホルダ（`?`）付きプリペアドステートメントで組み立て、SQLインジェクションを防ぐ

## コードの各部分の役割

| 部分 | 役割 | 区分 |
|------|------|------|
| `new DatabaseSync('./items.db')` | `node:sqlite`（Node.js 組み込み）で DB に接続する | 既存 |
| `app.get('/api/items')` | 一覧取得：`SELECT ... ORDER BY id` で全件返す | 既存 |
| `app.get('/api/items/:id')` | 1件取得：`WHERE id = ?` で該当行を返す | 既存 |
| `parsePositiveId(req.params.id)` | **id の入力チェック**。正規表現 `^\d+$` で純数字のみ許可し、正の整数でなければ 400 `Invalid id` を返す | 追加 |
| `req.body && typeof req.body.name === 'string'` | **name の入力チェック**。本文なし・非文字列は安全に空扱いにして 400 を返す（`trim()` で空白のみも無効） | 追加 |
| `app.put('/api/items/:id')` | **編集**：`UPDATE items SET name = ? WHERE id = ?` を実行し、更新後の行を返す | 追加 |
| `app.delete('/api/items/:id')` | **削除**：`DELETE FROM items WHERE id = ?` を実行する | 追加 |
| `result.changes === 0 → 404` | UPDATE/DELETE の影響行数が0なら「該当なし」として 404 を返す | 追加 |

## コード（server.js の該当部分）

```js
import express from 'express';
import { DatabaseSync } from 'node:sqlite';

const db = new DatabaseSync('./items.db');

const app = express();
app.use(express.json());

const parsePositiveId = (rawId) => {
  if (!/^\d+$/.test(rawId)) return null;
  const id = Number(rawId);
  return id > 0 ? id : null;
};

app.put('/api/items/:id', (req, res) => {
  const id = parsePositiveId(req.params.id);
  if (id === null) {
    return res.status(400).json({ error: 'Invalid id' });
  }
  const name = req.body && typeof req.body.name === 'string' ? req.body.name.trim() : '';
  if (!name) {
    return res.status(400).json({ error: 'name is required' });
  }
  const result = db.prepare('UPDATE items SET name = ? WHERE id = ?').run(name, id);
  if (result.changes === 0) {
    return res.status(404).json({ error: 'Item not found' });
  }
  const item = db.prepare('SELECT id, name FROM items WHERE id = ?').get(id);
  res.json(item);
});

app.delete('/api/items/:id', (req, res) => {
  const id = parsePositiveId(req.params.id);
  if (id === null) {
    return res.status(400).json({ error: 'Invalid id' });
  }
  const result = db.prepare('DELETE FROM items WHERE id = ?').run(id);
  if (result.changes === 0) {
    return res.status(404).json({ error: 'Item not found' });
  }
  res.json({ message: 'deleted', id });
});
```

## 動作確認（curl コマンド例と結果）

### ① 編集前の一覧

```bash
$ curl http://localhost:3001/api/items
[{"id":1,"name":"牛乳"},{"id":2,"name":"パン"},{"id":3,"name":"卵"}]
```

### ② 編集（id=2 の name を更新）

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":"パン（6枚切り）"}' http://localhost:3001/api/items/2
HTTP/1.1 200 OK
{"id":2,"name":"パン（6枚切り）"}
```

### ③ 編集後の確認

```bash
$ curl http://localhost:3001/api/items/2
{"id":2,"name":"パン（6枚切り）"}
```

### ④ 削除（id=3 を削除）

```bash
$ curl -i -X DELETE http://localhost:3001/api/items/3
HTTP/1.1 200 OK
{"message":"deleted","id":3}
```

### ⑤ 削除後の一覧

```bash
$ curl http://localhost:3001/api/items
[{"id":1,"name":"牛乳"},{"id":2,"name":"パン（6枚切り）"}]
```

<details>
<summary>エラー系・境界値テスト（⑥〜⑭）を表示</summary>

### ⑥ 存在しない ID の編集 → 404

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":"テスト"}' http://localhost:3001/api/items/99
HTTP/1.1 404 Not Found
{"error":"Item not found"}
```

### ⑦ 存在しない ID の削除 → 404

```bash
$ curl -i -X DELETE http://localhost:3001/api/items/99
HTTP/1.1 404 Not Found
{"error":"Item not found"}
```

### ⑧ name が空 → 400

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":""}' http://localhost:3001/api/items/1
HTTP/1.1 400 Bad Request
{"error":"name is required"}
```

### ⑨ 非数字の id（PUT）→ 400（入力チェック）

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":"テスト"}' http://localhost:3001/api/items/abc
HTTP/1.1 400 Bad Request
{"error":"Invalid id"}
```

### ⑩ 非数字の id（DELETE）→ 400

```bash
$ curl -i -X DELETE http://localhost:3001/api/items/abc
HTTP/1.1 400 Bad Request
{"error":"Invalid id"}
```

### ⑪ id に空白が混ざる（" 2"）→ 400

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":"テスト"}' http://localhost:3001/api/items/%202
HTTP/1.1 400 Bad Request
{"error":"Invalid id"}
```

### ⑫ リクエストボディなし → 400（500 にならない）

```bash
$ curl -i -X PUT http://localhost:3001/api/items/1
HTTP/1.1 400 Bad Request
{"error":"name is required"}
```

### ⑬ name が文字列以外（数字）→ 400

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":123}' http://localhost:3001/api/items/1
HTTP/1.1 400 Bad Request
{"error":"name is required"}
```

### ⑭ name が空白のみ → 400

```bash
$ curl -i -X PUT -H "Content-Type: application/json" \
    -d '{"name":"   "}' http://localhost:3001/api/items/1
HTTP/1.1 400 Bad Request
{"error":"name is required"}
```

</details>