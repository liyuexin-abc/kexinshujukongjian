#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W1 浏览器级联调（Playwright / Chromium headless，复制 e2e_golden_sample 结构）

用途：
  真实浏览器跑通上架核心链路：
    1. ts_seller 登录 → P07 上架管理（产品页签）→ 发起上架弹窗 → 候选检索勾选本主体可上架产品 → 填说明 → 提交
    2. ts_admin 登录 → P06 上下架审批（产品页签）→ 勾选该申请 → 批量通过
    3. P07 在架列表（状态=在架）可见该产品；P05 运营中心概览卡渲染
    4. 匿名打开子空间门户 /space/fin/trade（W2 页面）截图，并经公开接口 /trustspace/portal/fin/trade 断言该产品已在交易大厅
  每步截图到 shots/w1/，收集 console error / 页面异常 / 失败请求，任一出现即判失败。
前置：前端 dev server(5177) 与后端(8080) 已启动；验证码经 redis-cli 直读；脚本会把 ts_seller 主体在 FIN 的 1 个在架产品先置为 OFF 以保证有可上架候选（可重复运行）。
用法：python3 e2e_w1_shelf.py [--base http://localhost:5177] [--redis-pwd trustspace123]

版本：v2.0.0-m1   创建：AI研发（W1）   日期：2026-12-12
"""
import argparse
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from e2e_golden_sample import ERRORS, PHASE, login, logout  # noqa: E402
import e2e_golden_sample as golden  # noqa: E402
from playwright.sync_api import sync_playwright  # noqa: E402

SHOTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'shots', 'w1')
FIN = 1001
SELLER_SUBJECT = 60001


def shot(page, name):
    golden.STEP += 1
    page.screenshot(path=os.path.join(SHOTS, f'{golden.STEP:02d}_{name}.png'), full_page=True)


def sql(q):
    r = subprocess.run(['psql', '-h', 'localhost', '-U', 'trustspace', '-d', 'trustspace', '-tAc', q],
                       env=dict(os.environ, PGPASSWORD='trustspace123'), capture_output=True, text=True)
    return r.stdout.strip()


def prepare():
    """把卖方主体在 FIN 的 1 个在架产品置 OFF（模拟历史下架），并清理其待审申请，保证存在可上架候选。"""
    sql(f"update ts_shelf_apply set audit_status='WITHDRAWN' where space_id={FIN} and obj_type='PRODUCT' and subject_id={SELLER_SUBJECT} and audit_status='PENDING'")
    sql(f"update ts_shelf_item set shelf_status='OFF', off_time=now() where space_id={FIN} and obj_type='PRODUCT' and subject_id={SELLER_SUBJECT} "
        f"and shelf_status in ('ON','AUDITING') and item_id=(select min(item_id) from ts_shelf_item where space_id={FIN} and obj_type='PRODUCT' "
        f"and subject_id={SELLER_SUBJECT} and shelf_status in ('ON','AUDITING'))")
    name = sql(f"select obj_name from ts_shelf_item where space_id={FIN} and obj_type='PRODUCT' and subject_id={SELLER_SUBJECT} and shelf_status='OFF' order by item_id limit 1")
    assert name, '准备失败：卖方主体在 FIN 无产品在架记录'
    return name


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default='http://localhost:5177')
    ap.add_argument('--redis-pwd', default='trustspace123')
    a = ap.parse_args()
    os.makedirs(SHOTS, exist_ok=True)
    target = prepare()
    print('目标产品：', target)

    with sync_playwright() as p:
        browser = p.chromium.launch()
        ctx = browser.new_context(viewport={'width': 1440, 'height': 900}, locale='zh-CN')
        page = ctx.new_page()
        page.on('console', lambda m: ERRORS.append(f'[{PHASE[0]}][console.{m.type}] {m.text}') if m.type == 'error' else None)
        page.on('pageerror', lambda e: ERRORS.append(f'[{PHASE[0]}][pageerror] {e} | {getattr(e, "stack", "")}'[:600]))
        page.on('response', lambda r: ERRORS.append(f'[{PHASE[0]}][http {r.status}] {r.url}') if r.status >= 400 and '/dev-api/' in r.url else None)

        # ------------------------------------------------------------ 1. 卖方发起上架
        PHASE[0] = 'login-seller'
        print('== 1. ts_seller 登录 → P07 发起产品上架')
        login(page, a.base, a.redis_pwd, 'ts_seller', 'admin123')
        PHASE[0] = 'p07-seller'
        page.goto(a.base + '/space-admin/shelf/manage?objType=PRODUCT')
        page.wait_for_selector('.table-card .el-table', timeout=20000)
        page.wait_for_timeout(1000)
        shot(page, 'p07_seller_list')
        rows_text = page.locator('.table-card .el-table').inner_text()
        assert '山西金信征信' in rows_text, '卖方在架列表应只见本主体（山西金信征信）'
        assert '晋商银行' not in rows_text, '卖方在架列表泄露了其他主体对象'
        page.locator('.page-head button', has_text='发起上架').click()
        page.wait_for_selector('.el-dialog', timeout=10000)
        page.wait_for_timeout(1200)
        dlg = page.locator('.el-dialog').last
        shot(page, 'p07_picker')
        row = dlg.locator('.el-table__row', has_text=target).first
        assert row.count(), f'候选列表未出现目标产品 {target}'
        row.locator('.el-checkbox').click()
        page.wait_for_timeout(300)
        dlg.locator('button', has_text='下一步').click()
        page.wait_for_timeout(500)
        dlg.locator('textarea').fill('E2E 自动化联调发起上架，可随时驳回。')
        shot(page, 'p07_picker_step2')
        dlg.locator('button', has_text='提交上架申请').click()
        page.wait_for_timeout(1500)
        shot(page, 'p07_submitted')
        page.locator('.query-card input').first.fill(target[:6])
        page.locator('.query-card button', has_text='查询').click()
        page.wait_for_timeout(1000)
        row = page.locator('.table-card .el-table__row', has_text=target).first
        assert row.count() and '审批中' in row.inner_text(), '提交后在架列表应显示「审批中」'
        apply_no = sql(f"select apply_no from ts_shelf_apply where space_id={FIN} and obj_type='PRODUCT' and subject_id={SELLER_SUBJECT} "
                       f"and audit_status='PENDING' order by apply_time desc limit 1")
        assert apply_no.startswith('CP'), f'申请编号应为 CP 前缀：{apply_no}'
        print('   上架申请已提交（审批中）：', apply_no)

        # ------------------------------------------------------------ 2. 管理员批量通过
        PHASE[0] = 'login-admin'
        print('== 2. ts_admin 登录 → P06 批量通过')
        logout(page, a.base)
        login(page, a.base, a.redis_pwd, 'ts_admin', 'admin123')
        PHASE[0] = 'p06-audit'
        page.goto(a.base + '/space-admin/shelf/audit?tab=PRODUCT')
        page.wait_for_selector('.table-card .el-table', timeout=20000)
        page.wait_for_timeout(1200)
        shot(page, 'p06_list')
        row = page.locator('.table-card .el-table__row', has_text=target).first
        assert row.count(), '审批队列未看到申请'
        assert '待审批' in row.inner_text(), '申请应为待审批'
        # 详情抽屉：快照 + 流转
        row.locator('.el-link', has_text=target).click()
        page.wait_for_selector('.el-drawer.open', timeout=10000)
        page.wait_for_timeout(800)
        shot(page, 'p06_detail_drawer')
        drawer_text = page.locator('.el-drawer.open').first.inner_text()
        assert '一期对象快照' in drawer_text and '流转记录' in drawer_text, '详情抽屉缺少快照 / 流转'
        page.locator('.el-drawer.open .el-drawer__footer button', has_text='关闭').click()
        page.wait_for_timeout(400)
        # 驳回无意见拦截
        row = page.locator('.table-card .el-table__row', has_text=target).first
        row.locator('button', has_text='驳回').click()
        page.wait_for_selector('.el-message-box', timeout=5000)
        page.locator('.el-message-box button', has_text='确定').click()
        page.wait_for_timeout(400)
        assert page.locator('.el-message-box .el-message-box__errormsg', has_text='必填').count(), '驳回无意见应被拦截'
        shot(page, 'p06_reject_blocked')
        page.locator('.el-message-box button', has_text='取消').click()
        page.wait_for_timeout(400)
        # 批量通过
        row = page.locator('.table-card .el-table__row', has_text=apply_no).first
        row.locator('.el-checkbox').click()
        page.wait_for_timeout(300)
        page.locator('.table-toolbar button', has_text='批量通过').click()
        page.wait_for_selector('.el-message-box', timeout=5000)
        page.locator('.el-message-box button', has_text='通过').click()
        page.wait_for_timeout(1500)
        shot(page, 'p06_batch_approved')
        page.locator('.query-card input').first.fill(apply_no)
        page.locator('.query-card button', has_text='查询').click()
        page.wait_for_timeout(1000)
        row = page.locator('.table-card .el-table__row', has_text=apply_no).first
        assert row.count() and '通过' in row.inner_text() and '李明' in row.inner_text(), '批量通过后状态应为通过且含审批人'
        assert sql(f"select audit_status from ts_shelf_apply where apply_no='{apply_no}'") == 'APPROVED', 'DB 中申请应为 APPROVED'
        print('   批量通过完成')

        # ------------------------------------------------------------ 3. 在架可见 + 运营中心
        PHASE[0] = 'p07-admin'
        print('== 3. P07 在架列表可见 / P05 运营中心')
        page.goto(a.base + '/space-admin/shelf/manage?objType=PRODUCT')
        page.wait_for_selector('.table-card .el-table', timeout=20000)
        page.wait_for_timeout(1000)
        page.locator('.query-card input').first.fill(target[:6])
        page.locator('.query-card button', has_text='查询').click()
        page.wait_for_timeout(1000)
        shot(page, 'p07_admin_on')
        row = page.locator('.table-card .el-table__row', has_text=target).first
        assert row.count() and '在架' in row.inner_text(), '在架列表未看到刚上架产品'
        row.locator('.el-link', has_text=target).click()
        page.wait_for_selector('.el-drawer.open', timeout=10000)
        page.wait_for_timeout(800)
        shot(page, 'p07_item_drawer')
        assert '发起下架' in page.locator('.el-drawer.open .el-drawer__footer').first.inner_text(), '在架详情应可发起下架'
        page.locator('.el-drawer.open .el-drawer__footer button', has_text='关闭').click()
        PHASE[0] = 'p05'
        page.goto(a.base + '/space-admin/space/operation-center')
        page.wait_for_selector('.stat-grid .stat-card', timeout=20000)
        page.wait_for_timeout(1000)
        shot(page, 'p05_opcenter')
        assert page.locator('.stat-grid .stat-card').count() == 7, '概览卡应为 7 张'
        assert '负责人' in page.locator('.el-table').first.inner_text(), '成员表应标出空间负责人'
        print('   在架可见，运营中心渲染正常')

        # ------------------------------------------------------------ 4. 门户交易大厅
        PHASE[0] = 'portal'
        print('== 4. 门户交易大厅（匿名公开接口断言 + 页面截图）')
        # 4.1 匿名公开接口（不带 Authorization）：该产品应已出现在 FIN 交易大厅
        anon = ctx.request.get(a.base + '/dev-api/trustspace/portal/fin/trade', params={'objType': 'PRODUCT', 'pageNum': 1, 'pageSize': 100},
                               headers={'clientid': 'e5cd7e4891bf95d1d19206ce24a7b32e'})
        data = anon.json()
        names = [r.get('objName') for r in data.get('rows') or []]
        assert target in names, f'门户交易大厅公开接口未返回该产品：{names}'
        print('   匿名公开接口 /trustspace/portal/fin/trade 已返回该产品')
        # 4.2 页面：登录态下打开门户交易大厅截图（W2 页面在本分支仍为占位，仅验证门户布局渲染）
        page.goto(a.base + '/space/fin/trade')
        page.wait_for_selector('.space-portal', timeout=20000)
        page.wait_for_timeout(1000)
        shot(page, 'portal_trade')
        # 4.3 匿名页面探测：permission.ts 白名单 '/space/*' 的 * 只匹配单段，/space/fin/trade 会被重定向到 /portal/home（需架构师改为 /space/**）
        logout(page, a.base)
        page.goto(a.base + '/space/fin/trade')
        page.wait_for_timeout(2500)
        if '/space/fin/trade' in page.url and page.locator('.space-portal').count():
            shot(page, 'portal_trade_anonymous')
            print('   匿名页面 /space/fin/trade 可访问')
        else:
            shot(page, 'portal_trade_anonymous_redirected')
            print('   [需架构师] 匿名访问 /space/fin/trade 被重定向到', page.url, '（permission.ts 白名单 /space/* 不匹配二级路径，建议改为 /space/**）')
        browser.close()

    noise = ('favicon', 'sse', '/resource/sse', 'unreadCount')
    real = [e for e in ERRORS if not any(n in e for n in noise)]
    print('\n== 控制台/请求异常：', len(real))
    for e in real[:30]:
        print('  ', e[:300])
    if ERRORS and not real:
        print('  （仅已知噪音：', len(ERRORS), '条，已忽略）')
    print('截图目录：', SHOTS)
    sys.exit(1 if real else 0)


if __name__ == '__main__':
    main()
