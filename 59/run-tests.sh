#!/bin/bash
# task59 全场景测试（基本8＋境界6＝14シーン）
B=http://127.0.0.1:3001
echo "=== ① 編集前：GET /api/items ==="
curl -s $B/api/items; echo
echo "=== ② 編集：PUT /api/items/2 ==="
curl -si -X PUT -H "Content-Type: application/json" -d '{"name":"パン（6枚切り）"}' $B/api/items/2 | grep -E "^HTTP|^\{"
echo "=== ③ 編集後：GET /api/items/2 ==="
curl -s $B/api/items/2; echo
echo "=== ④ 削除：DELETE /api/items/3 ==="
curl -si -X DELETE $B/api/items/3 | grep -E "^HTTP|^\{"
echo "=== ⑤ 削除後：GET /api/items ==="
curl -s $B/api/items; echo
echo "=== ⑥ 存在しないIDの編集：PUT /api/items/99 ==="
curl -si -X PUT -H "Content-Type: application/json" -d '{"name":"テスト"}' $B/api/items/99 | grep -E "^HTTP|^\{"
echo "=== ⑦ 存在しないIDの削除：DELETE /api/items/99 ==="
curl -si -X DELETE $B/api/items/99 | grep -E "^HTTP|^\{"
echo "=== ⑧ nameが空：PUT /api/items/1 ==="
curl -si -X PUT -H "Content-Type: application/json" -d '{"name":""}' $B/api/items/1 | grep -E "^HTTP|^\{"
echo "=== ⑨ 非数字id：PUT /api/items/abc ==="
curl -si -X PUT -H "Content-Type: application/json" -d '{"name":"テスト"}' $B/api/items/abc | grep -E "^HTTP|^\{"
echo "=== ⑩ 非数字id：DELETE /api/items/abc ==="
curl -si -X DELETE $B/api/items/abc | grep -E "^HTTP|^\{"
echo "=== ⑪ idに空白混じり：PUT /api/items/%202 ==="
curl -si -X PUT -H "Content-Type: application/json" -d '{"name":"テスト"}' $B/api/items/%202 | grep -E "^HTTP|^\{"
echo "=== ⑫ リクエストボディなし：PUT /api/items/1 ==="
curl -si -X PUT $B/api/items/1 | grep -E "^HTTP|^\{"
echo "=== ⑬ nameが文字列以外（数字）：PUT /api/items/1 ==="
curl -si -X PUT -H "Content-Type: application/json" -d '{"name":123}' $B/api/items/1 | grep -E "^HTTP|^\{"
echo "=== ⑭ nameが空白のみ：PUT /api/items/1 ==="
curl -si -X PUT -H "Content-Type: application/json" -d '{"name":"   "}' $B/api/items/1 | grep -E "^HTTP|^\{"
