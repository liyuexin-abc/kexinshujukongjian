#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W2 子空间门户浏览器级联调（Playwright / Chromium headless，结构复制 e2e_golden_sample.py）

链路：匿名遍历 7 个空间 home + trade（各一张截图，主色互不相同）→ fin / log 其余栏目 → 停用空间 chem 友好 404
      → fin 交易大厅筛选（数据产品 + 固定价）→ 产品详情 → 需求详情匿名「响应需求」留资提交
      → Header 栏目开关（ts_admin 经 P04 接口 PUT columnsJson 去掉「需求大厅」→ 匿名头部少一项 → 还原）
      → 移动端视口 375×812（home / trade / merchant 无横向滚动，各一张截图）
      → ts_seller 登录 → join 页 4 步表单（营业执照必传校验）→ 经接口以种子 OSS 提交 → 「我的申请」页签出现新记录 + 审批进度
      → ts_admin 登录 → /space/fin/home?preview=1 预览模式（预览条可见，config 请求带 preview=true）。
每步截图到 shots/w2/，收集 console error / 页面异常 / 失败请求，任一出现即判失败。
匿名段若出现 el-message-box（如「登录状态已过期」）直接判失败，不做兜底关闭。
用法：python3 e2e_w2_portal.py [--base http://localhost:5177] [--api http://localhost:8080] [--redis-pwd trustspace123]
前置：前端 dev server(5177) 与后端(8080) 已启动；沙盒无 MinIO，不做真实文件上传（FileUpload 组件保留，营业执照用种子 OSS 5003）。

版本：v3.0.0   创建：AI研发（W2）   日期：2026-12-11
修改记录：2026-12-12 AI研发（W2）去掉 dismiss_relogin 兜底；7 slug 走查；Header 栏目开关段；移动端段；preview=1 段；「我的申请」进度
"""
import argparse, json, os, random, string, sys, time
sys.path.insert(0, os.path.dirname(__file__))
from playwright.sync_api import sync_playwright
from smoke_space_flow import Client

SHOTS = os.path.join(os.path.dirname(__file__), 'shots', 'w2')
ERRORS = []
STEP = 0
PHASE = ['init']
SLUGS = ['fin', 'cul', 'med', 'ind', 'geo', 'met', 'log']
PAGES = ['home', 'trade', 'merchant', 'demand', 'about']
FIN_SPACE_ID = 1001


def shot(page, name):
    global STEP
    STEP += 1
    page.screenshot(path=os.path.join(SHOTS, f'{STEP:02d}_{name}.png'), full_page=True)


def goto(page, base, path, selector='.space-portal__main'):
    page.goto(base + path)
    page.wait_for_selector(selector, timeout=20000)
    page.wait_for_timeout(1200)
    # 不再兜底关闭弹窗：门户任何页面出现 el-message-box（如「登录状态已过期」）即判失败
    assert page.locator('.el-message-box').count() == 0, f'{path} 出现 el-message-box 弹窗'


def no_hscroll(page):
    return page.evaluate('document.documentElement.scrollWidth <= document.documentElement.clientWidth')


def login_ui(page, base, api, redis_pwd, user, pwd):
    """与 e2e_golden_sample 相同的登录方式（验证码直读 Redis）"""
    import subprocess
    page.goto(base + '/login')
    page.wait_for_selector('.login-form', timeout=20000)
    holder = {}
    page.on('response', lambda r: holder.update(uuid=r.json()['data']['uuid']) if '/auth/code' in r.url and r.status == 200 else None)
    page.reload()
    page.wait_for_timeout(1500)
    assert holder.get('uuid'), '未拿到验证码 uuid'
    code = subprocess.run(['redis-cli', '-a', redis_pwd, '--no-auth-warning', 'get', f"global:captcha_codes:{holder['uuid']}"], capture_output=True, text=True).stdout.strip().strip('"')
    inputs = page.locator('.login-form input')
    inputs.nth(0).fill(user)
    inputs.nth(1).fill(pwd)
    page.locator('.login-form input').filter(has_not=page.locator('[type=password]')).nth(1).fill(code)
    page.locator('.login-form button').first.click()
    page.wait_for_url(lambda u: '/login' not in u, timeout=20000)
    page.wait_for_timeout(800)


def attach_listeners(page):
    page.on('console', lambda m: ERRORS.append(f'[{PHASE[0]}][console.{m.type}] {m.text}') if m.type == 'error' else None)
    page.on('pageerror', lambda e: ERRORS.append(f'[{PHASE[0]}][pageerror] {e}'[:600]))
    page.on('response', lambda r: ERRORS.append(f'[{PHASE[0]}][http {r.status}] {r.url}') if r.status >= 400 and '/dev-api/' in r.url else None)


def portal_config_body(d):
    """由 GET /trustspace/space/portal/{id} 的返回拼 P04 PUT 请求体（只改 columnsJson，其它原样回写）"""
    body = {k: d.get(k) for k in ('portalTitle', 'logoOssId', 'themeColor', 'slogan', 'intro', 'recommendPartnerIds')}
    body['banners'] = [{'ossId': b.get('ossId'), 'title': b.get('title'), 'linkUrl': b.get('linkUrl')} for b in (d.get('banners') or [])]
    body['columnsJson'] = d.get('columnsJson')
    return body


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default='http://localhost:5177')
    ap.add_argument('--api', default='http://localhost:8080')
    ap.add_argument('--redis-pwd', default='trustspace123')
    a = ap.parse_args()
    os.makedirs(SHOTS, exist_ok=True)
    stamp = time.strftime('%H%M%S')

    with sync_playwright() as p:
        browser = p.chromium.launch()
        ctx = browser.new_context(viewport={'width': 1440, 'height': 900}, locale='zh-CN')
        page = ctx.new_page()
        attach_listeners(page)

        print('== 1. 匿名走查 7 个空间 home + trade（各一张截图）')
        colors = {}
        for slug in SLUGS:
            for col in ('home', 'trade'):
                PHASE[0] = f'{slug}-{col}'
                goto(page, a.base, f'/space/{slug}/{col}')
                assert page.locator('.sp-error').count() == 0, f'{slug}/{col} 渲染为错误页'
                assert page.locator('.sp-header__nav-item').count() >= 5, f'{slug}/{col} 头部栏目缺失'
                assert no_hscroll(page), f'{slug}/{col} 桌面端出现横向滚动'
                shot(page, f'{slug}_{col}')
            colors[slug] = page.evaluate("getComputedStyle(document.querySelector('.space-portal')).getPropertyValue('--sp-primary').trim()")
            print(f'   {slug}: home / trade 渲染正常，主色 {colors[slug]}')
        assert len(set(colors.values())) == len(SLUGS), f'7 个空间主色应互不相同：{colors}'

        print('== 1b. fin / log 其余栏目 + 停用空间')
        for slug in ('fin', 'log'):
            for col in PAGES[2:]:
                PHASE[0] = f'{slug}-{col}'
                goto(page, a.base, f'/space/{slug}/{col}')
                assert page.locator('.sp-error').count() == 0, f'{slug}/{col} 渲染为错误页'
                shot(page, f'{slug}_{col}')
        # 匿名 join 页应是登录引导而非表单
        PHASE[0] = 'join-anon'
        goto(page, a.base, '/space/fin/join')
        assert page.locator('.gate').count() == 1 and page.locator('.wizard').count() == 0, '匿名 join 应显示登录引导'
        PHASE[0] = 'disabled'
        goto(page, a.base, '/space/chem/home')
        assert page.locator('.sp-error').count() == 1, '停用空间应显示友好 404'
        shot(page, 'chem_disabled_404')
        print('   fin / log merchant / demand / about 正常；匿名 join 为登录引导；停用空间 chem → 友好 404')

        print('== 2. fin 交易大厅筛选 → 产品详情')
        PHASE[0] = 'trade-filter'
        goto(page, a.base, '/space/fin/trade')
        total_all = int(page.locator('.list__total b').inner_text())
        page.locator('.filter__opt', has_text='数据产品').first.click()
        page.wait_for_timeout(1200)
        page.locator('.filter__opt', has_text='固定价').first.click()
        page.wait_for_timeout(1200)
        total_f = int(page.locator('.list__total b').inner_text())
        assert 0 < total_f < total_all, f'筛选后应减少：{total_all} → {total_f}'
        assert 'objType=PRODUCT' in page.url and 'priceType=FIXED' in page.url, '筛选条件应同步到 URL'
        assert page.locator('.tcard__price.is-neg').count() == 0, '固定价筛选不应出现面议'
        shot(page, 'fin_trade_filtered')
        # 关键词无结果 → 空态 + 分页隐藏
        page.locator('.list__search input').first.fill(f'不存在的关键词{stamp}')
        page.keyboard.press('Enter')
        page.wait_for_timeout(1200)
        assert int(page.locator('.list__total b').inner_text()) == 0, '无结果关键词 total 应为 0'
        assert page.locator('.el-pagination').count() == 0, 'total=0 时分页应隐藏'
        shot(page, 'fin_trade_empty')
        print(f'   筛选 {total_all} → {total_f}，URL 已同步；无结果时分页隐藏')
        PHASE[0] = 'product'
        goto(page, a.base, '/space/fin/trade')
        page.locator('.tcard').first.click()
        page.wait_for_selector('.sp-detail__title', timeout=15000)
        page.wait_for_timeout(1000)
        assert '/trade/product/' in page.url
        page.locator('.el-tabs__item', has_text='客户评价').click()
        page.wait_for_timeout(500)
        shot(page, 'fin_product_detail')
        print('   产品详情：', page.locator('.sp-detail__title').inner_text())

        print('== 3. 需求详情匿名响应（留资）')
        PHASE[0] = 'demand-consult'
        goto(page, a.base, '/space/fin/demand')
        page.locator('.dcard').first.click()
        page.wait_for_selector('.sp-dd__title', timeout=15000)
        page.wait_for_timeout(800)
        before = page.locator('.kv__v', has_text='/').last.inner_text()
        page.locator('button', has_text='响应需求').click()
        page.wait_for_selector('.el-dialog', timeout=10000)
        dlg = page.locator('.el-dialog').last
        dlg.locator('.el-form-item', has_text='您的姓名').locator('input').fill('E2E 访客')
        dlg.locator('.el-form-item', has_text='手机号').locator('input').fill('13900001234')
        dlg.locator('textarea').fill('E2E 自动化：我方具备匹配的数据产品与隐私计算能力，希望响应该需求。')
        shot(page, 'fin_demand_consult_dialog')
        dlg.locator('button', has_text='提交咨询').click()
        page.wait_for_timeout(1500)
        assert page.locator('.el-dialog:visible').count() == 0, '咨询提交后弹窗应关闭'
        after = page.locator('.kv__v', has_text='/').last.inner_text()
        assert after != before, f'响应数应 +1：{before} → {after}'
        shot(page, 'fin_demand_responded')
        print(f'   匿名响应成功，浏览/响应 {before} → {after}')

        print('== 4. Header 栏目开关（P04 columnsJson → 匿名头部）')
        PHASE[0] = 'header-toggle'
        admin = Client(a.api, a.redis_pwd)
        admin.login('ts_admin', 'admin123')
        cfg = admin.get(f'/trustspace/space/portal/{FIN_SPACE_ID}')['data']
        orig_cols = cfg['columnsJson']
        body = portal_config_body(cfg)
        nav_before = page.locator('.sp-header__nav-item')
        goto(page, a.base, '/space/fin/home')
        n0 = page.locator('.sp-header__nav-item').count()
        assert page.locator('.sp-header__nav-item', has_text='需求大厅').count() == 1
        try:
            body['columnsJson'] = json.dumps([c for c in json.loads(orig_cols) if c['code'] != 'demand'], ensure_ascii=False)
            r = admin.put(f'/trustspace/space/portal/{FIN_SPACE_ID}', body)
            assert r.get('code') == 200, f'P04 PUT 失败：{r}'
            goto(page, a.base, '/space/fin/home')
            n1 = page.locator('.sp-header__nav-item').count()
            assert n1 == n0 - 1 and page.locator('.sp-header__nav-item', has_text='需求大厅').count() == 0, f'关闭栏目后头部应少一项：{n0} → {n1}'
            shot(page, 'fin_header_without_demand')
        finally:
            body['columnsJson'] = orig_cols
            r = admin.put(f'/trustspace/space/portal/{FIN_SPACE_ID}', body)
            assert r.get('code') == 200, f'还原 columnsJson 失败：{r}'
        goto(page, a.base, '/space/fin/home')
        assert page.locator('.sp-header__nav-item').count() == n0, '还原后头部栏目数应恢复'
        print(f'   关闭「需求大厅」后头部 {n0} → {n1}，已还原')

        print('== 5. 移动端视口 375×812（无横向滚动）')
        mctx = browser.new_context(viewport={'width': 375, 'height': 812}, device_scale_factor=2, is_mobile=True, has_touch=True, locale='zh-CN')
        mpage = mctx.new_page()
        attach_listeners(mpage)
        for col in ('home', 'trade', 'merchant', 'demand', 'join'):
            PHASE[0] = f'mobile-{col}'
            goto(mpage, a.base, f'/space/fin/{col}')
            assert no_hscroll(mpage), f'移动端 fin/{col} 出现横向滚动'
            assert mpage.locator('.sp-header__nav-item').count() >= 5, '移动端头部栏目应保留（横向滚动）'
            shot(mpage, f'mobile_fin_{col}')
        mctx.close()
        print('   home / trade / merchant / demand / join 均无横向滚动')

        print('== 6. ts_seller 登录 → 入驻申请')
        PHASE[0] = 'login-seller'
        login_ui(page, a.base, a.api, a.redis_pwd, 'ts_seller', 'admin123')
        PHASE[0] = 'join'
        goto(page, a.base, '/space/fin/join')
        assert page.locator('.wizard').count() == 1, '登录后应显示 4 步表单'
        cc = '91140100' + ''.join(random.choices(string.digits + 'ABCDEFGHJKLMNPQRTUWXY', k=10))
        f = page.locator('.wizard__form')
        f.locator('.el-form-item', has_text='主体名称').locator('input').fill(f'E2E 入驻企业 {stamp}')
        f.locator('.el-form-item', has_text='统一社会信用代码').locator('input').fill(cc)
        f.locator('.el-form-item', has_text='主体类型').locator('.el-select').click()
        page.locator('.el-select-dropdown:visible .el-select-dropdown__item', has_text='数据服务商').first.click()
        f.locator('.el-form-item', has_text='法定代表人').locator('input').fill('张三')
        f.locator('.el-form-item', has_text='联系人').locator('input').fill('李四')
        f.locator('.el-form-item', has_text='联系电话').locator('input').fill('13800000002')
        f.locator('.el-form-item', has_text='联系邮箱').locator('input').fill('e2e@example.com')
        shot(page, 'join_step1')
        page.locator('.wizard__ops button', has_text='下一步').click()
        page.wait_for_timeout(600)
        assert page.locator('.el-step__title.is-process').inner_text().strip() == '资质上传', '应进入第 2 步'
        assert page.locator('.upload-tip').count() == 1, '第 2 步应显示上传失败排查提示'
        shot(page, 'join_step2_upload')
        # 营业执照必传校验：不上传直接下一步应被拦截
        page.locator('.wizard__ops button', has_text='下一步').click()
        page.wait_for_timeout(500)
        assert page.locator('.el-form-item__error', has_text='请上传营业执照').count() == 1, '缺营业执照应提示'
        print('   第 1 步校验通过，第 2 步营业执照必传校验生效，上传提示可见')
        # 沙盒无 MinIO，不做真实上传：营业执照以种子 OSS 5003 经接口提交，页面核对「我的申请」记录与进度
        api = Client(a.api, a.redis_pwd)
        api.login('ts_seller', 'admin123')
        r = api.post('/trustspace/portal/join/submit', {
            'slug': 'fin', 'subjectName': f'E2E 入驻企业 {stamp}', 'creditCode': cc, 'subjectType': 'DATA_SERVICE', 'legalPerson': '张三',
            'contactName': '李四', 'contactPhone': '13800000002', 'contactEmail': 'e2e@example.com', 'licenseOssIds': [5003],
            'applyRole': 'SELLER', 'industryCodes': ['FIN'], 'capabilityDesc': 'E2E 自动化'})
        assert r.get('code') == 200, f'入驻提交失败：{r}'
        PHASE[0] = 'join-mine'
        goto(page, a.base, '/space/fin/join')
        page.locator('[data-testid=join-tab-mine]').click()
        page.wait_for_timeout(1000)
        assert page.locator('[data-testid=join-mine]').is_visible(), '点击「我的申请」页签应显示记录区'
        prog = page.locator('[data-testid=join-progress]')
        assert prog.count() == 1 and f'E2E 入驻企业 {stamp}' in prog.inner_text() and '审核中' in prog.inner_text(), '进度卡应展示最新申请且为审核中'
        assert prog.locator('.el-step__title.is-process', has_text='运营审核').count() == 1, '进度应停在「运营审核」'
        row = page.locator('.mine .el-table__row', has_text=f'E2E 入驻企业 {stamp}')
        assert row.count() == 1 and '审核中' in row.inner_text(), '「我的入驻申请」应出现新记录且为审核中'
        shot(page, 'join_mine_progress')
        # ?tab=mine 直达
        goto(page, a.base, '/space/fin/join?tab=mine')
        assert page.locator('[data-testid=join-progress]').is_visible(), '?tab=mine 应直达「我的申请」'
        print('   入驻申请已提交，「我的申请」显示记录与进度：', row.locator('td').first.inner_text())

        print('== 7. ts_admin 预览模式 ?preview=1')
        PHASE[0] = 'login-admin'
        page.goto(a.base + '/login')  # 切换账号：清 token 后重新登录
        page.evaluate("localStorage.clear(); document.cookie.split(';').forEach(c => document.cookie = c.replace(/^ +/, '').replace(/=.*/, '=;expires=' + new Date(0).toUTCString() + ';path=/'))")
        login_ui(page, a.base, a.api, a.redis_pwd, 'ts_admin', 'admin123')
        PHASE[0] = 'preview'
        preview_reqs = []
        page.on('request', lambda rq: preview_reqs.append(rq.url) if '/trustspace/portal/fin/config' in rq.url and 'preview=true' in rq.url else None)
        goto(page, a.base, '/space/fin/home?preview=1')
        assert page.locator('[data-testid=portal-preview-bar]').is_visible(), '预览模式应显示预览条'
        assert preview_reqs, 'preview=1 应以 preview=true 请求门户配置'
        assert page.locator('.sp-error').count() == 0
        shot(page, 'fin_home_preview')
        # 预览条「退出预览」→ 普通模式
        page.locator('.sp-preview-bar__exit').click()
        page.wait_for_selector('.space-portal__main', timeout=20000)
        page.wait_for_timeout(1200)
        assert 'preview' not in page.url and page.locator('[data-testid=portal-preview-bar]').count() == 0, '退出预览后应回到普通模式'
        # 匿名带 preview=1 不应出现预览条
        actx = browser.new_context(viewport={'width': 1440, 'height': 900}, locale='zh-CN')
        apage = actx.new_page()
        attach_listeners(apage)
        PHASE[0] = 'preview-anon'
        goto(apage, a.base, '/space/fin/home?preview=1')
        assert apage.locator('[data-testid=portal-preview-bar]').count() == 0, '匿名 preview=1 不应显示预览条'
        actx.close()
        print(f'   预览条可见，config 请求 {len(preview_reqs)} 次带 preview=true；退出预览正常；匿名忽略 preview')
        browser.close()

    noise = ('favicon', 'sse', '/resource/sse', 'unreadCount')
    real = [e for e in ERRORS if not any(n in e for n in noise)]
    print(f'\n== 步骤 {STEP} 张截图 → {SHOTS}')
    print('== 控制台/请求异常：', len(real))
    for e in real[:30]:
        print('  ', e[:300])
    sys.exit(1 if real else 0)


if __name__ == '__main__':
    main()
