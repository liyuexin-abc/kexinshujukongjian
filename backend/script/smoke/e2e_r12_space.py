#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — R12 WC 行业空间模块迁入 DataTradePlatform 浏览器级联调（Playwright / Chromium headless，复制 e2e_w1_shelf 结构）

用途：
  在一期 Platform 工程（5174）内，ts_admin 登录（走 /dev-api → 8080 二期后端，同框架）后沿一期菜单进入迁入页面：
    1. 空间列表 /space-admin/space/overview（SpaceShell 顶条 .ts-space-bar 可见 + 空间下拉可切换）
    2. 运营中心 /space-admin/space/operation-center（切换空间后概览卡刷新）
    3. 上架管理 /space-admin/shelf/manage（发起上架 → 候选弹窗打开 / 关闭；在架行 → 下架弹窗打开 / 关闭）
    4. 门户配置 /space-admin/space/portal-config
    5. 经营分析 /space-admin/analysis/cockpit；5b. 顶条消息铃铛 → /space-admin/eco/message
  另对 5 个二级目录（space / shelf / reslib / eco / analysis）各进入 1 页断言 SpaceShell 空间切换器均可用。
  每步截图到 shots/r12_space/，收集 console error / 页面异常 / 失败请求（/dev-api/ 与 /ts-api/），任一出现即判失败。只读链路，无脏数据，可重复运行。
前置：pnpm dev:platform(5174) 与后端(8080) 已启动；项目库已导入 04_menu_role.sql（WB 的一期库菜单合入前过渡）；验证码经 redis-cli 直读。
用法：python3 e2e_r12_space.py [--base http://localhost:5174] [--redis-pwd trustspace123]

版本：v2.0.0-r12   创建：AI研发（WC）   日期：2026-12-15
"""
import argparse
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from e2e_golden_sample import ERRORS, PHASE  # noqa: E402
import e2e_golden_sample as golden  # noqa: E402
from playwright.sync_api import sync_playwright  # noqa: E402

SHOTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'shots', 'r12_space')
# 一期外壳（不可改）在沙盒无一期后端时的已知噪音：Navbar StationMessageCenter 调一期 /data-trade/message/unread-count，
# 二期 dev shim 未提供 → console.error('[未读消息数获取失败]')。与迁入页面无关，白名单忽略；shim 补齐后可删（已报架构师）。
IGNORE_PATTERNS = ['favicon', '[未读消息数获取失败]']
ROOT = '/space-admin'
# 5 个二级目录各取 1 页：验收「SpaceShell 在 5 个二级目录下均正常切换空间」
SHELL_PAGES = [
    ('space', '/space/overview', '空间列表'),
    ('shelf', '/shelf/manage', '上架管理'),
    ('reslib', '/reslib/resource', '数据资源目录'),
    ('eco', '/eco/partner', '伙伴档案'),
    ('analysis', '/analysis/cockpit', '生态经营总览'),
]


def login(page, base, redis_pwd, user, pwd):
    """一期 Platform 登录页（账号 / 手机双页签，手机页签输入隐藏）：按 placeholder 定位，验证码经 redis-cli 直读；
    golden 的 login 按序号填 input，在 Platform 上会错位（第 2 轮实测）。"""
    holder = {}

    def on_resp(resp):
        if '/auth/code' in resp.url and resp.status == 200:
            try:
                holder['uuid'] = resp.json()['data']['uuid']
            except Exception:
                pass
    page.on('response', on_resp)
    page.goto(base + '/login')
    page.wait_for_selector('.login-form', timeout=20000)
    for _ in range(40):
        if holder.get('uuid'):
            break
        page.wait_for_timeout(250)
    assert holder.get('uuid'), '未拿到验证码 uuid'
    code = subprocess.run(['redis-cli', '-a', redis_pwd, '--no-auth-warning', 'get', f"global:captcha_codes:{holder['uuid']}"],
                          capture_output=True, text=True).stdout.strip().strip('"')
    form = page.locator('.login-form')
    form.locator('input[placeholder="请输入您的账号"]').fill(user)
    form.locator('input[placeholder="请输入您的密码"]').fill(pwd)
    form.locator('input[placeholder="请输入验证码"]:visible').fill(code)
    shot(page, f'login_{user}')
    form.locator('button', has_text='登录').first.click()
    page.wait_for_url(lambda u: '/login' not in u, timeout=20000)
    page.wait_for_timeout(1000)


def shot(page, name):
    golden.STEP += 1
    page.screenshot(path=os.path.join(SHOTS, f'{golden.STEP:02d}_{name}.png'), full_page=True)


def goto(page, base, path):
    page.goto(base + ROOT + path)
    page.wait_for_selector('.ts-space-bar', timeout=20000)
    page.wait_for_timeout(1200)


def assert_shell_switch(page, tag):
    """SpaceShell：顶条可见；有 ≥2 个空间时切换到另一个空间并断言徽标文字变化，再切回。"""
    bar = page.locator('.ts-space-bar')
    assert bar.count() == 1, f'[{tag}] SpaceShell 顶条未渲染'
    switch = bar.locator('.ts-space-bar__switch')
    if not switch.count():
        print(f'   [{tag}] 当前账号无可切换空间，跳过切换断言')
        return
    before = switch.inner_text().strip()
    switch.click()
    page.wait_for_timeout(300)
    items = page.locator('.el-dropdown-menu:visible .el-dropdown-menu__item:not(.is-current)')
    if items.count() == 0:
        page.keyboard.press('Escape')
        print(f'   [{tag}] 仅 1 个空间，跳过切换断言')
        return
    items.first.click()
    page.wait_for_timeout(1200)
    after = switch.inner_text().strip()
    assert after != before, f'[{tag}] 切换空间后徽标未变化：{before} → {after}'
    shot(page, f'{tag}_switched')
    # 切回原空间，保证各步起点一致
    switch.click()
    page.wait_for_timeout(300)
    page.locator('.el-dropdown-menu:visible .el-dropdown-menu__item', has_text=before.replace('（当前）', '').strip()[:6]).first.click()
    page.wait_for_timeout(800)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default='http://localhost:5174')
    ap.add_argument('--redis-pwd', default='trustspace123')
    a = ap.parse_args()
    os.makedirs(SHOTS, exist_ok=True)
    golden.SHOTS = SHOTS

    with sync_playwright() as p:
        browser = p.chromium.launch()
        ctx = browser.new_context(viewport={'width': 1440, 'height': 900}, locale='zh-CN')
        page = ctx.new_page()
        page.on('console', lambda m: ERRORS.append(f'[{PHASE[0]}][console.{m.type}] {m.text}') if m.type == 'error' else None)
        page.on('pageerror', lambda e: ERRORS.append(f'[{PHASE[0]}][pageerror] {e}'[:600]))
        page.on('response', lambda r: ERRORS.append(f'[{PHASE[0]}][http {r.status}] {r.url}')
                if r.status >= 400 and ('/dev-api/' in r.url or '/ts-api/' in r.url) else None)

        PHASE[0] = 'login'
        print('== 0. ts_admin 登录一期 Platform')
        login(page, a.base, a.redis_pwd, 'ts_admin', 'admin123')

        PHASE[0] = 'overview'
        print('== 1. 空间列表 + SpaceShell 切换')
        goto(page, a.base, '/space/overview')
        page.wait_for_selector('.el-table', timeout=20000)
        shot(page, 'space_overview')
        assert_shell_switch(page, 'overview')

        PHASE[0] = 'opcenter'
        print('== 2. 运营中心')
        goto(page, a.base, '/space/operation-center')
        page.wait_for_selector('.ts-card', timeout=20000)
        shot(page, 'operation_center')
        assert_shell_switch(page, 'opcenter')

        PHASE[0] = 'shelf'
        print('== 3. 上架管理：候选弹窗 / 下架弹窗')
        goto(page, a.base, '/shelf/manage')
        page.wait_for_selector('.el-table', timeout=20000)
        shot(page, 'shelf_manage')
        btn = page.locator('button', has_text='发起上架').first
        if btn.count():
            btn.click()
            page.wait_for_selector('.el-dialog:visible', timeout=10000)
            page.wait_for_timeout(800)
            shot(page, 'shelf_candidate_dialog')
            page.locator('.el-dialog:visible .el-dialog__headerbtn').first.click()
            page.wait_for_timeout(400)
        off = page.locator('.el-table__row button, .el-table__row .el-link', has_text='下架').first
        if off.count():
            off.click()
            page.wait_for_selector('.el-dialog:visible', timeout=10000)
            page.wait_for_timeout(500)
            shot(page, 'shelf_off_dialog')
            page.locator('.el-dialog:visible .el-dialog__headerbtn').first.click()
            page.wait_for_timeout(400)
        else:
            print('   当前空间无在架记录，跳过下架弹窗')

        PHASE[0] = 'portal-config'
        print('== 4. 门户配置')
        goto(page, a.base, '/space/portal-config')
        page.wait_for_selector('.el-form', timeout=20000)
        shot(page, 'portal_config')

        PHASE[0] = 'cockpit'
        print('== 5. 经营分析')
        goto(page, a.base, '/analysis/cockpit')
        page.wait_for_timeout(1500)
        shot(page, 'cockpit')

        PHASE[0] = 'msg-bell'
        print('== 5b. SpaceShell 未读消息入口 → 消息中心')
        page.locator('.ts-space-bar__msg').click()
        page.wait_for_url(lambda u: u.endswith(ROOT + '/eco/message'), timeout=10000)
        page.wait_for_selector('.ts-space-bar', timeout=10000)
        page.wait_for_timeout(800)
        shot(page, 'msg_center_via_bell')

        PHASE[0] = 'shell-5dirs'
        print('== 6. 5 个二级目录 SpaceShell 切换')
        for tag, path, title in SHELL_PAGES:
            goto(page, a.base, path)
            assert_shell_switch(page, tag)
            print(f'   {title} ✓')

        browser.close()

    real = [e for e in ERRORS if not any(k in e for k in IGNORE_PATTERNS)]
    ignored = len(ERRORS) - len(real)
    if ignored:
        print(f'（已忽略一期外壳已知噪音 {ignored} 条：{IGNORE_PATTERNS[1:]}）')
    print(f'\n步骤 {golden.STEP}，异常 {len(real)}，截图目录 {SHOTS}')
    for e in real:
        print('  ', e)
    sys.exit(1 if real else 0)


if __name__ == '__main__':
    main()
