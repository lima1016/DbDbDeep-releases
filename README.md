<h1 align="center">
  <img src="DbDbDeep.svg" width="64" height="64" alt=""><br>
  DbDbDeep
</h1>

DbDbDeep is a desktop database client for PostgreSQL, MySQL, MariaDB, SQLite, MongoDB, OpenSearch, and Elasticsearch.

![DbDbDeep running a SQL query, filtering orders by city, charting order status, and showing the execution plan](dbdbdeep.gif)

- Organize connections by project and environment.
- Run queries, inspect execution plans, and compare timings.
- Filter results, create charts, and export data.

## Download

Run one command to install. Run it again to update.

**Windows x64** (PowerShell)

```powershell
irm https://raw.githubusercontent.com/lima1016/DbDbDeep-releases/main/install.ps1 | iex
```

**macOS, Apple Silicon** (Terminal)

```sh
curl -fsSL https://raw.githubusercontent.com/lima1016/DbDbDeep-releases/main/install.sh | sh
```

The command checks the download against the published [SHA-256 checksums](https://github.com/lima1016/DbDbDeep-releases/releases/latest/download/SHA256SUMS.txt) before installing. You can also download from the [latest release](https://github.com/lima1016/DbDbDeep-releases/releases/latest). The macOS app is not notarized by Apple, so macOS may block it the first time you open it from the DMG.
