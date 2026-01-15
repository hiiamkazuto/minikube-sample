# Kubernetes Sample with kind

このプロジェクトは kind を使用してローカル Kubernetes 環境を構築し、サンプルアプリケーションをデプロイするためのものです

## 構成図

```mermaid
flowchart LR
    subgraph Host["ホスト"]
        Browser["ブラウザ localhost:30000"]
    end

    subgraph Kind["kind クラスタ"]
        subgraph CP["control-plane"]
            IG["Istio IngressGateway :30000"]
        end

        subgraph W1["worker-1"]
            direction TB
        end

        subgraph W2["worker-2"]
            direction TB
        end

        subgraph IstioSystem["istio-system namespace"]
            GW["Gateway"]
            VS["VirtualService"]
        end

        subgraph MyApp["my-app namespace"]
            SVC["Service nginx-hello"]
            DEP["Deployment nginx-hello"]
            HPA["HPA min:3 max:5"]
            POD1["Pod"]
            POD2["Pod"]
            POD3["Pod"]
        end
    end

    Browser --> IG
    IG --> GW
    GW --> VS
    VS --> SVC
    SVC --> POD1
    SVC --> POD2
    SVC --> POD3
    DEP --> POD1
    DEP --> POD2
    DEP --> POD3
    HPA --> DEP
```

## 前提条件

- [mise](https://mise.jdx.dev/) が導入済みであること
- Docker が起動していること

## セットアップ

```bash
mise install
```

## クラスタの起動

クラスタを作成：

```bash
kind create cluster --config kind-config.yaml
```

クラスタの確認：

```bash
kubectl cluster-info --context kind-my-cluster
```

```bash
kubectl get nodes
```

## アプリケーションのデプロイ

Namespace を作成：

```bash
kubectl apply -f my-app/namespace.yaml
```

アプリケーションをデプロイ：

```bash
kubectl apply -f my-app/app.yaml
```

HPA を設定：

```bash
kubectl apply -f my-app/nginx-hello-hpa.yaml
```

デプロイ状態を確認：

```bash
kubectl get all -n my-app
```

## 動作確認

Istio IngressGateway 経由でアクセス：

```bash
curl http://localhost:30000
```

## スクリプト

| スクリプト   | 説明                                                       |
| ------------ | ---------------------------------------------------------- |
| `setup.sh`   | クラスタ作成、Istio インストール、アプリデプロイを一括実行 |
| `cleanup.sh` | クラスタを削除                                             |

### セットアップ

すべてを一括でセットアップ：

```bash
./setup.sh
```

実行内容：

1. mise で必要なツールをインストール
2. kind クラスタを作成
3. Istio をインストール
4. Istio IngressGateway を NodePort に変更
5. my-app Namespace を作成
6. nginx-hello アプリをデプロイ
7. HPA を設定
8. Istio Gateway/VirtualService をデプロイ

### クリーンアップ

クラスタを削除：

```bash
./cleanup.sh
```

## クラスタ設定

`kind-config.yaml` の構成：

| ノード        | 役割     | 説明                                               |
| ------------- | -------- | -------------------------------------------------- |
| control-plane | マスター | Istio IngressGateway 用にポート 30000 をマッピング |
| worker        | ワーカー | アプリケーション用                                 |
| worker        | ワーカー | アプリケーション用                                 |

## トラブルシューティング

### クラスタが起動しない場合

Docker の状態を確認：

```bash
docker ps
```

既存のクラスタを削除して再作成：

```bash
kind delete cluster --name my-cluster
```

```bash
kind create cluster --config kind-config.yaml
```
