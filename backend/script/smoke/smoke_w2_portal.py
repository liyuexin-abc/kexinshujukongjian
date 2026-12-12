#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W2 子空间门户接口冒烟（复用 smoke_space_flow.Client）

覆盖：7 个 slug 的 config/home/trade/demand/merchant/about 匿名可访问且主色各异；停用/不存在空间 404；
      交易大厅筛选（类型 / 价格 / 排序）与分页上限；产品详情（评价 / 成交 / 相关）；数商脱敏；
      匿名咨询需留资（负向）→ 留资后成功；登录后入驻提交（负向校验 + 正向写入 ts_partner_apply PENDING + 待办）。
用法：python3 smoke_w2_portal.py [--base http://localhost:8080] [--redis-pwd trustspace123]
版本：v2.0.0-m1   创建：AI研发（W2）   日期：2026-12-11
"""
import argparse, os, random, string, sys, time
sys.path.insert(0, os.path.dirname(__file__))
from smoke_space_flow import Client, ok  # noqa
import smoke_space_flow as S
import subprocess


def sql(q):
    """直查 PG，用于与门户接口返回值对账（避免写死种子计数）"""
    r = subprocess.run(['psql', '-h', 'localhost', '-U', 'trustspace', '-d', 'trustspace', '-tAc', q],
                       env=dict(os.environ, PGPASSWORD='trustspace123'), capture_output=True, text=True)
    return r.stdout.strip()

SLUGS = ['fin', 'cul', 'med', 'ind', 'geo', 'met', 'log']


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default=os.environ.get('TS_BASE', 'http://localhost:8080'))
    ap.add_argument('--redis-pwd', default=os.environ.get('TS_REDIS_PASSWORD', 'trustspace123'))
    a = ap.parse_args()
    anon = Client(a.base, a.redis_pwd)

    print('== 1. 匿名读取 7 个空间门户')
    colors = set()
    for s in SLUGS:
        cfg = anon.get(f'/trustspace/portal/{s}/config')
        ok(f'{s} config 200', cfg.get('code') == 200, str(cfg)[:120])
        d = cfg.get('data') or {}
        colors.add(d.get('themeColor'))
        ok(f'{s} 栏目/Banner/统计齐全', len(d.get('columns') or []) >= 5 and len(d.get('banners') or []) >= 1 and (d.get('stats') or {}).get('productCount', 0) > 0)
        home = anon.get(f'/trustspace/portal/{s}/home')
        ok(f'{s} home 热门产品/最新需求/推荐数商', home.get('code') == 200 and len(home['data']['hotProducts']) > 0
           and len(home['data']['latestDemands']) > 0 and len(home['data']['recommendPartners']) > 0, str(home)[:120])
        for col in ('trade', 'demand', 'merchant'):
            r = anon.get(f'/trustspace/portal/{s}/{col}')
            ok(f'{s} {col} 列表有数据', r.get('code') == 200 and r.get('total', 0) > 0, str(r)[:120])
        about = anon.get(f'/trustspace/portal/{s}/about')
        ok(f'{s} about 有定位/数据来源', about.get('code') == 200 and about['data']['config'].get('positioning'))
    ok('7 个空间主色各异', len(colors) == 7, str(colors))

    print('== 2. 负向：停用 / 不存在空间')
    ok('停用空间 chem → 404', anon.get('/trustspace/portal/chem/home').get('code') == 404)
    ok('不存在空间 xyz → 404', anon.get('/trustspace/portal/xyz/config').get('code') == 404)
    ok('非法 slug → 404', anon.get('/trustspace/portal/a-b/config').get('code') == 404)

    print('== 3. 交易大厅筛选 / 排序 / 分页')
    allr = anon.get('/trustspace/portal/fin/trade')
    prod = anon.get('/trustspace/portal/fin/trade', objType='PRODUCT')
    res = anon.get('/trustspace/portal/fin/trade', objType='RESOURCE')
    ok('全部 = 产品 + 资源', allr['total'] == prod['total'] + res['total'] and prod['total'] > 0 and res['total'] > 0)
    on_prod = int(sql("select count(1) from ts_shelf_item where space_id=1001 and obj_type='PRODUCT' and shelf_status='ON'"))
    ok('在架对象均为 ON（无 OFF/AUDITING 泄露）', prod['total'] == on_prod, f"product total={prod['total']} db ON={on_prod}")
    fixed = anon.get('/trustspace/portal/fin/trade', objType='PRODUCT', priceType='FIXED', orderBy='priceAsc')
    prices = [x['price'] for x in fixed['rows']]
    ok('固定价升序', prices == sorted(prices) and all(p is not None for p in prices), str(prices))
    neg = anon.get('/trustspace/portal/fin/trade', priceType='NEGOTIABLE')
    ok('面议筛选无价格', all(x['price'] is None for x in neg['rows']) and neg['total'] > 0)
    rng = anon.get('/trustspace/portal/fin/trade', priceMin=20000, priceMax=40000)
    ok('价格区间过滤', all(20000 <= float(x['price']) <= 40000 for x in rng['rows']) and rng['total'] > 0)
    api = anon.get('/trustspace/portal/fin/trade', subType='API')
    ok('子类型 API 过滤', all(x['objSubType'] == 'API' for x in api['rows']) and api['total'] > 0)
    big = anon.get('/trustspace/portal/fin/trade', pageSize=500)
    ok('分页上限 ≤100', len(big['rows']) <= 100)
    p2 = anon.get('/trustspace/portal/fin/trade', pageSize=3, pageNum=2)
    ok('第 2 页 3 条', len(p2['rows']) == 3 and p2['total'] == allr['total'])

    print('== 4. 详情页')
    pid = prod['rows'][0]['objId']
    pd = anon.get(f'/trustspace/portal/fin/product/{pid}')
    ok('产品详情含评价/成交/相关', pd['code'] == 200 and pd['data']['reviews'] is not None and pd['data']['tradeRecords'] is not None and len(pd['data']['related']) > 0)
    ok('评价人已脱敏', all('*' in (r['reviewerName'] or '*') for r in pd['data']['reviews']))
    ok('未上架产品 → 404', anon.get('/trustspace/portal/fin/product/63006').get('code') == 404)
    rid = res['rows'][0]['objId']
    rd = anon.get(f'/trustspace/portal/fin/resource/{rid}')
    ok('资源详情含字段清单', rd['code'] == 200 and len(rd['data']['fields']) > 0)
    dem = anon.get('/trustspace/portal/fin/demand')
    did = dem['rows'][0]['demandId']
    dd = anon.get(f'/trustspace/portal/fin/demand/{did}')
    ok('需求详情手机号脱敏', dd['code'] == 200 and '****' in (dd['data']['contactPhone'] or '****'))
    ok('未上架需求 → 404', anon.get('/trustspace/portal/fin/demand/110005').get('code') == 404)
    mer = anon.get('/trustspace/portal/fin/merchant')
    ok('数商手机号/信用代码脱敏', all('****' in (m['contactPhone'] or '****') and '****' in (m['creditCode'] or '****') for m in mer['rows']))
    ok('数商等级优先排序', mer['rows'][0]['partnerLevel'] == 'STRATEGIC')
    active_cnt = int(sql("select count(1) from ts_partner where space_id=1001 and coop_status='ACTIVE' and del_flag='0'"))
    ok('暂停合作伙伴不出现', all(m['coopStatus'] == 'ACTIVE' for m in mer['rows']) and mer['total'] == active_cnt, f"total={mer['total']} db ACTIVE={active_cnt}")
    md = anon.get(f"/trustspace/portal/fin/merchant/{mer['rows'][0]['partnerId']}")
    ok('数商主页含在架产品', md['code'] == 200 and isinstance(md['data']['products'], list))
    lvl = anon.get('/trustspace/portal/fin/merchant', partnerLevel='CORE')
    core_cnt = int(sql("select count(1) from ts_partner where space_id=1001 and coop_status='ACTIVE' and partner_level='CORE' and del_flag='0'"))
    ok('数商等级筛选', all(m['partnerLevel'] == 'CORE' for m in lvl['rows']) and lvl['total'] == core_cnt, f"total={lvl['total']} db CORE={core_cnt}")

    print('== 5. 咨询 / 埋点')
    bad = anon.post('/trustspace/portal/fin/consult', {'objType': 'PRODUCT', 'objId': pid, 'content': '匿名咨询缺留资'})
    ok('匿名咨询缺留资 → 拒绝', bad.get('code') != 200)
    bad2 = anon.post('/trustspace/portal/fin/consult', {'objType': 'PRODUCT', 'objId': pid, 'content': '短'})
    ok('咨询内容过短 → 拒绝', bad2.get('code') != 200)
    good = anon.post('/trustspace/portal/fin/consult', {'objType': 'DEMAND', 'objId': did, 'content': '我们可以响应该需求，请联系。', 'consultName': '冒烟', 'consultPhone': '13900000000'})
    ok('留资后匿名咨询成功', good.get('code') == 200 and good.get('data'), str(good)[:120])
    dd2 = anon.get(f'/trustspace/portal/fin/demand/{did}')
    ok('需求咨询数 +1', dd2['data']['consultCount'] == dd['data']['consultCount'] + 1)
    ok('访问埋点 200', anon.post('/trustspace/portal/fin/visit', {'objType': 'PRODUCT', 'objId': pid}).get('code') == 200)
    ok('非法埋点类型 → 拒绝', anon.post('/trustspace/portal/fin/visit', {'objType': 'XXX', 'objId': pid}).get('code') != 200)

    print('== 6. 入驻申请')
    ok('匿名提交入驻 → 401', anon.post('/trustspace/portal/join/submit', {}).get('code') == 401)
    portal = Client(a.base, a.redis_pwd)
    portal.login('ts_portal', 'admin123')
    cc = '91140100' + ''.join(random.choices(string.digits + 'ABCDEFGHJKLMNPQRTUWXY', k=10))
    body = {'slug': 'fin', 'subjectName': '冒烟入驻企业' + cc[-4:], 'creditCode': cc, 'subjectType': 'DATA_SERVICE', 'legalPerson': '张三',
            'contactName': '李四', 'contactPhone': '13800000001', 'contactEmail': 'smoke@example.com',
            'licenseOssIds': [5003], 'certOssIds': [5004], 'applyRole': 'SELLER', 'industryCodes': ['FIN'], 'capabilityDesc': '冒烟'}
    r = portal.post('/trustspace/portal/join/submit', {**body, 'creditCode': 'BAD'})
    ok('信用代码格式错误 → 拒绝', r.get('code') != 200)
    r = portal.post('/trustspace/portal/join/submit', {**body, 'licenseOssIds': []})
    ok('缺营业执照 → 拒绝', r.get('code') != 200)
    r = portal.post('/trustspace/portal/join/submit', {**body, 'industryCodes': ['FIN', 'CUL', 'MED', 'IND']})
    ok('行业超过 3 个 → 拒绝', r.get('code') != 200)
    r = portal.post('/trustspace/portal/join/submit', {**body, 'applyRole': 'HACKER'})
    ok('身份非法 → 拒绝', r.get('code') != 200)
    r = portal.post('/trustspace/portal/join/submit', body)
    ok('入驻提交成功', r.get('code') == 200 and r.get('data'), str(r)[:160])
    time.sleep(0.5)
    r2 = portal.post('/trustspace/portal/join/submit', body)
    ok('同主体重复提交 → 拒绝', r2.get('code') != 200)
    mine = portal.get('/trustspace/portal/join/mine', slug='fin')
    me = next((x for x in (mine.get('data') or []) if str(x['applyId']) == str(r.get('data'))), None)
    ok('我的申请可见且 PENDING + 编号 RZ + 附件 + 日志', me is not None and me['auditStatus'] == 'PENDING'
       and me['applyNo'].startswith('RZ') and len(me['qualifications']) == 2 and len(me['logs']) >= 1, str(mine)[:200])
    admin = Client(a.base, a.redis_pwd)
    admin.login('ts_admin', 'admin123')
    todos = admin.get('/trustspace/todo/list', endType='SPACE', spaceId=1001, limit=50)
    ok('管理员待办出现入驻审核', any(t.get('bizType') == 'PARTNER_APPLY' and t.get('bizId') == r.get('data') for t in (todos.get('data') or [])), str(todos)[:160])

    print(f'\n== 结果：PASS={S.PASS} FAIL={S.FAIL}')
    sys.exit(1 if S.FAIL else 0)


if __name__ == '__main__':
    main()
