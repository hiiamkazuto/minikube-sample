#!/bin/bash
set -e

echo "🛠 ツールをインストール中..."
mise install

echo "🚀 クラスタを作成中..."
kind create cluster --config kind-config.yaml

echo "📦 Istio をインストール中..."
istioctl install --set profile=demo -y

echo "🔧 Istio IngressGateway を NodePort に変更中..."
kubectl patch svc istio-ingressgateway -n istio-system -p '{"spec": {"type": "NodePort", "ports": [{"name": "http2", "port": 80, "targetPort": 8080, "nodePort": 30000}]}}'

echo "📦 Namespace を作成中..."
kubectl apply -f my-app/namespace.yaml

echo "🎯 アプリケーションをデプロイ中..."
kubectl apply -f my-app/app.yaml
kubectl apply -f my-app/nginx-hello-hpa.yaml

echo "🌐 Istio Gateway/VirtualService をデプロイ中..."
kubectl apply -f istio-ingress/ingress.yaml

echo "⏳ Pod の起動を待機中..."
kubectl wait --for=condition=ready pod -l app=nginx-hello -n my-app --timeout=120s

echo "✅ デプロイ完了！"
echo ""
kubectl get all -n my-app
echo ""
echo "動作確認（Istio IngressGateway 経由）："
echo "  curl http://localhost:30000"
