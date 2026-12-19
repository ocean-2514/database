"""诗歌检索、详情与全文检索业务。"""
from ..common import normalize_page, page_result, parse_int
from ..exceptions import BadRequest
from ..repositories import poem_repo


def _number(raw, name, low=-32768, high=32767):
    value = parse_int(raw, name)
    if value is not None and not low <= value <= high:
        raise BadRequest(f"参数超出范围: {name}")
    return value


def _filters(params):
    # 同名查询参数可以重复，单值请求仍沿用原字段名。
    filters = {}
    for field, limit in (("keyword", 255), ("poetName", 100), ("genre", 100),
                         ("collectionName", 200), ("poetId", None), ("year", None)):
        for key in (field, "excluded" + field[0].upper() + field[1:]):
            values = [v.strip() for v in params.getlist(key) if v.strip()]
            if field == "poetId":
                values = [_number(v, key, 1, 2**64 - 1) for v in values]
            elif field == "year":
                values = [_number(v, key) for v in values]
            elif any(len(v) > limit for v in values):
                raise BadRequest(f"{key} 每项最多 {limit} 个字符")
            filters[key] = values
    return filters


def search(params) -> dict:
    year_from = _number(params.get("yearFrom"), "yearFrom")
    year_to = _number(params.get("yearTo"), "yearTo")
    if year_from is not None and year_to is not None and year_from > year_to:
        raise BadRequest("起始年份不能晚于结束年份")
    order_by = parse_int(params.get("orderBy"), "orderBy")
    page, page_size = normalize_page(
        parse_int(params.get("page"), "page", 1),
        parse_int(params.get("pageSize"), "pageSize", 10),
    )
    if page > 2147483647 or (page - 1) * page_size > 2147483647:
        raise BadRequest("页码超出范围")
    total, rows = poem_repo.search_poems(
        _filters(params), year_from, year_to, order_by if order_by in (1, 2) else 0, page, page_size
    )
    return page_result(total, page, page_size, rows)


def detail(poem_id: int) -> dict:
    poem = poem_repo.get_poem_detail(poem_id)
    if poem is None:
        # 原实现抛 IllegalArgumentException，最终 code=400
        raise BadRequest(f"诗歌不存在或已下架: id={poem_id}")
    return poem


def fulltext(keyword: str | None) -> list[dict]:
    if keyword is None:
        raise BadRequest("缺少参数: keyword")
    keyword = keyword.strip()
    if not keyword:
        raise BadRequest("检索关键词不能为空")
    return poem_repo.fulltext_search(keyword)
