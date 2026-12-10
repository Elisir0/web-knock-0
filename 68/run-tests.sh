#!/bin/bash
# task68 全场景测试（前提：登録・ログイン → ①未認証401 → ②認証済み200 → ③ログアウト後401）
B=http://127.0.0.1:3003
J=/tmp/t68-v2-cookies.txt
rm -f $J
echo "=== 前提：ユーザ登録 → ログインしてクッキー取得 ==="
curl -s -X POST -H "Content-Type: application/json" -d '{"username":"alice","password":"pass1234"}' $B/api/register; echo
curl -si -c $J -X POST -H "Content-Type: application/json" -d '{"username":"alice","password":"pass1234"}' $B/api/login | grep -E "^HTTP|^\{"
echo "=== ① 未認証でアクセス：GET /api/me → 401 ==="
curl -si $B/api/me | grep -E "^HTTP|^\{"
echo "=== ② ログイン済みでアクセス：GET /api/me → 200 ==="
curl -si -b $J $B/api/me | grep -E "^HTTP|^\{"
echo "=== ③ ログアウト後にアクセス：GET /api/me → 401（閉ループ確認） ==="
curl -s -b $J -X POST $B/api/logout > /dev/null
curl -si -b $J $B/api/me | grep -E "^HTTP|^\{"
