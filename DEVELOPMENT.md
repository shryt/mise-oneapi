# Development Guide

## 目的

このリポジトリは `mise backend plugin` として Intel oneAPI を扱います。

- backend 名: `oneapi`
- ツール名: `basekit`, `hpckit`
- フック: `BackendListVersions`, `BackendInstall`, `BackendExecEnv`

## 構成

- `metadata.lua`
- `hooks/backend_list_versions.lua`
- `hooks/backend_install.lua`
- `hooks/backend_exec_env.lua`
- `lib/intel_api.lua`
- `lib/oneapi_env.lua`
- `lib/version.lua`
- `tests/*.lua`

## ローカル開発

```bash
mise plugin link --force oneapi .
mise ls-remote oneapi:basekit
mise install oneapi:basekit@2025.3.1
mise exec oneapi:basekit@2025.3.1 -- icx --version
```

## テスト

```bash
lua tests/version_test.lua
lua tests/metadata_test.lua
lua tests/intel_api_test.lua
lua tests/oneapi_env_test.lua
```

## バージョン更新手順

1. `lib/intel_api.lua` の `CATALOG` に新しいバージョンを追加
2. 必要に応じて URL 生成ロジックを調整
3. テスト実行
4. README の例を更新

## Darwin 対応の拡張ポイント

- `lib/intel_api.lua`
  - `normalize_os_type`
  - `get_artifact`
- `lib/oneapi_env.lua`
  - `build_env`
- `hooks/backend_install.lua`
  - `install_command`

現状は Darwin で `get_artifact()` が `nil` を返す仕様です。
