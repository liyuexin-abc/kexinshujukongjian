#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W4 需求域浏览器级联调（Playwright / Chromium headless）

用途：
  在真实浏览器中跑通：ts_manager1 登录 → P02 需求库录入客户需求（进入待认领）→ 列表认领 → 详情抽屉添加跟进
  → 需求匹配（分数 + 理由）→ 转为线索（线索编号回填）→ 发布到需求超市（审核中）。
  每步截图到 shots/w4/，收集 console error / 页面异常 / 失败请求，任一出现即判失败。
用法：python3 e2e_w4_demand.py [--base http://localhost:5177] [--redis-pwd trustspace123]
前置：前端 dev server(5177) 与后端(8080) 已启动；验证码通过 redis-cli 直读。
说明：工作包第五节链路首段「ts_portal 门户发布需求」依赖 W2 门户需求页，本脚本以 P02 录入（同样进入待认领队列 + 部门待办）替代，
      W2 合入后可把第 1 步切换为门户发布。

版本：v2.0.0-m1   创建：AI研发（W4）   日期：2026-12-11
"""
import argparse, os, sys, time
from playwright.sync_api import sync_playwright

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from e2e_golden_sample import login, logout  # noqa: E402

SHOTS = os.path.join(os.path.dirname(__file__), 'shots', 'w4')
ERRORS = []
STEP = 0
PHASE = ['init']


def shot(page, name):
    global STEP
    STEP += 1
    os.makedirs(SHOTS, exist_ok=True)
    page.screenshot(path=os.path.join(SHOTS, f'{STEP:02d}_{name}.png'), full_page=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default='http://localhost:5177')
    ap.add_argument('--redis-pwd', default='trustspace123')
    a = ap.parse_args()
    suffix = time.strftime('%H%M%S')
    name = f'E2E需求{suffix}'

    with sync_playwright() as p:
        browser = p.chromium.launch()
        ctx = browser.new_context(viewport={'width': 1440, 'height': 900}, locale='zh-CN')
        page = ctx.new_page()
        page.on('console', lambda m: ERRORS.append(f'[{PHASE[0]}][console.{m.type}] {m.text}') if m.type == 'error' else None)
        page.on('pageerror', lambda e: ERRORS.append(f'[{PHASE[0]}][pageerror] {e} | {getattr(e, "stack", "")}'[:600]))
        page.on('response', lambda r: ERRORS.append(f'[{PHASE[0]}][http {r.status}] {r.url}') if r.status >= 400 and '/dev-api/' in r.url else None)

        PHASE[0] = 'login'
        print('== 1. 客户经理 ts_manager1 登录 → 需求库录入')
        login(page, a.base, a.redis_pwd, 'ts_manager1', 'admin123')
        PHASE[0] = 'create'
        page.goto(a.base + '/eco-admin/demand/library?action=create')
        page.wait_for_selector('.el-dialog', timeout=20000)
        page.wait_for_timeout(800)
        shot(page, 'create_dialog')
        dlg = page.locator('.el-dialog').last
        dlg.locator('.el-form-item', has_text='需求名称').locator('input').fill(name)
        dlg.locator('.el-form-item', has_text='提出方名称').locator('input').fill('E2E 测试客户有限公司')
        dlg.locator('.el-form-item', has_text='所属行业').locator('.el-select').click()
        page.locator('.el-select-dropdown:visible .el-select-dropdown__item', has_text='金融').first.click()
        dlg.locator('.el-form-item', has_text='需求类型').locator('.el-select').click()
        page.locator('.el-select-dropdown:visible .el-select-dropdown__item', has_text='数据采购').first.click()
        dlg.locator('.el-form-item', has_text='联系人').locator('input').first.fill('E2E 联系人')
        dlg.locator('.el-form-item', has_text='联系电话').locator('input').fill('13900000002')
        # 标签：allow-create 输入后回车
        tag_input = dlg.locator('.el-form-item', has_text='标签').locator('input').first
        for t in ('小微企业', '征信'):
            tag_input.fill(t)
            page.wait_for_timeout(300)
            tag_input.press('Enter')
            page.wait_for_timeout(200)
        page.keyboard.press('Escape')
        dlg.locator('.el-form-item', has_text='需求描述').locator('textarea').fill('E2E 自动化联调录入：需要小微企业征信评分数据，覆盖山西 11 地市，月度更新。')
        shot(page, 'create_filled')
        dlg.locator('button', has_text='录入并进入待认领').click()
        page.wait_for_timeout(1500)
        shot(page, 'created')
        page.locator('.query-card input').first.fill(name)
        page.locator('.query-card button', has_text='查询').click()
        page.wait_for_timeout(1000)
        row = page.locator('.el-table__row', has_text=name).first
        assert row.count(), '列表中未出现新需求'
        assert '待认领' in row.inner_text(), '新需求状态不是待认领'
        print('   需求已录入并进入待认领:', name)

        PHASE[0] = 'claim'
        print('== 2. 列表认领')
        row.locator('button', has_text='认领').click()
        page.wait_for_timeout(400)
        page.locator('.el-message-box button', has_text='确定').click()
        page.wait_for_timeout(1500)
        shot(page, 'claimed')
        row = page.locator('.el-table__row', has_text=name).first
        assert '跟进中' in row.inner_text() and '赵强' in row.inner_text(), '认领后状态/认领人不正确'
        print('   已认领，状态跟进中')

        PHASE[0] = 'follow'
        print('== 3. 详情抽屉添加跟进')
        row.locator('b.link').click()
        page.wait_for_selector('.el-drawer.open', timeout=10000)
        page.wait_for_timeout(800)
        drawer = page.locator('.el-drawer.open').last
        shot(page, 'detail')
        drawer.locator('input[placeholder*="沟通要点"]').first.fill('E2E 电话沟通，客户确认预算区间')
        drawer.locator('button', has_text='添加跟进').first.click()
        page.wait_for_timeout(1500)
        shot(page, 'followed')
        assert drawer.locator('.el-timeline', has_text='E2E 电话沟通').count(), '跟进记录未出现'
        print('   跟进已添加')

        PHASE[0] = 'match'
        print('== 4. 需求匹配')
        drawer.locator('.el-tabs__item', has_text='需求匹配').first.click()
        page.wait_for_timeout(400)
        drawer.locator('button', has_text='开始匹配').click()
        page.wait_for_timeout(2500)
        shot(page, 'matched')
        tbl = drawer.locator('.el-table')
        assert tbl.count() and drawer.locator('.el-table__row').count() > 0, '匹配结果为空'
        first = drawer.locator('.el-table__row').first.inner_text()
        assert '行业一致' in first or '标签命中' in first, '匹配结果未显示命中理由'
        print('   匹配完成，首行:', first.replace('\n', ' ')[:80])

        PHASE[0] = 'toclue'
        print('== 5. 转为线索')
        drawer.locator('.el-drawer__footer button', has_text='转为线索').click()
        page.wait_for_selector('.el-dialog', timeout=10000)
        page.wait_for_timeout(500)
        shot(page, 'toclue_dialog')
        cdlg = page.locator('.el-dialog').last
        cdlg.locator('.el-radio-button', has_text='B').click()
        cdlg.locator('button', has_text='确认转线索').click()
        page.wait_for_timeout(1800)
        shot(page, 'toclue_done')
        drawer = page.locator('.el-drawer.open').last
        txt = drawer.inner_text()
        assert 'XS' in txt, '详情未显示线索编号'
        print('   已转线索')

        PHASE[0] = 'publish'
        print('== 6. 发布到需求超市')
        drawer.locator('.el-drawer__footer button', has_text='发布到需求超市').click()
        page.wait_for_selector('.el-dialog', timeout=10000)
        page.wait_for_timeout(400)
        pdlg = page.locator('.el-dialog').last
        pdlg.locator('textarea').fill('E2E 发布到需求超市')
        pdlg.locator('button', has_text='提交审核').click()
        page.wait_for_timeout(1800)
        shot(page, 'published')
        drawer = page.locator('.el-drawer.open').last
        assert '审核中' in drawer.inner_text(), '发布后未显示审核中'
        print('   已发布，等待空间管理员审核')

        PHASE[0] = 'admin-todo'
        print('== 7. 管理员待办可见需求发布审核')
        logout(page, a.base)
        login(page, a.base, a.redis_pwd, 'ts_admin', 'admin123')
        page.goto(a.base + '/eco-admin/demand/library')
        page.wait_for_selector('.el-table', timeout=20000)
        page.wait_for_timeout(1000)
        page.locator('.query-card input').first.fill(name)
        page.locator('.query-card button', has_text='查询').click()
        page.wait_for_timeout(1000)
        row = page.locator('.el-table__row', has_text=name).first
        assert row.count() and '审核中' in row.inner_text(), '管理员列表未看到审核中的需求'
        shot(page, 'admin_list')
        print('   管理员可见审核中需求')
        browser.close()

    noise = ('favicon', 'sse', '/resource/sse', 'unreadCount')
    real = [e for e in ERRORS if not any(n in e for n in noise)]
    print('\n== 控制台/请求异常：', len(real))
    for e in real[:30]:
        print('  ', e[:300])
    if ERRORS and not real:
        print('  （仅已知噪音：', len(ERRORS), '条，已忽略）')
    print('== 截图目录：', SHOTS, ' 步骤数：', STEP)
    sys.exit(1 if real else 0)


if __name__ == '__main__':
    main()
