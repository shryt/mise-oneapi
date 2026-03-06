# oneapi mise backend plugin

Intel oneAPI を `mise backend plugin` として扱うためのカスタムプラグインです。

このプラグインは **1つの backend (`oneapi`) で複数ツール**を管理します。

- `oneapi:basekit`
- `oneapi:hpckit`

## サポート範囲

- OS: Windows, Linux
- アーキテクチャ: x86_64
- 配布元: Intel 公式オンライン配布のみ
- Darwin: 現時点では未対応（将来拡張しやすい実装に整理済み）

## インストール

```bash
mise plugin link --force oneapi .
```

リモート配布にした場合:

```bash
mise plugin add oneapi <REPOSITORY_URL>
```

## 使い方

### 利用可能バージョン確認

```bash
mise ls-remote oneapi:basekit
mise ls-remote oneapi:hpckit
```

### ツールインストール

```bash
mise install oneapi:basekit@2025.3.1
mise install oneapi:hpckit@2025.3.1
```

### 実行

```bash
mise exec oneapi:basekit@2025.3.1 -- icx --version
mise exec oneapi:hpckit@2025.3.1 -- ifx --version
```

### `.mise.toml` 例

```toml
[tools]
oneapi:basekit = "2025.3.1"
oneapi:hpckit = "2025.3.1"
```

## 環境変数

プラグインは実行時に以下を注入します。

- `ONEAPI_ROOT`
- `PATH`
- `CMAKE_PREFIX_PATH`
- `LIBRARY_PATH`
- `CPATH`
- `LD_LIBRARY_PATH` (Linux)

`hpckit` では `mpi` 系のパスも追加されます。

## 実装構成

- `metadata.lua`
- `hooks/backend_list_versions.lua`
- `hooks/backend_install.lua`
- `hooks/backend_exec_env.lua`
- `lib/intel_api.lua`
- `lib/oneapi_env.lua`
- `lib/version.lua`

## 既知の注意点

- Intel 側の配布ページ構造変更で URL 解決ロジックが影響を受ける可能性があります。
- インストーラーのサイレントオプションは Intel 公式仕様変更で見直しが必要になる場合があります。

## 開発

```bash
lua tests/version_test.lua
lua tests/metadata_test.lua
lua tests/intel_api_test.lua
lua tests/oneapi_env_test.lua
```

詳細は `DEVELOPMENT.md` を参照してください。
