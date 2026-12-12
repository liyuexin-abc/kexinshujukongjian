#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W3 生态管理 浏览器级联调（Playwright / Chromium headless）

用途：
  在真实浏览器中跑通 W3 第 1 轮核心链路：
    1. ts_manager1 登录 → P14 页面「录入入驻申请」代填（招商渠道，含营业执照资质）→ 提交审核
    2. ts_admin 登录 → P14 列表看到待审核 → 审核弹窗：预览资质（留痕）→ 选初始分级 CORE → 审核通过
    3. 列表状态变「已通过」→ 详情显示伙伴编号 HB-FIN-xxxxx
    4. 回到 ts_manager1：顶栏消息角标未读 ≥ 1（审核结果 AUDIT_RESULT 站内消息）
  每步截图到 shots/w3/，收集 console error / 页面异常 / 失败请求，任一出现即判失败。
  （任务协同 P20 部分待第 2 轮后端落地后追加）
用法：python3 e2e_w3_eco.py [--base http://localhost:5177] [--redis-pwd trustspace123]
前置：前端 dev server(5177) 与后端(8080) 已启动；验证码通过 redis-cli 直读。

版本：v2.0.0-m1   创建：AI研发(W3)   日期：2026-12-11
"""
import argparse, os, random, subprocess, sys, time
from playwright.sync_api import sync_playwright

SHOTS = os.path.join(os.path.dirname(__file__), 'shots', 'w3')
ERRORS = []
STEP = 0
PHASE = ['init']


def shot(page, name):
    global STEP
    STEP += 1
    os.makedirs(SHOTS, exist_ok=True)
    page.screenshot(path=os.path.join(SHOTS, f'{STEP:02d}_{name}.png'), full_page=True)


def captcha_code(redis_pwd, uuid):
    auth = ['-a', redis_pwd, '--no-auth-warning'] if redis_pwd else []
    return subprocess.run(['redis-cli', *auth, 'get', f'global:captcha_codes:{uuid}'], capture_output=True, text=True).stdout.strip().strip('"')


def login(page, base, redis_pwd, user, pwd):
    page.goto(base + '/login')
    page.wait_for_selector('input[placeholder*="账号"], input[placeholder*="用户名"], .login-form', timeout=20000)
    uuid_holder = {}

    def on_resp(resp):
        if '/auth/code' in resp.url and resp.status == 200:
            try:
                uuid_holder['uuid'] = resp.json()['data']['uuid']
            except Exception:
                pass
    page.on('response', on_resp)
    page.reload()
    page.wait_for_timeout(1500)
    assert uuid_holder.get('uuid'), '未拿到验证码 uuid'
    code = captcha_code(redis_pwd, uuid_holder['uuid'])
    inputs = page.locator('.login-form input')
    inputs.nth(0).fill(user)
    inputs.nth(1).fill(pwd)
    page.locator('.login-form input').filter(has_not=page.locator('[type=password]')).nth(1).fill(code)
    shot(page, f'login_{user}')
    page.locator('.login-form button').first.click()
    page.wait_for_url(lambda u: '/login' not in u, timeout=20000)
    page.wait_for_timeout(1000)


def logout(page, base):
    page.context.clear_cookies()
    page.evaluate("localStorage.clear(); sessionStorage.clear();")
    page.goto(base + '/portal/home')


def set_space(page, space_id='1001'):
    """确保 X-Space-Id 指向 FIN 空间（store 持久化键）"""
    page.evaluate(f"localStorage.setItem('ts-current-space-id', '\"{space_id}\"')")


def fill_item(dlg, label, value, kind='input'):
    item = dlg.locator('.el-form-item', has_text=label).first
    item.locator('textarea' if kind == 'textarea' else 'input').first.fill(value)


def select_item(page, dlg, label, option_text):
    dlg.locator('.el-form-item', has_text=label).first.locator('.el-select').first.click()
    page.wait_for_timeout(300)
    page.locator('.el-select-dropdown:visible .el-select-dropdown__item', has_text=option_text).first.click()
    page.wait_for_timeout(200)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default='http://localhost:5177')
    ap.add_argument('--redis-pwd', default=os.environ.get('TS_REDIS_PASSWORD', 'trustspace123'))
    a = ap.parse_args()
    suffix = time.strftime('%H%M%S')
    name = f'E2E生态科技{suffix}'
    credit = '91140' + ''.join(random.choices('0123456789ABCDEFGHJKLMNPQRTUWXY', k=13))

    with sync_playwright() as p:
        browser = p.chromium.launch()
        ctx = browser.new_context(viewport={'width': 1440, 'height': 900}, locale='zh-CN')
        page = ctx.new_page()
        page.on('console', lambda m: ERRORS.append(f'[{PHASE[0]}][console.{m.type}] {m.text}') if m.type == 'error' else None)
        page.on('pageerror', lambda e: ERRORS.append(f'[{PHASE[0]}][pageerror] {e} | {getattr(e, "stack", "")}'[:600]))
        page.on('response', lambda r: ERRORS.append(f'[{PHASE[0]}][http {r.status}] {r.url}') if r.status >= 400 and '/dev-api/' in r.url else None)

        PHASE[0] = 'login-mgr'
        print('== 1. 客户经理登录并代填入驻申请')
        login(page, a.base, a.redis_pwd, 'ts_manager1', 'admin123')
        set_space(page)
        PHASE[0] = 'entry-create'
        page.goto(a.base + '/space-admin/eco/entry?action=create')
        page.wait_for_selector('.el-dialog', timeout=20000)
        page.wait_for_timeout(800)
        shot(page, 'entry_dialog')
        dlg = page.locator('.el-dialog').last
        fill_item(dlg, '主体名称', name)
        fill_item(dlg, '信用代码', credit)
        select_item(page, dlg, '主体类型', '数据服务商')
        select_item(page, dlg, '申请身份', '服务商')
        select_item(page, dlg, '所属行业', '金融')
        page.keyboard.press('Escape')
        fill_item(dlg, '法定代表人', 'E2E法人')
        fill_item(dlg, '注册地址', '太原市小店区 E2E 路 1 号')
        fill_item(dlg, '能力描述', 'E2E 自动化联调代填，可删除。', 'textarea')
        fill_item(dlg, '联系人', 'E2E联系人')
        fill_item(dlg, '联系电话', '13900009999')
        fill_item(dlg, '联系邮箱', f'e2e{suffix}@test.cn')
        # 资质表格首行默认营业执照，填证书编号与有效期
        qrow = dlg.locator('.el-table__row').first
        qrow.locator('input').nth(1).fill('E2E' + suffix)
        qrow.locator('input').nth(2).fill('山西省市场监督管理局')
        qrow.locator('.el-date-editor input').fill('2030-12-31')
        page.keyboard.press('Escape')
        shot(page, 'entry_filled')
        dlg.locator('button', has_text='提交审核').click()
        page.wait_for_timeout(1800)
        shot(page, 'entry_submitted')
        assert page.locator('.el-table', has_text=name).count() > 0, '列表中未出现新申请'
        row = page.locator('.el-table__row', has_text=name).first
        assert '审核中' in row.inner_text(), '新申请状态不是审核中'
        print('   申请已提交:', name)

        PHASE[0] = 'login-admin'
        print('== 2. 管理员登录审核通过')
        logout(page, a.base)
        login(page, a.base, a.redis_pwd, 'ts_admin', 'admin123')
        set_space(page)
        PHASE[0] = 'audit'
        page.goto(a.base + '/space-admin/eco/entry')
        page.wait_for_selector('.el-table', timeout=20000)
        page.wait_for_timeout(800)
        page.locator('.query-card input').first.fill(name)
        page.locator('.query-card button', has_text='查询').click()
        page.wait_for_timeout(1000)
        row = page.locator('.el-table__row', has_text=name).first
        assert row.count(), '管理员列表未看到申请'
        row.locator('button', has_text='审核').click()
        page.wait_for_selector('.el-dialog .el-steps', timeout=10000)
        page.wait_for_timeout(500)
        shot(page, 'audit_dialog')
        adlg = page.locator('.el-dialog').last
        adlg.locator('button', has_text='预览').click()
        page.wait_for_timeout(800)
        shot(page, 'audit_qual_preview')
        select_item(page, adlg, '初始分级', '核心')
        adlg.locator('textarea').fill('E2E 联调通过')
        adlg.locator('button', has_text='审核通过').click()
        page.wait_for_timeout(400)
        page.locator('.el-message-box button', has_text='确定').click()
        page.wait_for_timeout(1800)
        shot(page, 'audit_done')
        page.locator('.query-card button', has_text='查询').click()
        page.wait_for_timeout(1000)
        row = page.locator('.el-table__row', has_text=name).first
        assert '已通过' in row.inner_text(), '审核后状态不是已通过'
        print('   审核通过')

        PHASE[0] = 'detail'
        print('== 3. 详情显示伙伴编号')
        row.locator('button', has_text='详情').click()
        page.wait_for_selector('.el-dialog .el-steps', timeout=10000)
        page.wait_for_timeout(600)
        shot(page, 'detail_partner_no')
        txt = page.locator('.el-dialog').last.inner_text()
        assert 'HB-FIN-' in txt, '详情未显示 HB-FIN 伙伴编号'
        partner_no = txt[txt.index('HB-FIN-'):txt.index('HB-FIN-') + 12]
        print('   伙伴编号:', partner_no)
        page.locator('.el-dialog').last.locator('button', has_text='关闭').click()

        PHASE[0] = 'message'
        print('== 4. 代填人消息角标')
        logout(page, a.base)
        login(page, a.base, a.redis_pwd, 'ts_manager1', 'admin123')
        page.goto(a.base + '/space-admin/eco/entry')
        page.wait_for_selector('.el-table', timeout=20000)
        page.wait_for_timeout(1500)
        shot(page, 'mgr_badge')
        badge = page.locator('.navbar .el-badge__content, .navbar .el-badge sup')
        unread = 0
        if badge.count():
            t = badge.first.inner_text().strip()
            unread = int(t) if t.isdigit() else (99 if t else 0)
        # 角标受 30s 节流，以 API 为准兜底
        api = page.evaluate("""async () => { const r = await fetch('/dev-api/trustspace/message/unreadCount', {headers: {Authorization: 'Bearer ' + JSON.parse(localStorage.getItem('Admin-Token') || 'null') || '', clientid: 'e5cd7e4891bf95d1d19206ce24a7b32e'}}); return (await r.json()).data; }""") if not unread else unread
        print('   未读数：', unread or api)
        assert (unread or api or 0) >= 1, '代填人未收到审核结果消息'
        browser.close()

    noise = ('favicon', 'sse', '/resource/sse')
    real = [e for e in ERRORS if not any(n in e for n in noise)]
    print('\n== 控制台/请求异常：', len(real))
    for e in real[:30]:
        print('  ', e[:300])
    if ERRORS and not real:
        print('  （仅已知噪音：', len(ERRORS), '条，已忽略）')
    print('== 步骤：', STEP, '截图 →', SHOTS)
    sys.exit(1 if real else 0)


if __name__ == '__main__':
    main()
