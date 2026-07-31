#!/usr/bin/env python3
"""
arch-wiki — Architecture Map & Interactive Dashboard Generator
Framework-agnostic architecture documentation builder.

Usage:
  python build_html.py            # Generate from existing architecture.json
  python build_html.py --init     # Initialize default architecture.json + generate
  python build_html.py --sync     # Rescan (stub for custom scanners) + generate
"""

import argparse
import json
import os
import re
import sys
from datetime import date
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
JSON_PATH = SCRIPT_DIR / "architecture.json"
HTML_PATH = SCRIPT_DIR / "architecture.html"

DEFAULT_JSON = {
    "meta": {
        "title": "Architecture Dashboard",
        "subtitle": "Interactive System Map & Module Registry",
        "version": "1.0.0",
        "generatedAt": str(date.today()),
        "techStack": [],
    },
    "workspaces": [],
    "infrastructure": [],
    "dockerDiagram": {"description": "", "nodes": [], "edges": []},
    "systemArchitectureDiagram": {"description": "", "subgraphs": [], "edges": []},
    "swaggerSchemas": {
        "matchStatus": "Not Applicable (Mobile App)",
        "openapi": "3.0.0",
        "servedAt": "N/A",
        "securityScheme": "N/A",
        "servers": [],
        "schemas": [],
    },
    "modules": [],
    "permissions": {"catalog": [], "details": []},
    "sqlQueries": [],
    "coreLayer": {
        "description": "Cross-cutting services, utilities, widgets, and shared abstractions.",
        "services": [],
        "utils": [],
        "widgets": [],
    },
    "requestPipeline": {
        "description": "Feature-level Clean Architecture request pipeline (Cubit -> UseCase -> Repository -> DataSource).",
        "layers": [
            {"id": "presentation", "label": "Presentation Layer (Cubit)", "color": "#6366f1"},
            {"id": "domain", "label": "Domain Layer (UseCases + Repositories)", "color": "#10b981"},
            {"id": "data", "label": "Data Layer (DataSources + Models)", "color": "#f59e0b"},
            {"id": "core", "label": "Core Services (Database, Notifications, DI)", "color": "#ef4444"},
        ],
        "flow": [],
    },
}


def _sanitize_id(text: str) -> str:
    return re.sub(r"[^a-zA-Z0-9_-]", "_", text or "")


def _load_json(path: Path) -> dict:
    if not path.exists():
        return json.loads(json.dumps(DEFAULT_JSON))
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def _save_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)


# ---------------------------------------------------------------------------
# HTML rendering helpers
# ---------------------------------------------------------------------------

def _render_mermaid_diagram(title: str, diagram_code: str, note: str = "") -> str:
    return f"""
    <div class="card diagram-card">
      <div class="card-header">
        <h3>{title}</h3>
        {f'<p class="muted">{note}</p>' if note else ''}
      </div>
      <div class="mermaid-wrap">
        <pre class="mermaid">
{diagram_code}
        </pre>
      </div>
    </div>
    """


def _render_badges(items, cls="badge"):
    return " ".join(f'<span class="{cls}">{_escape_html(x)}</span>' for x in items)


def _escape_html(s: str) -> str:
    return (str(s)
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace('"', "&quot;")
            .replace("'", "&#39;"))


def _render_meta_header(meta: dict) -> str:
    title = meta.get("title", "Architecture Dashboard")
    subtitle = meta.get("subtitle", "")
    version = meta.get("version", "1.0.0")
    generated_at = meta.get("generatedAt", str(date.today()))
    tech_stack = meta.get("techStack", [])
    badges = []
    if version:
        badges.append(f'<span class="badge badge-version">v{_escape_html(version)}</span>')
    if generated_at:
        badges.append(f'<span class="badge badge-date">{_escape_html(generated_at)}</span>')
    for tech in tech_stack:
        badges.append(f'<span class="badge badge-tech">{_escape_html(tech)}</span>')
    return f"""
    <header class="top-header">
      <div class="brand">
        <div class="logo-mark">🗺️</div>
        <div>
          <h1>{_escape_html(title)}</h1>
          <p class="subtitle">{_escape_html(subtitle)}</p>
        </div>
      </div>
      <div class="badges-row">{"".join(badges)}</div>
    </header>
    """


def _render_sidebar() -> str:
    sections = [
        ("overview", "Overview", "📋"),
        ("modules", "API Modules", "📦"),
        ("system-arch", "System Architecture", "🏗️"),
        ("docker-topology", "Docker Topology", "🐳"),
        ("swagger", "Swagger & OpenAPI", "🔌"),
        ("permissions", "Permissions", "🔐"),
        ("sql-queries", "SQL Queries", "🗄️"),
        ("infrastructure", "Infrastructure", "⚙️"),
        ("core-layer", "Core Layer", "🧱"),
        ("request-pipeline", "Request Pipeline", "🔀"),
    ]
    items = []
    for sid, label, icon in sections:
        items.append(
            f'<button class="nav-btn" data-section="{sid}" onclick="switchSection(\'{sid}\')">'
            f'<span class="nav-icon">{icon}</span> {label}</button>'
        )
    return f"""
    <aside class="sidebar">
      <div class="sidebar-title">NAVIGATION</div>
      <nav class="sidebar-nav">
        {"".join(items)}
      </nav>
    </aside>
    """


# ---- Overview -------------------------------------------------------------

def _render_overview(data: dict) -> str:
    workspaces = data.get("workspaces", [])
    infra = data.get("infrastructure", [])
    modules = data.get("modules", [])
    permissions = data.get("permissions", {}).get("catalog", [])
    queries = data.get("sqlQueries", [])

    stat_cards = [
        ("Workspaces", len(workspaces), "💼", "#6366f1"),
        ("Modules", len(modules), "📦", "#10b981"),
        ("Services", len(infra), "⚙️", "#f59e0b"),
        ("Permissions", len(permissions), "🔐", "#ef4444"),
        ("Queries", len(queries), "🗄️", "#8b5cf6"),
    ]

    stats_html = ""
    for label, count, icon, color in stat_cards:
        stats_html += f"""
        <div class="stat-card" style="border-left:4px solid {color}">
          <div class="stat-icon">{icon}</div>
          <div>
            <div class="stat-count">{count}</div>
            <div class="stat-label">{label}</div>
          </div>
        </div>
        """

    ws_rows = ""
    for ws in workspaces:
        ws_rows += f"""
        <tr>
          <td><strong>{_escape_html(ws.get("name",""))}</strong></td>
          <td><span class="chip">{_escape_html(ws.get("type",""))}</span></td>
          <td>{_escape_html(ws.get("description",""))}</td>
          <td>{ws.get("port","—")}</td>
          <td><code>{_escape_html(ws.get("entrypoint",""))}</code></td>
        </tr>
        """

    return f"""
    <section id="section-overview" class="section active">
      <h2 class="section-title">Overview</h2>
      <p class="section-desc">High-level summary of the project architecture, registered modules, and infrastructure.</p>
      <div class="stats-grid">{stats_html}</div>

      <div class="card">
        <div class="card-header"><h3>Workspaces</h3></div>
        <div class="table-wrap">
          <table class="data-table">
            <thead>
              <tr><th>Workspace</th><th>Type</th><th>Description</th><th>Port</th><th>Entrypoint</th></tr>
            </thead>
            <tbody>{ws_rows if ws_rows else '<tr><td colspan="5" class="empty-row">No workspaces configured</td></tr>'}</tbody>
          </table>
        </div>
      </div>
    </section>
    """


# ---- Modules --------------------------------------------------------------

def _render_modules(data: dict) -> str:
    modules = data.get("modules", [])
    module_cards = ""
    for m in modules:
        mid = _sanitize_id(m.get("id", ""))
        name = m.get("name", "Unnamed")
        base_path = m.get("basePath", "")
        desc = m.get("description", "")
        color = m.get("color", "#6366f1")
        icon = m.get("icon", "📦")
        files = m.get("files", [])
        perms = m.get("permissions", [])
        endpoints = m.get("endpoints", [])

        ep_rows = ""
        for ep in endpoints:
            method = ep.get("method", "GET")
            method_color = {
                "GET": "#10b981", "POST": "#3b82f6", "PUT": "#f59e0b",
                "PATCH": "#8b5cf6", "DELETE": "#ef4444",
            }.get(method.upper(), "#64748b")
            auth = "🔒" if ep.get("auth") else "🔓"
            perm = ep.get("permission")
            ep_rows += f"""
            <tr>
              <td><span class="method-pill" style="background:{method_color}">{_escape_html(method)}</span></td>
              <td><code>{_escape_html(ep.get("path",""))}</code></td>
              <td>{auth}</td>
              <td>{f'<span class="chip chip-perm">{_escape_html(perm)}</span>' if perm else '<span class="muted">—</span>'}</td>
              <td>{_escape_html(ep.get("description",""))}</td>
            </tr>
            """

        module_cards += f"""
        <div class="card module-card" id="module-{mid}">
          <div class="module-head" style="background: linear-gradient(135deg, {color}22, {color}0a); border-left: 5px solid {color}">
            <div class="module-head-inner">
              <div class="module-icon" style="background:{color}">{icon}</div>
              <div>
                <h3>{_escape_html(name)}</h3>
                <p class="muted">{_escape_html(desc)}</p>
              </div>
            </div>
            {f'<span class="base-path">{_escape_html(base_path)}</span>' if base_path else ''}
          </div>

          {f'<div class="module-files"><strong>Files:</strong> {" ".join(f"<code>{_escape_html(f)}</code>" for f in files)}</div>' if files else ''}

          {f'<div class="module-perms"><strong>Permissions:</strong> {" ".join(f"<span class=\\'chip chip-perm\\'>{_escape_html(p)}</span>" for p in perms)}</div>' if perms else ''}

          {f'''
          <div class="table-wrap mt-sm">
            <table class="data-table">
              <thead>
                <tr><th>Method</th><th>Path</th><th>Auth</th><th>Permission</th><th>Description</th></tr>
              </thead>
              <tbody>{ep_rows if ep_rows else '<tr><td colspan="5" class="empty-row">No endpoints</td></tr>'}</tbody>
            </table>
          </div>
          ''' if endpoints else ''}
        </div>
        """

    return f"""
    <section id="section-modules" class="section">
      <h2 class="section-title">Feature Modules</h2>
      <p class="section-desc">All feature modules organized by Clean Architecture layers (Presentation → Domain → Data).</p>
      <div class="modules-grid">{module_cards if module_cards else '<div class="card"><div class="card-body empty-row">No modules registered.</div></div>'}</div>
    </section>
    """


# ---- System Architecture --------------------------------------------------

def _render_system_architecture(data: dict) -> str:
    sad = data.get("systemArchitectureDiagram", {}) or {}
    subgraphs = sad.get("subgraphs", [])
    edges = sad.get("edges", [])

    mermaid_lines = ["graph TD"]
    style_defs = []

    node_type_colors = {
        "app": "#6366f1",
        "frontend": "#6366f1",
        "backend": "#10b981",
        "database": "#ef4444",
        "cache": "#f59e0b",
        "queue": "#8b5cf6",
        "proxy": "#0ea5e9",
        "monitoring": "#ec4899",
        "logging": "#14b8a6",
        "uptime": "#a855f7",
        "package": "#64748b",
    }

    for sg in subgraphs:
        sid = _sanitize_id(sg.get("id", ""))
        label = _escape_html(sg.get("label", "Layer"))
        mermaid_lines.append(f'  subgraph {sid}["{label}"]')
        for node in sg.get("nodes", []):
            nid = _sanitize_id(node.get("id", ""))
            nlabel = _escape_html(node.get("label", nid))
            ntype = node.get("type", "")
            mermaid_lines.append(f'    {nid}["{nlabel}"]')
            color = node_type_colors.get(ntype, "#64748b")
            style_defs.append(f'    style {nid} fill:{color}22,stroke:{color},stroke-width:2px,color:#1e293b')
        mermaid_lines.append("  end")

    for edge in edges:
        frm = _sanitize_id(edge.get("from", ""))
        to = _sanitize_id(edge.get("to", ""))
        lbl = _escape_html(edge.get("label", ""))
        if lbl:
            mermaid_lines.append(f'  {frm} -->|{lbl}| {to}')
        else:
            mermaid_lines.append(f'  {frm} --> {to}')

    mermaid_lines.extend(style_defs)
    mermaid_code = "\n".join(mermaid_lines)

    return f"""
    <section id="section-system-arch" class="section">
      <h2 class="section-title">System Architecture</h2>
      <p class="section-desc">{_escape_html(sad.get("description","High-level software component and system design diagram."))}</p>
      {_render_mermaid_diagram("Component Diagram", mermaid_code)}
    </section>
    """


# ---- Docker Topology ------------------------------------------------------

def _render_docker_topology(data: dict) -> str:
    dd = data.get("dockerDiagram", {}) or {}
    nodes = dd.get("nodes", [])
    edges = dd.get("edges", [])

    if not nodes:
        return f"""
        <section id="section-docker-topology" class="section">
          <h2 class="section-title">Docker Topology</h2>
          <div class="card placeholder-card">
            <div class="placeholder-icon">🐳</div>
            <h3>No Docker Services Configured</h3>
            <p class="muted">This is a native mobile app without a containerized backend. Local persistence uses Hive NoSQL on-device storage.</p>
          </div>
        </section>
        """

    mermaid_lines = ["graph TD"]
    style_defs = []

    node_type_colors = {
        "app": "#6366f1", "database": "#ef4444", "cache": "#f59e0b",
        "queue": "#8b5cf6", "proxy": "#0ea5e9", "monitoring": "#ec4899",
        "logging": "#14b8a6", "uptime": "#a855f7",
    }

    for node in nodes:
        nid = _sanitize_id(node.get("id", ""))
        label = _escape_html(node.get("label", nid))
        port = node.get("port")
        if port:
            label += f"<br/><small>:{port}</small>"
        ntype = node.get("type", "")
        color = node_type_colors.get(ntype, "#64748b")
        mermaid_lines.append(f'  {nid}["{label}"]')
        style_defs.append(f'  style {nid} fill:{color}22,stroke:{color},stroke-width:2px')

    for edge in edges:
        frm = _sanitize_id(edge.get("from", ""))
        to = _sanitize_id(edge.get("to", ""))
        lbl = _escape_html(edge.get("label", ""))
        if lbl:
            mermaid_lines.append(f'  {frm} -->|{lbl}| {to}')
        else:
            mermaid_lines.append(f'  {frm} --> {to}')

    mermaid_lines.extend(style_defs)
    mermaid_code = "\n".join(mermaid_lines)

    return f"""
    <section id="section-docker-topology" class="section">
      <h2 class="section-title">Docker Topology</h2>
      <p class="section-desc">{_escape_html(dd.get("description","Container topology extracted from docker-compose.yml."))}</p>
      {_render_mermaid_diagram("Container Topology", mermaid_code)}
    </section>
    """


# ---- Swagger / OpenAPI ----------------------------------------------------

def _render_swagger(data: dict) -> str:
    sw = data.get("swaggerSchemas", {}) or {}
    modules = data.get("modules", [])

    match_status = sw.get("matchStatus", "Unknown")
    openapi_ver = sw.get("openapi", "3.0.0")
    served_at = sw.get("servedAt", "N/A")
    security = sw.get("securityScheme", "N/A")
    servers = sw.get("servers", [])
    schemas = sw.get("schemas", [])

    # Build a synthetic OpenAPI spec from modules
    paths_spec = {}
    for m in modules:
        base = m.get("basePath", "")
        for ep in m.get("endpoints", []):
            method = ep.get("method", "get").lower()
            full_path = f"{base}{ep.get('path','')}".rstrip("/") or "/"
            if full_path not in paths_spec:
                paths_spec[full_path] = {}
            paths_spec[full_path][method] = {
                "summary": ep.get("description", ""),
                "operationId": f"{method}_{_sanitize_id(full_path)}",
                "security": [{"bearerAuth": []}] if ep.get("auth") else [],
                "parameters": [],
                "responses": {"200": {"description": "Successful operation"}},
            }

    openapi_json_obj = {
        "openapi": openapi_ver,
        "info": {
            "title": data.get("meta", {}).get("title", "API"),
            "version": data.get("meta", {}).get("version", "1.0.0"),
            "description": data.get("meta", {}).get("subtitle", ""),
        },
        "servers": servers,
        "paths": paths_spec,
        "components": {
            "schemas": {s["name"]: {"description": s.get("description", "")} for s in schemas},
        },
    }

    openapi_json_str = json.dumps(openapi_json_obj, indent=2, ensure_ascii=False)

    # cURL catalog
    curl_cards = ""
    for m in modules:
        base = m.get("basePath", "")
        for ep in m.get("endpoints", []):
            method = ep.get("method", "GET")
            path = f"{base}{ep.get('path','')}"
            server = (servers[0].get("url", "http://localhost") if servers else "http://localhost")
            url = f"{server.rstrip('/')}{path}"
            auth_h = " -H 'Authorization: Bearer <TOKEN>'" if ep.get("auth") else ""
            curl = f"curl -X {method} '{url}'{auth_h}"
            curl_id = _sanitize_id(f"curl-{method}-{path}")
            curl_cards += f"""
            <div class="curl-card">
              <div class="curl-head">
                <span class="method-pill method-{method.lower()}">{method}</span>
                <code>{_escape_html(path)}</code>
                <button class="copy-btn" onclick="copyText('{curl_id}')">Copy</button>
              </div>
              <pre id="{curl_id}"><code>{_escape_html(curl)}</code></pre>
              <p class="curl-desc">{_escape_html(ep.get("description",""))}</p>
            </div>
            """

    schemas_list = ""
    for s in schemas:
        schemas_list += f"""
        <tr>
          <td><strong>{_escape_html(s.get("name",""))}</strong></td>
          <td>{_escape_html(s.get("description",""))}</td>
        </tr>
        """

    return f"""
    <section id="section-swagger" class="section">
      <h2 class="section-title">Swagger & OpenAPI</h2>
      <p class="section-desc">
        <span class="chip chip-info">Status: {_escape_html(match_status)}</span>
        OpenAPI {_escape_html(openapi_ver)} • Docs at <code>{_escape_html(served_at)}</code> • Security: <code>{_escape_html(security)}</code>
      </p>

      {f'''
      <div class="card">
        <div class="card-header"><h3>Servers</h3></div>
        <div class="table-wrap">
          <table class="data-table">
            <thead><tr><th>URL</th><th>Description</th></tr></thead>
            <tbody>
              {"".join(f'<tr><td><code>{_escape_html(s.get("url",""))}</code></td><td>{_escape_html(s.get("description",""))}</td></tr>' for s in servers)}
            </tbody>
          </table>
        </div>
      </div>
      ''' if servers else ''}

      <div class="card">
        <div class="card-header">
          <h3>Interactive Swagger UI</h3>
        </div>
        <div id="swagger-ui" style="padding:1rem"></div>
      </div>

      <div class="card">
        <div class="card-header"><h3>API Catalog & cURL Snippets</h3></div>
        <div class="curl-grid">
          {curl_cards if curl_cards else '<p class="empty-row">No API endpoints registered (native mobile app).</p>'}
        </div>
      </div>

      <div class="card">
        <div class="card-header">
          <h3>OpenAPI 3.0 JSON Spec</h3>
          <button class="copy-btn" onclick="copyText('openapi-json-spec')">Copy Spec</button>
        </div>
        <pre id="openapi-json-spec" class="json-spec"><code>{_escape_html(openapi_json_str)}</code></pre>
      </div>

      {f'''
      <div class="card">
        <div class="card-header"><h3>Schemas</h3></div>
        <div class="table-wrap">
          <table class="data-table">
            <thead><tr><th>Schema Name</th><th>Description</th></tr></thead>
            <tbody>{schemas_list if schemas_list else '<tr><td colspan="2" class="empty-row">No schemas defined</td></tr>'}</tbody>
          </table>
        </div>
      </div>
      ''' if schemas else ''}
    </section>
    """


# ---- Permissions ----------------------------------------------------------

def _render_permissions(data: dict) -> str:
    perm = data.get("permissions", {}) or {}
    catalog = perm.get("catalog", [])
    details = perm.get("details", [])

    det_rows = ""
    for d in details:
        eps = d.get("endpoints", [])
        ep_html = "<br/>".join(
            f'<span class="method-pill method-{e.get("method","get").lower()}">{e.get("method","")}</span> '
            f'<code>{_escape_html(e.get("path",""))}</code>'
            for e in eps
        )
        pages = d.get("adminPages", [])
        pages_html = ", ".join(f'<span class="chip">{_escape_html(p)}</span>' for p in pages)
        det_rows += f"""
        <tr>
          <td><code>{_escape_html(d.get("slug",""))}</code></td>
          <td>{_escape_html(d.get("module",""))}</td>
          <td><span class="chip chip-action">{_escape_html(d.get("action",""))}</span></td>
          <td>{ep_html or '<span class="muted">—</span>'}</td>
          <td>{pages_html or '<span class="muted">—</span>'}</td>
        </tr>
        """

    catalog_chips = " ".join(
        f'<span class="chip chip-perm">{_escape_html(c)}</span>' for c in catalog
    )

    return f"""
    <section id="section-permissions" class="section">
      <h2 class="section-title">Permissions (RBAC)</h2>
      <p class="section-desc">{_escape_html(perm.get("description","Permission catalog and endpoint / page mappings."))}</p>

      <div class="card">
        <div class="card-header"><h3>Catalog ({len(catalog)} permissions)</h3></div>
        <div class="chips-wrap">{catalog_chips if catalog_chips else '<p class="muted empty-row">No permissions defined (local mobile app).</p>'}</div>
      </div>

      <div class="card">
        <div class="card-header"><h3>Permission Details & Mappings</h3></div>
        <div class="table-wrap">
          <table class="data-table">
            <thead>
              <tr><th>Slug</th><th>Module</th><th>Action</th><th>Endpoints</th><th>Admin Pages</th></tr>
            </thead>
            <tbody>{det_rows if det_rows else '<tr><td colspan="5" class="empty-row">No permission mappings defined.</td></tr>'}</tbody>
          </table>
        </div>
      </div>
    </section>
    """


# ---- SQL Queries ----------------------------------------------------------

def _render_sql_queries(data: dict) -> str:
    queries = data.get("sqlQueries", [])
    q_cards = ""
    for q in queries:
        mid = _sanitize_id(q.get("id", ""))
        tables = q.get("tables", [])
        endpoints = q.get("endpoints", [])
        ep_html = "<br/>".join(
            f'<span class="method-pill method-{e.get("method","get").lower()}">{e.get("method","")}</span> '
            f'<code>{_escape_html(e.get("path",""))}</code>'
            for e in endpoints
        )
        sql_id = f"sql-{mid}"
        sql_text = q.get("sql", "")
        q_cards += f"""
        <div class="card sql-card" id="sql-{mid}">
          <div class="sql-head">
            <div>
              <h4>📝 {_escape_html(q.get("label",""))}</h4>
              <p class="muted">Module: <strong>{_escape_html(q.get("module",""))}</strong></p>
            </div>
            <button class="copy-btn" onclick="copyText('{sql_id}')">Copy SQL</button>
          </div>
          <div class="sql-meta">
            <div><strong>File:</strong> <code>{_escape_html(q.get("file",""))}</code></div>
            <div><strong>Function:</strong> <code>{_escape_html(q.get("function",""))}</code></div>
            <div><strong>Tables:</strong> {" ".join(f'<span class="chip">{_escape_html(t)}</span>' for t in tables)}</div>
            <div><strong>Endpoints:</strong> {ep_html if ep_html else '<span class="muted">—</span>'}</div>
          </div>
          <p class="sql-purpose">{_escape_html(q.get("purpose",""))}</p>
          <pre id="{sql_id}" class="sql-pre"><code class="language-sql">{_escape_html(sql_text)}</code></pre>
        </div>
        """

    return f"""
    <section id="section-sql-queries" class="section">
      <h2 class="section-title">SQL Queries / Storage Operations</h2>
      <p class="section-desc">Catalog of data-access operations mapped to repository methods and consumers. For this mobile project, Hive NoSQL box operations are documented in place of SQL.</p>
      <div>{q_cards if q_cards else '<div class="card placeholder-card"><div class="placeholder-icon">🗄️</div><h3>No Persistence Queries Registered</h3><p class="muted">No storage operations have been catalogued yet. Add entries to <code>sqlQueries</code> in architecture.json.</p></div>'}</div>
    </section>
    """


# ---- Infrastructure -------------------------------------------------------

def _render_infrastructure(data: dict) -> str:
    infra = data.get("infrastructure", [])
    type_colors_map = {
        "database": "#ef4444", "cache": "#f59e0b", "queue": "#8b5cf6",
        "proxy": "#0ea5e9", "monitoring": "#ec4899", "logging": "#14b8a6",
        "uptime": "#a855f7", "service": "#64748b",
    }
    type_icons_map = {
        "database": "🗄️", "cache": "⚡", "queue": "📬", "proxy": "🌐",
        "monitoring": "📊", "logging": "📝", "uptime": "⏱️", "service": "⚙️",
    }
    cards = ""
    for svc in infra:
        stype = svc.get("type", "service")
        color = type_colors_map.get(stype, "#64748b")
        icon = type_icons_map.get(stype, "⚙️")
        feats = svc.get("features", [])
        port_chip = ""
        if svc.get("port"):
            port_chip = f'<span class="chip">: {svc.get("port")}</span>'
        image_chip = ""
        if svc.get("image"):
            image_chip = f'<span class="chip">image: {_escape_html(svc.get("image",""))}</span>'
        feat_html = ""
        if feats:
            feat_items = "".join(f"<li>{_escape_html(f)}</li>" for f in feats)
            feat_html = f'<ul class="feat-list">{feat_items}</ul>'
        cards += f"""
        <div class="card infra-card">
          <div class="infra-head" style="border-left:5px solid {color}">
            <div class="infra-icon" style="background:{color}22;color:{color}">
              {icon}
            </div>
            <div class="infra-meta">
              <h4>{_escape_html(svc.get("name",""))}</h4>
              <p class="muted">{_escape_html(svc.get("description",""))}</p>
              <div class="infra-tags">
                <span class="chip">{_escape_html(stype)}</span>
                {port_chip}
                {image_chip}
              </div>
            </div>
          </div>
          {feat_html}
        </div>
        """
    return f"""
    <section id="section-infrastructure" class="section">
      <h2 class="section-title">Infrastructure & Dependencies</h2>
      <p class="section-desc">External services, SDKs, and runtime dependencies used by the application.</p>
      <div class="infra-grid">{cards if cards else '<div class="card placeholder-card"><div class="placeholder-icon">⚙️</div><h3>No Infrastructure Entries</h3><p class="muted">Add entries to the <code>infrastructure</code> array to document external services and on-device databases.</p></div>'}</div>
    </section>
    """


# ---- Core Layer -----------------------------------------------------------

def _render_core_layer(data: dict) -> str:
    cl = data.get("coreLayer", {}) or {}
    services = cl.get("services", [])
    utils = cl.get("utils", [])
    widgets = cl.get("widgets", [])

    def _card(title, items, icon):
        rows = ""
        for it in items:
            nm = it.get("name", "")
            file = it.get("file", "")
            desc = it.get("description", "")
            rows += f"""
            <tr>
              <td><strong>{_escape_html(nm)}</strong></td>
              <td><code>{_escape_html(file)}</code></td>
              <td>{_escape_html(desc)}</td>
            </tr>
            """
        return f"""
        <div class="card">
          <div class="card-header"><h3>{icon} {title}</h3></div>
          <div class="table-wrap">
            <table class="data-table">
              <thead><tr><th>Name</th><th>File</th><th>Description</th></tr></thead>
              <tbody>{rows if rows else '<tr><td colspan="3" class="empty-row">None registered</td></tr>'}</tbody>
            </table>
          </div>
        </div>
        """

    return f"""
    <section id="section-core-layer" class="section">
      <h2 class="section-title">Core Layer</h2>
      <p class="section-desc">{_escape_html(cl.get("description",""))}</p>
      {_card("Services", services, "🛠️")}
      {_card("Utilities", utils, "🧰")}
      {_card("Widgets", widgets, "🎨")}
    </section>
    """


# ---- Request Pipeline -----------------------------------------------------

def _render_request_pipeline(data: dict) -> str:
    rp = data.get("requestPipeline", {}) or {}
    layers = rp.get("layers", [])
    flow = rp.get("flow", [])

    mermaid_lines = ["flowchart LR"]
    color_map = {}
    for idx, layer in enumerate(layers):
        lid = _sanitize_id(layer.get("id", f"l{idx}"))
        label = _escape_html(layer.get("label", lid))
        color = layer.get("color", "#6366f1")
        color_map[lid] = color
        mermaid_lines.append(f'  {lid}["{label}"]')

    for idx, layer in enumerate(layers[:-1]):
        from_id = _sanitize_id(layer.get("id", f"l{idx}"))
        to_id = _sanitize_id(layers[idx + 1].get("id", f"l{idx+1}"))
        mermaid_lines.append(f'  {from_id} --> {to_id}')

    for lid, color in color_map.items():
        mermaid_lines.append(f'  style {lid} fill:{color}22,stroke:{color},stroke-width:2px')

    mermaid_code = "\n".join(mermaid_lines)

    flow_rows = ""
    for step in flow:
        feature = step.get("feature", "")
        trigger = step.get("trigger", "")
        layers_flow = " → ".join(
            f'<span class="chip chip-layer" style="background:{color_map.get(_sanitize_id(l.get("id","")),"#6366f1")}22;border:1px solid {color_map.get(_sanitize_id(l.get("id","")),"#6366f1")}">{_escape_html(l.get("label",l.get("id","")))}</span>'
            for l in step.get("layers", [])
        )
        flow_rows += f"""
        <tr>
          <td><strong>{_escape_html(feature)}</strong></td>
          <td>{_escape_html(trigger)}</td>
          <td>{layers_flow}</td>
        </tr>
        """

    return f"""
    <section id="section-request-pipeline" class="section">
      <h2 class="section-title">Request Pipeline / Feature Flow</h2>
      <p class="section-desc">{_escape_html(rp.get("description",""))}</p>
      {_render_mermaid_diagram("Clean Architecture Flow", mermaid_code)}
      <div class="card">
        <div class="card-header"><h3>Feature Execution Paths</h3></div>
        <div class="table-wrap">
          <table class="data-table">
            <thead><tr><th>Feature</th><th>Trigger</th><th>Layers Traversed</th></tr></thead>
            <tbody>{flow_rows if flow_rows else '<tr><td colspan="3" class="empty-row">No feature flows defined.</td></tr>'}</tbody>
          </table>
        </div>
      </div>
    </section>
    """


# ---- Assemble full HTML ---------------------------------------------------

def _build_html(data: dict) -> str:
    meta = data.get("meta", {})

    head = _render_meta_header(meta)
    sidebar = _render_sidebar()

    sections = "".join([
        _render_overview(data),
        _render_modules(data),
        _render_system_architecture(data),
        _render_docker_topology(data),
        _render_swagger(data),
        _render_permissions(data),
        _render_sql_queries(data),
        _render_infrastructure(data),
        _render_core_layer(data),
        _render_request_pipeline(data),
    ])

    swagger_init_script = ""
    sw = data.get("swaggerSchemas", {}) or {}
    servers = sw.get("servers", [])
    if servers:
        swagger_init_script = f"""
        (function() {{
          if (window.SwaggerUIBundle) {{
            try {{
              const spec = {json.dumps({
                "openapi": sw.get("openapi","3.0.0"),
                "info": {"title": meta.get("title","API"), "version": meta.get("version","1.0.0"), "description": meta.get("subtitle","")},
                "servers": servers,
                "paths": {},
                "components": {"schemas": {s["name"]: {"description": s.get("description","")} for s in sw.get("schemas",[])}},
              }, ensure_ascii=False)};
              const modules = {json.dumps(data.get("modules", []), ensure_ascii=False)};
              modules.forEach(m => {{
                const base = m.basePath || '';
                (m.endpoints || []).forEach(ep => {{
                  const method = (ep.method || 'get').toLowerCase();
                  const fullPath = (base + (ep.path || '')).replace(/\\/$/, '') || '/';
                  if (!spec.paths[fullPath]) spec.paths[fullPath] = {{}};
                  spec.paths[fullPath][method] = {{
                    summary: ep.description || '',
                    operationId: method + '_' + fullPath.replace(/[^a-zA-Z0-9]/g, '_'),
                    responses: {{ '200': {{ description: 'Success' }} }}
                  }};
                }});
              }});
              SwaggerUIBundle({{
                spec: spec,
                dom_id: '#swagger-ui',
                deepLinking: true,
                presets: [SwaggerUIBundle.presets.apis],
                layout: 'BaseLayout',
                defaultModelsExpandDepth: 0
              }});
            }} catch(e) {{
              const node = document.getElementById('swagger-ui');
              if (node) node.innerHTML = '<p class=\\'muted\\'>Swagger UI could not initialize: ' + e.message + '</p>';
            }}
          }} else {{
            const node = document.getElementById('swagger-ui');
            if (node) node.innerHTML = '<p class=\\'muted\\'>Swagger UI not available offline. Use the cURL catalog and OpenAPI spec above.</p>';
          }}
        }})();
        """

    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>{_escape_html(meta.get("title","Architecture Dashboard"))}</title>
  <script src="https://cdn.jsdelivr.net/npm/mermaid@10/dist/mermaid.min.js"></script>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/swagger-ui-dist@5/swagger-ui.css" />
  <script src="https://cdn.jsdelivr.net/npm/swagger-ui-dist@5/swagger-ui-bundle.js"></script>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/highlight.js@11/styles/github-dark.min.css" />
  <script src="https://cdn.jsdelivr.net/npm/highlight.js@11/lib/highlight.min.js"></script>
  <style>
    :root {{
      --bg: #0f172a;
      --bg-2: #1e293b;
      --bg-3: #334155;
      --text: #e2e8f0;
      --muted: #94a3b8;
      --border: #334155;
      --accent: #6366f1;
      --accent-2: #10b981;
      --warn: #f59e0b;
      --danger: #ef4444;
      --card: #1e293b;
      --sidebar: #0b1120;
    }}
    * {{ box-sizing: border-box; margin: 0; padding: 0; }}
    body {{
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
      background: var(--bg); color: var(--text); line-height: 1.5;
      font-size: 14px;
    }}
    .app {{ display: flex; min-height: 100vh; }}
    /* Header */
    .top-header {{
      display: flex; justify-content: space-between; align-items: center;
      padding: 1.25rem 2rem; background: linear-gradient(135deg, #1e1b4b, #0f172a);
      border-bottom: 1px solid var(--border);
      position: sticky; top: 0; z-index: 100;
    }}
    .brand {{ display: flex; align-items: center; gap: 1rem; }}
    .logo-mark {{
      width: 48px; height: 48px; border-radius: 12px;
      background: linear-gradient(135deg, var(--accent), #8b5cf6);
      display: grid; place-items: center; font-size: 24px;
      box-shadow: 0 4px 14px rgba(99,102,241,.4);
    }}
    .brand h1 {{ font-size: 1.35rem; letter-spacing: -0.02em; }}
    .subtitle {{ color: var(--muted); font-size: 0.875rem; }}
    .badges-row {{ display: flex; flex-wrap: wrap; gap: 0.5rem; }}
    .badge {{
      display: inline-flex; align-items: center; padding: 0.35rem 0.75rem;
      border-radius: 999px; font-size: 0.75rem; font-weight: 600;
      background: rgba(255,255,255,.05); border: 1px solid var(--border);
    }}
    .badge-version {{ background: linear-gradient(135deg, #6366f133, #6366f111); border-color: #6366f188; color: #a5b4fc; }}
    .badge-date {{ background: #10b98122; border-color: #10b98166; color: #6ee7b7; }}
    .badge-tech {{ background: #f59e0b22; border-color: #f59e0b66; color: #fcd34d; }}

    /* Sidebar */
    .sidebar {{
      width: 260px; background: var(--sidebar);
      border-right: 1px solid var(--border);
      padding: 1.5rem 0; flex-shrink: 0;
      position: sticky; top: 82px; height: calc(100vh - 82px);
      overflow-y: auto;
    }}
    .sidebar-title {{
      padding: 0 1.5rem 0.75rem; font-size: 0.7rem; letter-spacing: 0.12em;
      color: var(--muted); font-weight: 700; text-transform: uppercase;
    }}
    .sidebar-nav {{ display: flex; flex-direction: column; gap: 0.25rem; padding: 0 0.75rem; }}
    .nav-btn {{
      display: flex; align-items: center; gap: 0.75rem;
      padding: 0.65rem 0.85rem; border: 1px solid transparent;
      background: transparent; color: var(--text); border-radius: 8px;
      cursor: pointer; text-align: left; font-size: 0.9rem;
      transition: all 0.15s ease;
    }}
    .nav-btn:hover {{ background: var(--bg-2); }}
    .nav-btn.active {{
      background: linear-gradient(135deg, var(--accent)33, var(--accent)11);
      border-color: var(--accent)66; color: #c7d2fe;
    }}
    .nav-icon {{ font-size: 1.1rem; }}

    /* Main */
    .main {{ flex: 1; padding: 2rem 2.5rem 4rem; overflow-x: hidden; max-width: 1400px; }}
    .section {{ display: none; animation: fade 0.3s ease; }}
    .section.active {{ display: block; }}
    @keyframes fade {{ from {{ opacity:0; transform: translateY(6px); }} to {{ opacity:1; transform: none; }} }}
    .section-title {{
      font-size: 1.75rem; margin-bottom: 0.5rem; letter-spacing: -0.02em;
    }}
    .section-desc {{ color: var(--muted); margin-bottom: 1.5rem; }}

    /* Cards */
    .card {{
      background: var(--card); border: 1px solid var(--border);
      border-radius: 12px; margin-bottom: 1.5rem; overflow: hidden;
    }}
    .card-header {{
      padding: 1rem 1.25rem; border-bottom: 1px solid var(--border);
      display: flex; justify-content: space-between; align-items: center;
      background: rgba(255,255,255,.02);
    }}
    .card-header h3 {{ font-size: 1rem; }}
    .card-body {{ padding: 1.25rem; }}

    .placeholder-card {{ text-align: center; padding: 3rem 1.5rem; }}
    .placeholder-icon {{ font-size: 3rem; margin-bottom: 1rem; opacity: 0.7; }}
    .placeholder-card h3 {{ margin-bottom: 0.5rem; }}

    .empty-row {{ padding: 1.5rem !important; text-align: center; color: var(--muted); }}

    /* Stats */
    .stats-grid {{
      display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
      gap: 1rem; margin-bottom: 1.5rem;
    }}
    .stat-card {{
      display: flex; align-items: center; gap: 1rem;
      padding: 1rem 1.25rem; background: var(--card);
      border: 1px solid var(--border); border-radius: 12px;
    }}
    .stat-icon {{ font-size: 2rem; }}
    .stat-count {{ font-size: 1.75rem; font-weight: 800; letter-spacing: -0.03em; }}
    .stat-label {{ color: var(--muted); font-size: 0.8rem; text-transform: uppercase; letter-spacing: 0.08em; }}

    /* Tables */
    .table-wrap {{ overflow-x: auto; }}
    .data-table {{
      width: 100%; border-collapse: collapse; font-size: 0.85rem;
    }}
    .data-table th, .data-table td {{
      padding: 0.75rem 1rem; text-align: left;
      border-bottom: 1px solid var(--border);
    }}
    .data-table th {{
      background: rgba(255,255,255,.03); color: var(--muted);
      font-size: 0.75rem; font-weight: 700; text-transform: uppercase;
      letter-spacing: 0.06em;
    }}
    .data-table tr:hover td {{ background: rgba(255,255,255,.02); }}
    .data-table code {{
      font-size: 0.8rem; background: rgba(255,255,255,.05);
      padding: 0.15rem 0.4rem; border-radius: 4px;
    }}

    /* Chips / pills */
    .chip {{
      display: inline-block; padding: 0.2rem 0.6rem; border-radius: 999px;
      background: rgba(255,255,255,.06); border: 1px solid var(--border);
      font-size: 0.72rem; margin: 0.1rem;
    }}
    .chip-perm {{ background: #8b5cf622; border-color: #8b5cf655; color: #c4b5fd; }}
    .chip-action {{ background: #3b82f622; border-color: #3b82f655; color: #93c5fd; }}
    .chip-info {{ background: #0ea5e922; border-color: #0ea5e955; color: #7dd3fc; }}
    .chip-layer {{ font-weight: 600; }}

    .method-pill {{
      display: inline-block; padding: 0.2rem 0.55rem; border-radius: 4px;
      color: white; font-size: 0.7rem; font-weight: 800; text-transform: uppercase;
      letter-spacing: 0.04em; background: #64748b;
    }}
    .method-get {{ background:#10b981; }}
    .method-post {{ background:#3b82f6; }}
    .method-put {{ background:#f59e0b; }}
    .method-patch {{ background:#8b5cf6; }}
    .method-delete {{ background:#ef4444; }}

    /* Modules */
    .modules-grid {{ display: grid; gap: 1.25rem; }}
    .module-card {{ }}
    .module-head {{
      padding: 1.25rem; border-radius: 8px 8px 0 0;
      display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 1rem;
    }}
    .module-head-inner {{ display: flex; align-items: center; gap: 1rem; }}
    .module-icon {{
      width: 48px; height: 48px; border-radius: 10px; display: grid; place-items: center;
      font-size: 1.5rem; color: white;
    }}
    .base-path {{
      font-family: monospace; background: rgba(0,0,0,.25);
      padding: 0.35rem 0.75rem; border-radius: 6px; font-size: 0.85rem;
    }}
    .module-files, .module-perms {{ padding: 0.75rem 1.25rem; font-size: 0.85rem; }}
    .module-files code, .module-perms code {{
      background: rgba(255,255,255,.06); padding: 0.12rem 0.4rem; border-radius: 4px;
      margin: 0.1rem; font-size: 0.8rem;
    }}
    .mt-sm {{ margin-top: 0.5rem; }}

    /* Mermaid */
    .mermaid-wrap {{
      padding: 1.5rem; overflow-x: auto;
      background: #f8fafc; border-radius: 8px; margin: 1rem 1.25rem 1.25rem;
    }}
    .mermaid {{ text-align: center; background: #f8fafc; }}
    .diagram-card .card-header p.muted {{ font-size: 0.8rem; }}

    /* cURL / SQL / JSON */
    .curl-grid {{
      display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
      gap: 1rem; padding: 1.25rem;
    }}
    .curl-card {{
      background: var(--bg-3); border: 1px solid var(--border);
      border-radius: 8px; overflow: hidden;
    }}
    .curl-head {{
      padding: 0.75rem 1rem; display: flex; align-items: center; gap: 0.75rem;
      background: rgba(255,255,255,.04); border-bottom: 1px solid var(--border);
    }}
    .curl-head code {{ flex: 1; font-size: 0.8rem; color: #c7d2fe; }}
    .curl-card pre, .sql-pre, .json-spec {{
      background: #0b1120; margin: 0; padding: 1rem;
      font-family: "JetBrains Mono", Consolas, monospace;
      font-size: 0.8rem; line-height: 1.55; overflow-x: auto;
      color: #cbd5e1;
    }}
    .curl-desc {{ padding: 0.5rem 1rem 1rem; color: var(--muted); font-size: 0.8rem; }}
    .copy-btn {{
      background: var(--accent); color: white; border: none; padding: 0.35rem 0.75rem;
      border-radius: 6px; font-size: 0.75rem; cursor: pointer; font-weight: 600;
    }}
    .copy-btn:hover {{ filter: brightness(1.1); }}

    .sql-card {{ }}
    .sql-head {{
      padding: 1rem 1.25rem; display: flex; justify-content: space-between; align-items: flex-start; gap: 1rem;
    }}
    .sql-head h4 {{ font-size: 1rem; }}
    .sql-meta {{
      padding: 0 1.25rem 1rem; font-size: 0.82rem;
      display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 0.5rem;
    }}
    .sql-purpose {{
      padding: 0 1.25rem 1rem; font-size: 0.9rem; color: #cbd5e1; font-style: italic;
    }}

    /* Infra */
    .infra-grid {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(280px, 1fr)); gap: 1rem; }}
    .infra-card {{ }}
    .infra-head {{
      display: flex; gap: 1rem; padding: 1.25rem;
      background: rgba(255,255,255,.02);
    }}
    .infra-icon {{
      width: 48px; height: 48px; border-radius: 10px; display: grid; place-items: center;
      font-size: 1.4rem; flex-shrink: 0;
    }}
    .infra-meta h4 {{ font-size: 1rem; margin-bottom: 0.2rem; }}
    .infra-meta p {{ font-size: 0.85rem; margin-bottom: 0.5rem; }}
    .infra-tags {{ display: flex; flex-wrap: wrap; gap: 0.25rem; }}
    .feat-list {{ padding: 0 1.25rem 1.25rem 2.5rem; font-size: 0.85rem; color: #cbd5e1; }}
    .feat-list li {{ padding: 0.25rem 0; }}

    .chips-wrap {{ padding: 1rem 1.25rem; }}
    .muted {{ color: var(--muted); }}

    @media (max-width: 900px) {{
      .app {{ flex-direction: column; }}
      .sidebar {{
        width: 100%; height: auto; position: static;
        border-right: none; border-bottom: 1px solid var(--border);
        top: auto; padding: 0.75rem 0;
      }}
      .sidebar-nav {{ flex-direction: row; flex-wrap: wrap; }}
      .main {{ padding: 1.25rem; }}
      .top-header {{ flex-direction: column; gap: 1rem; align-items: flex-start; }}
    }}
  </style>
</head>
<body>
  <div class="app-wrap">
    {head}
    <div class="app">
      {sidebar}
      <main class="main">
        {sections}
      </main>
    </div>
  </div>

  <script>
    // Section navigation
    function switchSection(id) {{
      document.querySelectorAll('.section').forEach(s => s.classList.remove('active'));
      document.querySelectorAll('.nav-btn').forEach(b => b.classList.remove('active'));
      const sec = document.getElementById('section-' + id);
      if (sec) sec.classList.add('active');
      const btn = document.querySelector(`.nav-btn[data-section="${{id}}"]`);
      if (btn) btn.classList.add('active');
      window.scrollTo({{ top: 0, behavior: 'smooth' }});
    }}

    // Copy helper
    function copyText(id) {{
      const el = document.getElementById(id);
      const txt = el ? (el.innerText || el.textContent) : '';
      navigator.clipboard.writeText(txt).then(() => {{
        const btns = document.querySelectorAll('button');
        btns.forEach(b => {{
          if (b.getAttribute('onclick') && b.getAttribute('onclick').includes(id)) {{
            const old = b.innerText;
            b.innerText = 'Copied!';
            setTimeout(() => b.innerText = old, 1500);
          }}
        }});
      }});
    }}

    // Mermaid init
    if (window.mermaid) {{
      mermaid.initialize({{
        startOnLoad: true,
        theme: 'default',
        securityLevel: 'loose',
        fontFamily: 'system-ui, -apple-system, sans-serif',
      }});
    }}

    // Highlight.js
    if (window.hljs) {{
      document.querySelectorAll('pre code').forEach(block => {{
        try {{ hljs.highlightElement(block); }} catch(e) {{}}
      }});
    }}

    // Swagger UI
    document.addEventListener('DOMContentLoaded', () => {{
      setTimeout(() => {{ {swagger_init_script} }}, 200);
    }});
  </script>
</body>
</html>"""


# ---------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------

def cmd_init() -> None:
    if JSON_PATH.exists():
        print(f"[arch-wiki] Using existing {JSON_PATH}")
    else:
        _save_json(JSON_PATH, json.loads(json.dumps(DEFAULT_JSON)))
        print(f"[arch-wiki] Initialized default {JSON_PATH}")
    cmd_build()


def cmd_sync() -> None:
    print("[arch-wiki] Sync called (custom project scanner slot). "
          "Edit architecture.json for Flutter feature modules, then re-run `python build_html.py`.")
    cmd_build()


def cmd_build() -> None:
    data = _load_json(JSON_PATH)
    html = _build_html(data)
    with open(HTML_PATH, "w", encoding="utf-8") as f:
        f.write(html)
    print(f"[arch-wiki] Generated {HTML_PATH}")
    print(f"[arch-wiki] Open in browser: file:///{HTML_PATH.as_posix()}")


def main():
    parser = argparse.ArgumentParser(description="arch-wiki — Architecture Map & HTML Dashboard Generator")
    parser.add_argument("--init", action="store_true", help="Initialize default architecture.json and build HTML")
    parser.add_argument("--sync", action="store_true", help="Rescan codebase (stub) and regenerate")
    args = parser.parse_args()

    if args.init:
        cmd_init()
    elif args.sync:
        cmd_sync()
    else:
        cmd_build()


if __name__ == "__main__":
    main()
