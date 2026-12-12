#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W2 子空间门户浏览器级联调（Playwright / Chromium headless，结构复制 e2e_golden_sample.py）

链路：匿名访问 fin / log 两个空间的 home / trade / merchant / demand / about（截图）→ fin 交易大厅筛选一次（数据产品 + 固定价）
      → 产品详情 → 需求详情匿名「响应需求」留资提交 → ts_seller 登录后进入 join 页（4 步表单，营业执照 FileUpload）
      → 入驻提交（OSS 上传权限未开通前由脚本经接口提交，页面核对「我的入驻申请」出现新编号）。
每步截图到 shots/w2/，收集 console error / 页面异常 / 失败请求，任一出现即判失败。
用法：python3 e2e_w2_portal.py [--base http://localhost:5177] [--api http://localhost:8080] [--redis-pwd trustspace123]
前置：前端 dev server(5177) 与后端(8080) 已启动。
注意：匿名访问依赖 permission.ts 白名单覆盖 /space/** 多级路径（见 W2 回报【需架构师】）。

版本：v2.0.0-m1   创建：AI研发（W2）   日期：2026-12-11
"""
import argparse, os, random, string, sys, time
sys.path.insert(0, os.path.dirname(__file__))
from playwright.sync_api import sync_playwright
from smoke_space_flow import Client

SHOTS = os.path.join(os.path.dirname(__file__), 'shots', 'w2')
ERRORS = []
STEP = 0
PHASE = ['init']
SLUGS = ['fin', 'log']
PAGES = ['home', 'trade', 'merchant', 'demand', 'about']


def shot(page, name):
    global STEP
    STEP += 1
    page.screenshot(path=os.path.join(SHOTS, f'{STEP:02d}_{name}.png'), full_page=True)


def dismiss_relogin(page):
    """公共 store 匿名调用 /trustspace/space/effective 触发「登录状态已过期」弹窗（已报架构师），不影响门户渲染，关闭即可"""
    box = page.locator('.el-message-box')
    if box.count():
        btn = box.locator('button', has_text='取消')
        if btn.count():
            btn.click()
            page.wait_for_timeout(300)


def goto(page, base, path, selector='.space-portal__main'):
    page.goto(base + path)
    page.wait_for_selector(selector, timeout=20000)
    page.wait_for_timeout(1200)
    dismiss_relogin(page)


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
        page.on('console', lambda m: ERRORS.append(f'[{PHASE[0]}][console.{m.type}] {m.text}') if m.type == 'error' else None)
        page.on('pageerror', lambda e: ERRORS.append(f'[{PHASE[0]}][pageerror] {e}'[:600]))
        page.on('response', lambda r: ERRORS.append(f'[{PHASE[0]}][http {r.status}] {r.url}') if r.status >= 400 and '/dev-api/' in r.url else None)

        print('== 1. 匿名遍历 fin / log 五个栏目')
        colors = set()
        for slug in SLUGS:
            for col in PAGES:
                PHASE[0] = f'{slug}-{col}'
                goto(page, a.base, f'/space/{slug}/{col}')
                assert page.locator('.sp-error').count() == 0, f'{slug}/{col} 渲染为错误页'
                shot(page, f'{slug}_{col}')
            color = page.evaluate("getComputedStyle(document.querySelector('.space-portal')).getPropertyValue('--sp-primary').trim()")
            colors.add(color)
            print(f'   {slug}: 5 页渲染正常，主色 {color}')
        assert len(colors) == 2, '两个空间主色应不同'
        PHASE[0] = 'disabled'
        goto(page, a.base, '/space/chem/home')
        assert page.locator('.sp-error').count() == 1, '停用空间应显示友好 404'
        shot(page, 'chem_disabled_404')
        print('   停用空间 chem → 友好 404')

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
        print(f'   筛选 {total_all} → {total_f}，URL 已同步')
        PHASE[0] = 'product'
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

        print('== 4. ts_seller 登录 → 入驻申请')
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
        shot(page, 'join_step2_upload')
        # 营业执照必传校验：不上传直接下一步应被拦截
        page.locator('.wizard__ops button', has_text='下一步').click()
        page.wait_for_timeout(500)
        assert page.locator('.el-form-item__error', has_text='请上传营业执照').count() == 1, '缺营业执照应提示'
        print('   第 1 步校验通过，第 2 步营业执照必传校验生效')
        # 门户角色（ts_seller）暂无 system:oss:upload 权限（已报架构师），营业执照以种子 OSS 经接口提交，页面核对记录
        api = Client(a.api, a.redis_pwd)
        api.login('ts_seller', 'admin123')
        r = api.post('/trustspace/portal/join/submit', {
            'slug': 'fin', 'subjectName': f'E2E 入驻企业 {stamp}', 'creditCode': cc, 'subjectType': 'DATA_SERVICE', 'legalPerson': '张三',
            'contactName': '李四', 'contactPhone': '13800000002', 'contactEmail': 'e2e@example.com', 'licenseOssIds': [5003],
            'applyRole': 'SELLER', 'industryCodes': ['FIN'], 'capabilityDesc': 'E2E 自动化'})
        assert r.get('code') == 200, f'入驻提交失败：{r}'
        PHASE[0] = 'join-mine'
        goto(page, a.base, '/space/fin/join')
        row = page.locator('.mine .el-table__row', has_text=f'E2E 入驻企业 {stamp}')
        assert row.count() == 1 and '审核中' in row.inner_text(), '「我的入驻申请」应出现新记录且为审核中'
        shot(page, 'join_mine_pending')
        print('   入驻申请已提交并在「我的入驻申请」可见：', row.locator('td').first.inner_text())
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
