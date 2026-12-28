## 設問1 パラメータシートとTerraform変数の対応表

| パラメータシートの項目 | Terraform変数 | 設定値 |
|---|---|---|
| AWSリージョン | region | ap-northeast-1 |
| プロジェクト名 | project | ec |
| 環境名 | env | prod |
| VPC CIDR | vpc_cidr | 10.1.0.0/16 |
| Public subnet A CIDR | subnets["public-a"].cidr | 10.1.1.0/24 |
| Public subnet C CIDR | subnets["public-c"].cidr | 10.1.11.0/24 |
| Private App subnet A CIDR | subnets["app-a"].cidr | 10.1.2.0/24 |
| Private App subnet C CIDR | subnets["app-c"].cidr | 10.1.12.0/24 |
| Private DB subnet A CIDR | subnets["db-a"].cidr | 10.1.3.0/24 |
| Private DB subnet C CIDR | subnets["db-c"].cidr | 10.1.13.0/24 |
| サブネットのAZ | subnets[キー].az | ap-northeast-1a／1c |
| サブネットの用途 | subnets[キー].tier | public／app／db |
| NAT Gateway作成有無 | enable_nat_gateway | true |
| NAT Gateway台数 | publicサブネットのAZ数から算出 | 2台 |
| S3 VPCエンドポイント作成有無 | enable_s3_endpoint | true |
| ALB受信ポート | alb_port | TCP 443 |
| アプリ受信ポート | app_port | TCP 8080 |
| DB受信ポート | db_port | TCP 3306 |
| 共通タグ Project | project | ec |
| 共通タグ Env | env | prod |

パラメータシートの値はterraform.tfvars.exampleに集約し、variables.tfで変数として定義した。

本番環境のmain.tfからnetworkモジュールおよびsecurityモジュールへ変数を渡すことで、リソース定義への環境固有値の直接記述を減らした。
これにより、パラメータシートとコードの整合性を確認しやすくし、将来の環境追加や設定変更にも対応できる構成とした。

なお、任意ハンズオンではenable_nat_gatewayをfalseに変更し、NAT GatewayおよびElastic IPを作成しない設定とする。

## 設問2 countとfor_eachの選択理由

サブネットの作成にはfor_eachを使用した。

countはリソースを数値インデックスで管理するため、リストの途中にあるサブネットを削除すると、後続のリソースのインデックスがずれる可能性がある。

その結果、削除対象ではないサブネットについても変更や再作成が発生する可能性がある。

一方、for_eachではpublic-a、app-a、db-aなどの一意なキーを使用してリソースを管理する。

そのため、app-aを削除しても、public-aやdb-aのリソースアドレスは変化しない。

削除対象以外のサブネットへの影響を抑え、意図しないリソースの再作成を防ぎやすくするため、for_eachを採用した。

なお、実際の削除時にはterraform planを実行し、関連するルートテーブルや他の依存リソースへの影響も確認する。

## 設問3 terraform.tfstateをGitにコミットしてはいけない理由

terraform.tfstateは、Terraformのコードと実際に構築されたAWSリソースの対応関係およびリソースの状態を管理するファイルである。

tfstateにはリソースID、設定情報、パスワードなどの機密情報が含まれる可能性がある。

Gitにコミットすると、リポジトリの公開やアクセス権限の設定ミスによって、機密情報が漏えいする危険性がある。また、ファイルを削除してもGitのコミット履歴に情報が残る可能性がある。

さらに、複数の担当者が個別にstateを更新すると、実際のAWS環境との不整合や意図しないリソース変更につながる可能性がある。

そのため、.gitignoreにterraform.tfstateおよび関連ファイルを指定し、Gitの管理対象から除外する。

本番環境では、S3などのリモートバックエンドを利用し、暗号化、アクセス権限の制限、バージョン管理およびstateのロックによって安全に管理する方針とする。





これにより、パラメータシートとコードの整合性を確認しやすくし、将来の環境追加や設定変更にも対応できる構成とした。

なお、任意ハンズオンではenable_nat_gatewayをfalseに変更し、NAT GatewayおよびElastic IPを作成しない設定とする。
