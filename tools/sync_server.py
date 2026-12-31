#!/usr/bin/env python3
"""Siraaj local sync + web server.

Serves the built Flutter web app (`build/web`) and a small zero-dependency
sync API backed by a JSON file (default: `data/sync_state.json`).

Run with:
    python3 tools/sync_server.py --host 0.0.0.0 --port 8080 --web-dir build/web

The server is intentionally dependency-free so it works offline on the
developer laptop. It enforces the same role/permission model used by the app
for every write operation.
"""

from __future__ import annotations

import argparse
import base64
import hashlib
import json
import mimetypes
import os
import posixpath
import secrets
import sys
import threading
import time
from http import HTTPStatus
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
from urllib.parse import unquote, urlparse

TOKEN_TTL_SECONDS = 60 * 60 * 24 * 30  # 30 days

PERMISSIONS = [
    "dashboard.view",
    "manage_users",
    "manage_roles",
    "manage_content",
    "manage_settings",
    "manage_ui",
    "view_quran",
    "view_hadith",
    "view_azkar",
    "view_dua",
    "view_stories",
    "view_calendar",
    "view_zakat",
    "view_asma",
    "view_tasbih",
    "view_prayer",
    "view_qibla",
    "view_muhasaba",
    "view_podcast",
    "view_lectures",
    "view_books",
    "view_radio",
    "view_assistant",
]
PERMISSION_SET = set(PERMISSIONS)

CORE_CONTENT_COLLECTIONS = ("announcements", "hadiths", "azkar")
# Library collections are shared public content (like announcements) and are
# managed by accounts with `manage_content`. They are stored as plain lists of
# string maps so every device can render them offline.
LIBRARY_COLLECTIONS = (
    "books",
    "lectures",
    "podcasts",
    "radio",
    "stories",
    "videos",
    "contactLinks",
    "hadithCategories",
    "hadithLibrary",
    "azkarCategories",
    "azkarLibrary",
    "duas",
    "asmaAllah",
    "muhasaba",
    "zakat",
    "cities",
    "reciters",
    "qiraat",
    "tafsirBooks",
    "khatamPlans",
)
CONTENT_COLLECTIONS = CORE_CONTENT_COLLECTIONS + LIBRARY_COLLECTIONS

DEFAULT_ADMIN_ROLE = {
    "id": "admin",
    "name": "مشرف عام",
    "description": "تحكم كامل في التطبيق والمستخدمين والمحتوى",
    "permissions": list(PERMISSIONS),
    "builtIn": True,
}
DEFAULT_USER_ROLE = {
    "id": "user",
    "name": "مستخدم عادي",
    "description": "مشاهدة جميع محتوى التطبيق فقط",
    "permissions": [p for p in PERMISSIONS if not p.startswith("manage_") and p != "dashboard.view"],
    "builtIn": True,
}


def now_ms() -> int:
    return int(time.time() * 1000)


def empty_state() -> dict[str, Any]:
    return {
        "initialized": False,
        "revision": 0,
        "updatedAt": now_ms(),
        "users": [],
        "roles": [DEFAULT_ADMIN_ROLE, DEFAULT_USER_ROLE],
        "settings": {"allowSignup": True},
        "announcements": [],
        "hadiths": [],
        "azkar": [],
        # None means the collection was never uploaded (older server state) so
        # clients keep their bundled defaults until an admin changes it.
        **{collection: None for collection in LIBRARY_COLLECTIONS},
        "uiConfig": {"hiddenRoutes": [], "iconOverrides": {}},
        "userPrefs": {},
        "tokens": {},
    }


def _clean_tokens(state: dict[str, Any]) -> None:
    tokens = state.get("tokens")
    if not isinstance(tokens, dict):
        state["tokens"] = {}
        return
    now = time.time()
    expired = [t for t, info in tokens.items() if not isinstance(info, dict) or info.get("expiresAt", 0) < now]
    for t in expired:
        tokens.pop(t, None)


APPEARANCE_COLOR_KEYS = (
    "primaryColor",
    "accentColor",
    "backgroundColor",
    "surfaceColor",
    "fieldColor",
    "textColor",
)
FONT_FAMILIES = ("Amiri", "NotoNaskhArabic", "NotoSansArabic", "DroidKufi")
INPUT_STYLES = ("filled", "outlined", "underline")
BACKGROUND_STYLES = ("solid", "gradient")


def sanitize_color(value: Any) -> int | None:
    if isinstance(value, bool) or value is None:
        return None
    if isinstance(value, int):
        num = value
    elif isinstance(value, str):
        raw = value.strip()
        if raw.startswith("#"):
            hex_part = raw[1:]
            if len(hex_part) == 6:
                hex_part = "FF" + hex_part
            if len(hex_part) != 8:
                return None
            try:
                num = int(hex_part, 16)
            except ValueError:
                return None
        else:
            try:
                num = int(raw)
            except ValueError:
                return None
    else:
        return None
    if 0 <= num <= 0xFFFFFFFF:
        if num <= 0xFFFFFF:
            num |= 0xFF000000
        return num
    return None


def sanitize_appearance_fields(value: dict[str, Any], out: dict[str, Any]) -> None:
    for key in APPEARANCE_COLOR_KEYS:
        color = sanitize_color(value.get(key))
        if color is not None:
            out[key] = color
    heading_font = str(value.get("headingFontFamily") or "").strip()
    if heading_font in FONT_FAMILIES:
        out["headingFontFamily"] = heading_font
    input_style = str(value.get("inputStyle") or "").strip()
    if input_style in INPUT_STYLES:
        out["inputStyle"] = input_style
    background_style = str(value.get("backgroundStyle") or "").strip()
    if background_style in BACKGROUND_STYLES:
        out["backgroundStyle"] = background_style


APP_ICON_ASSETS = {
    "assets/icons/assistant.png",
    "assets/icons/best_deeds.png",
    "assets/icons/sunnah.png",
    "assets/icons/quran.png",
    "assets/icons/qibla.png",
    "assets/icons/prayer.png",
    "assets/icons/tasbih.png",
    "assets/icons/azkar.png",
    "assets/icons/hadith.png",
    "assets/icons/radio.png",
    "assets/icons/podcast.png",
    "assets/icons/lectures.png",
    "assets/icons/books.png",
    "assets/icons/asma_allah.png",
    "assets/icons/zakat.png",
    "assets/icons/calendar.png",
    "assets/icons/stories.png",
    "assets/icons/duas.png",
    "assets/icons/muhasaba.png",
    "assets/icons/app_icon.png",
}
MAX_CUSTOM_ICON_DATA_LENGTH = 360000


def sanitize_global_icon(value: Any) -> str | None:
    """Admins can use a bundled icon or upload a resized image data URI."""
    raw = str(value or "").strip()
    if raw in APP_ICON_ASSETS:
        return raw
    if (
        raw.startswith("data:image/")
        and ";base64," in raw
        and len(raw) <= MAX_CUSTOM_ICON_DATA_LENGTH
    ):
        try:
            decoded = base64.b64decode(raw.split(",", 1)[1], validate=True)
        except Exception:
            return None
        if decoded:
            return raw
    return None


def sanitize_fixed_icon(value: Any) -> str | None:
    """Regular users may only pick from the fixed bundled icon set."""
    raw = str(value or "").strip()
    return raw if raw in APP_ICON_ASSETS else None


def sanitize_user_prefs(value: Any) -> dict[str, Any]:
    out: dict[str, Any] = {}
    if not isinstance(value, dict):
        return out
    hidden = value.get("hiddenRoutes")
    if isinstance(hidden, list):
        clean_hidden: list[str] = []
        for item in hidden:
            route = str(item).strip()
            if route.startswith("/") and route not in clean_hidden:
                clean_hidden.append(route)
        out["hiddenRoutes"] = clean_hidden
    order = value.get("featureOrder")
    if isinstance(order, list):
        clean_order: list[str] = []
        for item in order:
            route = str(item).strip()
            if route.startswith("/") and route not in clean_order:
                clean_order.append(route)
        out["featureOrder"] = clean_order
    raw_icons = value.get("iconOverrides")
    if isinstance(raw_icons, dict):
        clean_icons: dict[str, str] = {}
        for key, val in raw_icons.items():
            route = str(key).strip()
            icon = sanitize_fixed_icon(val)
            if route.startswith("/") and icon is not None:
                clean_icons[route] = icon
        out["iconOverrides"] = clean_icons
    for key, max_value in (("accentIndex", 60), ("paletteIndex", 60)):
        raw = value.get(key)
        if raw is None:
            continue
        try:
            num = int(raw)
        except (TypeError, ValueError):
            continue
        if 0 <= num <= max_value:
            out[key] = num
    scale = value.get("fontScale")
    if scale is not None:
        try:
            num_scale = float(scale)
        except (TypeError, ValueError):
            num_scale = None
        if num_scale is not None and 0.8 <= num_scale <= 1.5:
            out["fontScale"] = round(num_scale, 3)
    icon_frame = str(value.get("iconFrame") or "").strip()
    if icon_frame in ("none", "soft", "rounded", "glow"):
        out["iconFrame"] = icon_frame
    theme_mode = str(value.get("themeMode") or "").strip()
    if theme_mode in ("light", "dark", "system"):
        out["themeMode"] = theme_mode
    font = str(value.get("fontFamily") or "").strip()
    if font in FONT_FAMILIES:
        out["fontFamily"] = font
    corner = str(value.get("cornerStyle") or "").strip()
    if corner in ("rounded", "soft", "sharp", "pill"):
        out["cornerStyle"] = corner
    motion = value.get("reducedMotion")
    if motion is not None:
        out["reducedMotion"] = (
            motion if isinstance(motion, bool) else str(motion).strip().lower() == "true"
        )
    follow = value.get("followGlobalAppearance")
    if follow is not None:
        out["followGlobalAppearance"] = (
            follow if isinstance(follow, bool) else str(follow).strip().lower() != "false"
        )
    sanitize_appearance_fields(value, out)
    return out


def sanitize_ui_config(value: Any) -> dict[str, Any]:
    base: dict[str, Any] = {"hiddenRoutes": [], "iconOverrides": {}}
    if not isinstance(value, dict):
        return base
    hidden = value.get("hiddenRoutes")
    icons = value.get("iconOverrides")
    clean_hidden: list[str] = []
    if isinstance(hidden, list):
        for item in hidden:
            route = str(item).strip()
            if route.startswith("/") and route not in clean_hidden:
                clean_hidden.append(route)
    clean_icons: dict[str, str] = {}
    if isinstance(icons, dict):
        for key, val in icons.items():
            route = str(key).strip()
            icon = sanitize_global_icon(val)
            if route.startswith("/") and icon is not None:
                clean_icons[route] = icon
    out: dict[str, Any] = {"hiddenRoutes": clean_hidden, "iconOverrides": clean_icons}

    theme_mode = str(value.get("themeMode") or "").strip()
    if theme_mode in ("light", "dark", "system"):
        out["themeMode"] = theme_mode

    for key in ("paletteIndex", "accentIndex", "iconFrameIndex"):
        raw = value.get(key)
        if raw is None:
            continue
        try:
            num = int(raw)
        except (TypeError, ValueError):
            continue
        if 0 <= num <= 60:
            out[key] = num

    font = str(value.get("fontFamily") or "").strip()
    if font in ("Amiri", "NotoNaskhArabic", "NotoSansArabic", "DroidKufi"):
        out["fontFamily"] = font

    raw_scale = value.get("fontScale")
    if raw_scale is not None:
        try:
            scale = float(raw_scale)
        except (TypeError, ValueError):
            scale = None
        if scale is not None and 0.8 <= scale <= 1.5:
            out["fontScale"] = round(scale, 3)

    corner = str(value.get("cornerStyle") or "").strip()
    if corner in ("rounded", "soft", "sharp", "pill"):
        out["cornerStyle"] = corner

    motion = value.get("reducedMotion")
    if isinstance(motion, bool):
        out["reducedMotion"] = motion
    elif motion is not None:
        out["reducedMotion"] = str(motion).strip().lower() == "true"

    if value.get("forceAppearance") is True or str(
        value.get("forceAppearance") or ""
    ).strip().lower() == "true":
        out["forceAppearance"] = True
    sanitize_appearance_fields(value, out)
    return out

def public_state(
    state: dict[str, Any],
    actor: dict[str, Any] | None = None,
    full_users: bool = False,
) -> dict[str, Any]:
    out = {
        "initialized": bool(state.get("initialized")),
        "revision": int(state.get("revision", 0)),
        "updatedAt": state.get("updatedAt", now_ms()),
        "announcements": state.get("announcements", []),
        "hadiths": state.get("hadiths", []),
        "azkar": state.get("azkar", []),
        "uiConfig": sanitize_ui_config(state.get("uiConfig")),
    }
    for collection in LIBRARY_COLLECTIONS:
        value = state.get(collection)
        if isinstance(value, list):
            out[collection] = value
    if actor is not None:
        actor_id = str(actor.get("id", ""))
        users = []
        for user in state.get("users", []):
            item = dict(user) if isinstance(user, dict) else {}
            if not full_users and str(item.get("id", "")) != actor_id:
                # Never send other accounts' password hashes to regular users.
                item.pop("salt", None)
                item.pop("passwordHash", None)
            users.append(item)
        out["users"] = users
        out["roles"] = state.get("roles", [])
        out["settings"] = state.get("settings", {"allowSignup": True})
        all_prefs = state.get("userPrefs")
        if isinstance(all_prefs, dict) and actor_id in all_prefs:
            out["userPrefs"] = sanitize_user_prefs(all_prefs.get(actor_id))
    return out


def hash_password(password: str, salt: str) -> str:
    return hashlib.sha256(f"{salt}::{password}".encode("utf-8")).hexdigest()


def verify_password(user: dict[str, Any], password: str) -> bool:
    salt = str(user.get("salt", ""))
    expected = str(user.get("passwordHash", ""))
    if not salt or not expected:
        return False
    return secrets.compare_digest(hash_password(password, salt), expected)


def new_salt() -> str:
    return base64.urlsafe_b64encode(secrets.token_bytes(16)).decode("ascii")


class SyncStore:
    def __init__(self, path: Path):
        self.path = path
        self.lock = threading.RLock()
        self.state = self._load()

    def _load(self) -> dict[str, Any]:
        if self.path.exists():
            try:
                data = json.loads(self.path.read_text(encoding="utf-8"))
                if isinstance(data, dict):
                    merged = empty_state()
                    merged.update(data)
                    merged["uiConfig"] = sanitize_ui_config(merged.get("uiConfig"))
                    for role in merged.get("roles", []):
                        if isinstance(role, dict) and role.get("id") == "admin":
                            role["permissions"] = list(PERMISSIONS)
                            role["builtIn"] = True
                    _clean_tokens(merged)
                    return merged
            except Exception as exc:  # pragma: no cover - corrupted file recovery
                print(f"[sync] failed to load state: {exc}", file=sys.stderr)
        return empty_state()

    def save(self) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        tmp = self.path.with_suffix(self.path.suffix + ".tmp")
        tmp.write_text(json.dumps(self.state, ensure_ascii=False, indent=2), encoding="utf-8")
        os.replace(tmp, self.path)

    def bump(self) -> int:
        self.state["revision"] = int(self.state.get("revision", 0)) + 1
        self.state["updatedAt"] = now_ms()
        return self.state["revision"]

    def find_user(self, identifier: str) -> dict[str, Any] | None:
        key = identifier.strip().lower()
        if not key:
            return None
        for user in self.state.get("users", []):
            username = str(user.get("username", "")).strip().lower()
            email = str(user.get("email", "")).strip().lower()
            if username == key or (email and email == key):
                return user
        return None

    def role_for(self, role_id: str) -> dict[str, Any] | None:
        for role in self.state.get("roles", []):
            if role.get("id") == role_id:
                return role
        return None

    def can(self, user: dict[str, Any], permission: str) -> bool:
        if not user or user.get("active") is False:
            return False
        role = self.role_for(str(user.get("roleId", "")))
        if role is None:
            return False
        if role.get("id") == "admin":
            return True
        perms = role.get("permissions") or []
        return permission in perms

    def issue_token(self, user_id: str) -> str:
        token = secrets.token_urlsafe(32)
        self.state.setdefault("tokens", {})[token] = {
            "userId": user_id,
            "expiresAt": time.time() + TOKEN_TTL_SECONDS,
            "createdAt": time.time(),
        }
        return token

    def user_for_token(self, token: str | None) -> dict[str, Any] | None:
        if not token:
            return None
        _clean_tokens(self.state)
        info = self.state.get("tokens", {}).get(token)
        if not isinstance(info, dict):
            return None
        user_id = info.get("userId")
        for user in self.state.get("users", []):
            if user.get("id") == user_id and user.get("active") is not False:
                return user
        return None

    def revoke_tokens_for_user(self, user_id: str) -> None:
        tokens = self.state.get("tokens", {})
        for token in [t for t, info in tokens.items() if info.get("userId") == user_id]:
            tokens.pop(token, None)

    def active_admins(self) -> int:
        return sum(
            1
            for u in self.state.get("users", [])
            if u.get("active") is not False and u.get("roleId") == "admin"
        )


def sanitize_state_payload(payload: Any) -> dict[str, Any]:
    if not isinstance(payload, dict):
        raise ValueError("snapshot must be an object")
    users = payload.get("users")
    roles = payload.get("roles")
    if not isinstance(users, list) or not users:
        raise ValueError("snapshot must contain users")
    if not isinstance(roles, list) or not roles:
        raise ValueError("snapshot must contain roles")
    state = empty_state()
    state["initialized"] = True
    state["revision"] = 1
    state["updatedAt"] = now_ms()
    state["users"] = [u for u in users if isinstance(u, dict)]
    state["roles"] = [r for r in roles if isinstance(r, dict)]
    if not any(r.get("id") == "admin" for r in state["roles"]):
        state["roles"].append(DEFAULT_ADMIN_ROLE)
    if not any(r.get("id") == "user" for r in state["roles"]):
        state["roles"].append(DEFAULT_USER_ROLE)
    for role in state["roles"]:
        if role.get("id") == "admin":
            role["permissions"] = list(PERMISSIONS)
            role["builtIn"] = True
    settings = payload.get("settings")
    state["settings"] = settings if isinstance(settings, dict) else {"allowSignup": True}
    for collection in CONTENT_COLLECTIONS:
        value = payload.get(collection)
        if isinstance(value, list):
            state[collection] = value
        elif collection in CORE_CONTENT_COLLECTIONS:
            state[collection] = []
        else:
            state[collection] = None
    state["uiConfig"] = sanitize_ui_config(payload.get("uiConfig"))
    raw_prefs = payload.get("userPrefs")
    if isinstance(raw_prefs, dict):
        state["userPrefs"] = {
            str(uid): sanitize_user_prefs(prefs)
            for uid, prefs in raw_prefs.items()
            if isinstance(prefs, dict)
        }
    state["tokens"] = {}
    return state


def apply_ops(store: SyncStore, actor: dict[str, Any], ops: Any) -> tuple[list[int], list[dict[str, Any]], bool]:
    if not isinstance(ops, list):
        raise ValueError("ops must be a list")
    applied: list[int] = []
    rejected: list[dict[str, Any]] = []
    state = store.state
    changed = False

    def reject(index: int, message: str) -> None:
        rejected.append({"index": index, "error": message})

    def upsert_item(collection: str, item: dict[str, Any]) -> None:
        nonlocal changed
        item_id = str(item.get("id", "")).strip()
        if not item_id:
            raise ValueError("missing id")
        items = state.setdefault(collection, [])
        if not isinstance(items, list):
            items = []
            state[collection] = items
        for idx, existing in enumerate(items):
            if isinstance(existing, dict) and str(existing.get("id")) == item_id:
                items[idx] = item
                break
        else:
            items.append(item)
        changed = True

    def delete_item(collection: str, item_id: str) -> None:
        nonlocal changed
        if not item_id:
            raise ValueError("missing id")
        items = state.get(collection, [])
        was_none = items is None
        if items is None:
            items = []
        if isinstance(items, list):
            before = len(items)
            state[collection] = [
                i for i in items if not (isinstance(i, dict) and str(i.get("id")) == item_id)
            ]
            if len(state[collection]) != before or was_none:
                changed = True

    def replace_collection(collection: str, data: Any) -> None:
        nonlocal changed
        raw_items = data.get("items") if isinstance(data, dict) else data
        if not isinstance(raw_items, list):
            raise ValueError("replace requires an items list")
        cleaned: list[dict[str, Any]] = []
        for entry in raw_items:
            if not isinstance(entry, dict):
                continue
            item = dict(entry)
            if not str(item.get("id", "")).strip():
                continue
            cleaned.append(item)
        state[collection] = cleaned
        changed = True

    for index, op in enumerate(ops):
        try:
            if not isinstance(op, dict):
                reject(index, "invalid op")
                continue
            collection = str(op.get("collection", "")).strip()
            action = str(op.get("op", "")).strip()
            op_id = str(op.get("id", "")).strip()
            data = op.get("data")

            if collection in CONTENT_COLLECTIONS:
                if not store.can(actor, "manage_content"):
                    reject(index, "forbidden: manage_content")
                    continue
                if action == "replace":
                    replace_collection(collection, data)
                    applied.append(index)
                    continue
                if action == "delete":
                    delete_item(collection, op_id)
                    applied.append(index)
                    continue
                if action != "upsert" or not isinstance(data, dict):
                    reject(index, "invalid content op")
                    continue
                item = dict(data)
                if not str(item.get("id", "")).strip():
                    item["id"] = op_id
                if not str(item.get("id", "")).strip():
                    reject(index, "missing id")
                    continue
                upsert_item(collection, item)
                applied.append(index)
                continue

            if collection == "users":
                if not store.can(actor, "manage_users"):
                    reject(index, "forbidden: manage_users")
                    continue
                if action == "upsert":
                    if not isinstance(data, dict):
                        reject(index, "invalid user")
                        continue
                    user = dict(data)
                    user_id = str(user.get("id", "")).strip() or op_id
                    if not user_id:
                        reject(index, "missing id")
                        continue
                    user["id"] = user_id
                    existing = next(
                        (u for u in state.get("users", []) if str(u.get("id")) == user_id),
                        None,
                    )
                    is_actor_admin = actor.get("roleId") == "admin"
                    if existing and existing.get("roleId") == "admin" and not is_actor_admin:
                        reject(index, "only a super admin can modify an admin account")
                        continue
                    if user.get("roleId") == "admin" and not is_actor_admin:
                        reject(index, "only a super admin can assign the admin role")
                        continue
                    if existing and user_id == actor.get("id") and user.get("active") is False:
                        reject(index, "cannot deactivate current account")
                        continue
                    was_active_admin = bool(
                        existing and existing.get("active") is not False and existing.get("roleId") == "admin"
                    )
                    becomes_active_admin = bool(
                        user.get("active") is not False and user.get("roleId") == "admin"
                    )
                    if was_active_admin and not becomes_active_admin and store.active_admins() <= 1:
                        reject(index, "at least one active admin is required")
                        continue
                    upsert_item("users", user)
                    applied.append(index)
                    continue
                if action == "delete":
                    if op_id == actor.get("id"):
                        reject(index, "cannot delete current account")
                        continue
                    target = next(
                        (u for u in state.get("users", []) if str(u.get("id")) == op_id),
                        None,
                    )
                    if not target:
                        reject(index, "user not found")
                        continue
                    if target.get("roleId") == "admin" and actor.get("roleId") != "admin":
                        reject(index, "only a super admin can delete an admin account")
                        continue
                    if target.get("active") is not False and target.get("roleId") == "admin" and store.active_admins() <= 1:
                        reject(index, "at least one active admin is required")
                        continue
                    delete_item("users", op_id)
                    store.revoke_tokens_for_user(op_id)
                    applied.append(index)
                    continue
                reject(index, "invalid user op")
                continue

            if collection == "roles":
                if not store.can(actor, "manage_roles"):
                    reject(index, "forbidden: manage_roles")
                    continue
                if action == "upsert":
                    if not isinstance(data, dict):
                        reject(index, "invalid role")
                        continue
                    role = dict(data)
                    role_id = str(role.get("id", "")).strip() or op_id
                    if not role_id or role_id == "admin":
                        reject(index, "admin role is immutable")
                        continue
                    if not str(role.get("name", "")).strip():
                        reject(index, "role name is required")
                        continue
                    role["id"] = role_id
                    perms = role.get("permissions")
                    if not isinstance(perms, list):
                        perms = []
                    role["permissions"] = [p for p in perms if p in PERMISSION_SET]
                    upsert_item("roles", role)
                    applied.append(index)
                    continue
                if action == "delete":
                    role = store.role_for(op_id)
                    if not role:
                        reject(index, "role not found")
                        continue
                    if role.get("builtIn"):
                        reject(index, "built-in role cannot be deleted")
                        continue
                    delete_item("roles", op_id)
                    for user in state.get("users", []):
                        if user.get("roleId") == op_id:
                            user["roleId"] = "user"
                            changed = True
                    applied.append(index)
                    continue
                reject(index, "invalid role op")
                continue

            if collection == "settings":
                if not store.can(actor, "manage_settings"):
                    reject(index, "forbidden: manage_settings")
                    continue
                if action != "upsert" or not isinstance(data, dict):
                    reject(index, "invalid settings op")
                    continue
                state["settings"] = data
                changed = True
                applied.append(index)
                continue

            if collection == "userPrefs":
                if action != "upsert" or not isinstance(data, dict):
                    reject(index, "invalid userPrefs op")
                    continue
                actor_id = str(actor.get("id", ""))
                target_id = op_id or str(data.get("id", "")).strip()
                if not actor_id:
                    reject(index, "forbidden: userPrefs")
                    continue
                if target_id and target_id != actor_id:
                    reject(index, "forbidden: cannot modify another account's prefs")
                    continue
                prefs_map = state.get("userPrefs")
                if not isinstance(prefs_map, dict):
                    prefs_map = {}
                    state["userPrefs"] = prefs_map
                prefs_map[actor_id] = sanitize_user_prefs(data)
                changed = True
                applied.append(index)
                continue

            if collection == "uiConfig":
                if not store.can(actor, "manage_ui"):
                    reject(index, "forbidden: manage_ui")
                    continue
                if action != "upsert" or not isinstance(data, dict):
                    reject(index, "invalid uiConfig op")
                    continue
                state["uiConfig"] = sanitize_ui_config(data)
                changed = True
                applied.append(index)
                continue

            reject(index, f"unknown collection: {collection}")
        except ValueError as exc:
            reject(index, str(exc))
        except Exception as exc:  # pragma: no cover - defensive
            reject(index, f"server error: {exc}")

    return applied, rejected, changed


class SiraajHandler(SimpleHTTPRequestHandler):
    server_version = "SiraajSync/1.0"

    def __init__(self, *args: Any, **kwargs: Any):
        self.web_dir: Path = kwargs.pop("web_dir")
        self.store: SyncStore = kwargs.pop("store")
        super().__init__(*args, directory=str(self.web_dir), **kwargs)

    # ---- logging (quiet successful polls) ----
    def log_message(self, format: str, *args: Any) -> None:
        msg = format % args
        if "/api/state" in msg and " 200 " in msg:
            return
        super().log_message(format, *args)

    def _send_json(self, status: int, payload: dict[str, Any]) -> None:
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, Authorization")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.end_headers()
        self.wfile.write(body)

    def _read_json(self) -> Any:
        length = int(self.headers.get("Content-Length") or "0")
        if length > 8 * 1024 * 1024:
            raise ValueError("payload too large")
        raw = self.rfile.read(length) if length > 0 else b"{}"
        return json.loads(raw.decode("utf-8") or "{}")

    def _bearer_token(self) -> str | None:
        header = self.headers.get("Authorization", "")
        if header.lower().startswith("bearer "):
            return header[7:].strip()
        return None

    def do_OPTIONS(self) -> None:  # noqa: N802
        self.send_response(HTTPStatus.NO_CONTENT)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type, Authorization")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.end_headers()

    def do_GET(self) -> None:  # noqa: N802
        parsed = urlparse(self.path)
        if parsed.path == "/api/health":
            with self.store.lock:
                self._send_json(
                    200,
                    {
                        "ok": True,
                        "initialized": bool(self.store.state.get("initialized")),
                        "revision": int(self.store.state.get("revision", 0)),
                    },
                )
            return
        if parsed.path == "/api/state":
            token = self._bearer_token()
            with self.store.lock:
                if not self.store.state.get("initialized"):
                    self._send_json(200, {"initialized": False, "revision": 0})
                    return
                actor = self.store.user_for_token(token) if token else None
                if token and actor is None:
                    self._send_json(401, {"error": "unauthorized", "message": "انتهت جلسة المزامنة"})
                    return
                full_users = bool(actor) and self.store.can(actor, "manage_users")
                payload = public_state(self.store.state, actor=actor, full_users=full_users)
                self._send_json(200, payload)
            return
        self._serve_static(parsed.path)

    def do_POST(self) -> None:  # noqa: N802
        parsed = urlparse(self.path)
        try:
            if parsed.path == "/api/bootstrap":
                body = self._read_json()
                with self.store.lock:
                    if self.store.state.get("initialized"):
                        self._send_json(409, {"error": "already_initialized"})
                        return
                    snapshot = body.get("state") if isinstance(body, dict) else body
                    self.store.state = sanitize_state_payload(snapshot)
                    self.store.save()
                    self._send_json(200, {"ok": True, "revision": self.store.state["revision"]})
                return

            if parsed.path == "/api/login":
                body = self._read_json()
                identifier = str(body.get("identifier", ""))
                password = str(body.get("password", ""))
                with self.store.lock:
                    if not self.store.state.get("initialized"):
                        self._send_json(409, {"error": "not_initialized", "message": "خادم المزامنة لم يُهيأ بعد"})
                        return
                    user = self.store.find_user(identifier)
                    if not user or not verify_password(user, password):
                        self._send_json(401, {"error": "invalid_credentials", "message": "اسم المستخدم أو كلمة المرور غير صحيحة"})
                        return
                    if user.get("active") is False:
                        self._send_json(403, {"error": "inactive", "message": "هذا الحساب موقوف من قِبل الإدارة"})
                        return
                    token = self.store.issue_token(str(user["id"]))
                    self.store.save()
                    response = {
                        "token": token,
                        "user": user,
                        "state": public_state(
                            self.store.state,
                            actor=user,
                            full_users=self.store.can(user, "manage_users"),
                        ),
                    }
                    self._send_json(200, response)
                return

            if parsed.path == "/api/signup":
                body = self._read_json()
                with self.store.lock:
                    if not self.store.state.get("initialized"):
                        self._send_json(409, {"error": "not_initialized"})
                        return
                    settings = self.store.state.get("settings") or {}
                    if settings.get("allowSignup") is False:
                        self._send_json(403, {"error": "signup_disabled", "message": "التسجيل متوقف حالياً من قِبل الإدارة"})
                        return
                    username = str(body.get("username", "")).strip()
                    password = str(body.get("password", ""))
                    display_name = str(body.get("displayName", "")).strip() or username
                    email = str(body.get("email", "")).strip()
                    if len(username) < 2:
                        self._send_json(400, {"error": "invalid_username", "message": "اسم المستخدم قصير"})
                        return
                    if len(password) < 4:
                        self._send_json(400, {"error": "invalid_password", "message": "كلمة المرور قصيرة"})
                        return
                    if self.store.find_user(username):
                        self._send_json(400, {"error": "username_taken", "message": "اسم المستخدم مستخدم بالفعل"})
                        return
                    if email and self.store.find_user(email):
                        self._send_json(400, {"error": "email_taken", "message": "البريد الإلكتروني مستخدم بالفعل"})
                        return
                    salt = new_salt()
                    user = {
                        "id": f"usr_{int(time.time() * 1000000)}_{secrets.randbelow(99999)}",
                        "username": username,
                        "displayName": display_name,
                        "email": email,
                        "roleId": "user",
                        "salt": salt,
                        "passwordHash": hash_password(password, salt),
                        "active": True,
                        "createdAt": time.strftime("%Y-%m-%dT%H:%M:%S", time.gmtime()),
                    }
                    self.store.state.setdefault("users", []).append(user)
                    self.store.bump()
                    token = self.store.issue_token(user["id"])
                    self.store.save()
                    self._send_json(
                        200,
                        {
                            "token": token,
                            "user": user,
                            "state": public_state(
                                self.store.state,
                                actor=user,
                                full_users=self.store.can(user, "manage_users"),
                            ),
                        },
                    )
                return

            if parsed.path == "/api/ops":
                token = self._bearer_token()
                body = self._read_json()
                with self.store.lock:
                    if not self.store.state.get("initialized"):
                        self._send_json(409, {"error": "not_initialized"})
                        return
                    actor = self.store.user_for_token(token)
                    if actor is None:
                        self._send_json(401, {"error": "unauthorized", "message": "سجّل الدخول للمزامنة مرة أخرى"})
                        return
                    ops = body.get("ops") if isinstance(body, dict) else None
                    applied, rejected, changed = apply_ops(self.store, actor, ops)
                    revision = int(self.store.state.get("revision", 0))
                    if changed:
                        revision = self.store.bump()
                        self.store.save()
                    self._send_json(200, {"revision": revision, "applied": applied, "rejected": rejected})
                return

            self._send_json(404, {"error": "not_found"})
        except ValueError as exc:
            self._send_json(400, {"error": "bad_request", "message": str(exc)})
        except Exception as exc:  # pragma: no cover - defensive
            print(f"[sync] POST error: {exc}", file=sys.stderr)
            self._send_json(500, {"error": "server_error", "message": "خطأ في خادم المزامنة"})

    def _serve_static(self, path: str) -> None:
        # Normalize and prevent directory traversal.
        rel = posixpath.normpath(unquote(path)).lstrip("/")
        if rel in ("", "."):
            rel = "index.html"
        target = (self.web_dir / rel).resolve()
        try:
            target.relative_to(self.web_dir.resolve())
        except ValueError:
            self._send_json(403, {"error": "forbidden"})
            return
        if not target.exists() or target.is_dir():
            if "." in posixpath.basename(rel):
                self.send_error(404)
                return
            target = self.web_dir / "index.html"
        if not target.exists():
            self.send_error(404)
            return
        try:
            data = target.read_bytes()
        except OSError:
            self.send_error(404)
            return
        content_type = mimetypes.guess_type(str(target))[0] or "application/octet-stream"
        self.send_response(200)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(data)))
        if target.name in ("index.html", "version.json", "flutter_service_worker.js"):
            self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)


def main() -> None:
    parser = argparse.ArgumentParser(description="Siraaj web + sync server")
    parser.add_argument("--host", default=os.environ.get("HOST", "127.0.0.1"))
    parser.add_argument("--port", type=int, default=int(os.environ.get("PORT", "8080")))
    parser.add_argument("--web-dir", default=os.environ.get("WEB_DIR", "build/web"))
    parser.add_argument("--state", default=os.environ.get("SYNC_STATE", "data/sync_state.json"))
    args = parser.parse_args()

    web_dir = Path(args.web_dir).resolve()
    if not web_dir.exists():
        print(f"[sync] web dir not found: {web_dir}", file=sys.stderr)
        sys.exit(1)

    store = SyncStore(Path(args.state).resolve())
    server = ThreadingHTTPServer((args.host, args.port), lambda *a, **kw: SiraajHandler(*a, web_dir=web_dir, store=store, **kw))
    server.daemon_threads = True
    print(f"[sync] Siraaj server on http://{args.host}:{args.port} · web={web_dir} · state={store.path}", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
