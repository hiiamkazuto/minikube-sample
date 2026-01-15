#!/bin/bash
set -e

echo "🗑 クラスタを削除中..."
kind delete cluster --name my-cluster

echo "✅ クリーンアップ完了！"
