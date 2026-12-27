from __future__ import annotations

from typing import Any, Dict, List, Optional, TypedDict, Union

from PySide2.QtCore import QUrl
from typing_extensions import NotRequired


JsonScalar = Optional[Union[str, int, float, bool]]
JsonData = Union[JsonScalar, Dict[str, Any], List[Any]]


class ThemeMeta(TypedDict, total=False):
    id: str
    name: str
    description: str
    version: str
    api_version: str
    author: str
    preview: Optional[Union[QUrl, str]]
    _type: str
    _path: str
    _compatible: bool


class ThemeConflict(TypedDict):
    id: str
    name: str
    version: str
    existing_version: str
    meta: Dict[str, JsonData]
    zip_path: NotRequired[str]


class ThemeImportResult(TypedDict):
    new_themes: List[str]
    updated_themes: List[str]
    all_imported: List[str]
