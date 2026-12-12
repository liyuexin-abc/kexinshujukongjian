#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — W5 CRM 浏览器级联调（Playwright / Chromium headless）

用途：
  在真实浏览器中以 ts_admin 跑通：P10 登记线索 → 详情跟进 → 转商机 → P11 看板拖拽到「需求确认」（确认弹窗）
  → 详情关联一期订单并赢单 → 列表显示「赢单」且项目自动生成（ts_project PENDING，查库校验）。
  每步截图到 shots/w5/，收集 console error / 页面异常 / 失败请求，任一出现即判失败。结束后清理本次数据。
用法：python3 e2e_w5_crm.py [--base http://localhost:5177] [--redis-pwd trustspace123]
前置：前端 dev server(5177) 与后端(8080) 已启动；验证码通过 redis-cli 直读。

版本：v2.0.0-m0   创建：AI研发   日期：2026-12-12
"""
import argparse
import os
import subprocess
import sys
import time

from playwright.sync_api import sync_playwright

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from e2e_golden_sample import captcha_code, login  # noqa: E402,F401

SHOTS = os.path.join(os.path.dirname(__file__), 'shots', 'w5')
ERRORS = []
STEP = 0
PHASE = ['init']
TAG = 'E2EW5-' + time.strftime('%H%M%S')


def shot(page, name):
    global STEP
    STEP += 1
    os.makedirs(SHOTS, exist_ok=True)
    page.screenshot(path=os.path.join(SHOTS, f'{STEP:02d}_{name}.png'), full_page=True)


def sql(q):
    env = dict(os.environ, PGPASSWORD=os.environ.get('TS_DB_PASSWORD', 'trustspace123'))
    return subprocess.run(['psql', '-h', 'localhost', '-U', 'trustspace', '-d', 'trustspace', '-tAc', q],
                          capture_output=True, text=True, env=env).stdout.strip()


def cleanup():
    sql("delete from ts_todo where (biz_type='CLUE' and biz_id in (select clue_id from ts_clue where clue_name like 'E2EW5-%'))"
        " or (biz_type='OPPORTUNITY' and biz_id in (select opportunity_id from ts_opportunity where opportunity_name like 'E2EW5-%'))"
        " or (biz_type='PROJECT' and biz_id in (select project_id from ts_project where project_name like 'E2EW5-%'))")
    sql("delete from ts_project_member where project_id in (select project_id from ts_project where project_name like 'E2EW5-%')")
    sql("delete from ts_project where project_name like 'E2EW5-%'")
    sql("delete from ts_opportunity_stage_log where opportunity_id in (select opportunity_id from ts_opportunity where opportunity_name like 'E2EW5-%')")
    sql("delete from ts_opportunity_member where opportunity_id in (select opportunity_id from ts_opportunity where opportunity_name like 'E2EW5-%')")
    sql("delete from ts_opportunity where opportunity_name like 'E2EW5-%'")
    sql("delete from ts_clue_follow where clue_id in (select clue_id from ts_clue where clue_name like 'E2EW5-%')")
    sql("delete from ts_sensitive_view_log where obj_type='CLUE' and obj_id in (select clue_id from ts_clue where clue_name like 'E2EW5-%')")
    sql("delete from ts_clue where clue_name like 'E2EW5-%'")


def drawer_of(page, text):
    """管理端布局自带一个空 el-drawer（设置面板），按内容定位本页抽屉"""
    d = page.locator('.el-drawer').filter(has_text=text).first
    d.wait_for(state='visible', timeout=10000)
    return d


def select_option(page, container, label, option_text):
    container.locator('.el-form-item', has_text=label).locator('.el-select').first.click()
    page.wait_for_timeout(300)
    page.locator('.el-select-dropdown:visible .el-select-dropdown__item', has_text=option_text).first.click()
    page.wait_for_timeout(200)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default='http://localhost:5177')
    ap.add_argument('--redis-pwd', default='trustspace123')
    a = ap.parse_args()
    clue_name = f'{TAG} 晋能集团数据服务'
    used = set(x.strip() for x in sql("select order_no from ts_opportunity where stage='WON' and order_no is not null").splitlines())
    order_no = next(o for o in sql("select order_no from ts_p1_order order by order_time desc limit 30").splitlines() if o.strip() not in used).strip()
    print('   使用一期订单:', order_no)
    passed = 0

    with sync_playwright() as p:
        browser = p.chromium.launch()
        ctx = browser.new_context(viewport={'width': 1600, 'height': 960}, locale='zh-CN')
        page = ctx.new_page()
        page.on('console', lambda m: ERRORS.append(f'[{PHASE[0]}][console.{m.type}] {m.text}') if m.type == 'error' else None)
        page.on('pageerror', lambda e: ERRORS.append(f'[{PHASE[0]}][pageerror] {e} | {getattr(e, "stack", "")}'[:600]))
        page.on('response', lambda r: ERRORS.append(f'[{PHASE[0]}][http {r.status}] {r.url}') if r.status >= 400 and '/dev-api/' in r.url else None)

        try:
            PHASE[0] = 'login'
            print('== 1. ts_admin 登录 → 线索管理')
            login(page, a.base, a.redis_pwd, 'ts_admin', 'admin123')
            page.goto(a.base + '/eco-admin/crm/clue')
            page.wait_for_selector('.el-table', timeout=20000)
            page.wait_for_timeout(1000)
            shot(page, 'clue_list')
            assert page.locator('.el-table__row').count() > 0, '线索列表为空'
            assert page.locator('.el-table .row-od-warn, .el-table .row-od-danger').count() > 0, '列表无超期标色行'
            passed += 1

            PHASE[0] = 'clue-create'
            print('== 2. 登记线索')
            page.locator('.page-head button', has_text='登记线索').click()
            page.wait_for_selector('.el-dialog', timeout=10000)
            dlg = page.locator('.el-dialog').last
            dlg.locator('.el-form-item', has_text='线索名称').locator('input').fill(clue_name)
            dlg.locator('.el-form-item', has_text='客户名称').locator('input').fill('晋能控股集团')
            select_option(page, dlg, '线索来源', '展会')
            select_option(page, dlg, '所属行业', '工业能源')
            dlg.locator('.el-form-item', has_text='线索等级').locator('.el-radio-button', has_text='A').click()
            dlg.locator('.el-form-item', has_text='联系人').first.locator('input').fill('王处长')
            dlg.locator('.el-form-item', has_text='联系电话').locator('input').fill('13912345678')
            dlg.locator('.el-form-item', has_text='预算').locator('input').fill('500000')
            dlg.locator('.el-form-item', has_text='需求意向').locator('textarea').fill('E2E：能源企业碳排数据服务，自动化联调创建，可删除。')
            shot(page, 'clue_form_filled')
            dlg.locator('button', has_text='登记').click()
            page.wait_for_timeout(1500)
            shot(page, 'clue_created')
            row = page.locator('.el-table__row', has_text=clue_name).first
            assert row.count(), '列表未出现新线索'
            assert '待跟进' in row.inner_text(), '新线索状态不是待跟进'
            passed += 1

            PHASE[0] = 'clue-follow'
            print('== 3. 详情抽屉：查看完整电话 + 跟进')
            row.locator('b.link').click()
            drawer = drawer_of(page, '线索编号')
            page.wait_for_timeout(800)
            assert '****' in drawer.inner_text(), '详情电话未脱敏'
            drawer.locator('button', has_text='查看完整').click()
            page.wait_for_timeout(800)
            assert '13912345678' in drawer.inner_text(), 'plain 查看未返回完整号码'
            shot(page, 'clue_detail_plain')
            drawer.locator('.follow-card textarea').fill('E2E：电话沟通，客户明确有预算，约下周上门。')
            drawer.locator('.follow-card button', has_text='提交跟进').click()
            page.wait_for_timeout(1200)
            shot(page, 'clue_followed')
            assert '跟进中' in drawer.inner_text() and 'E2E：电话沟通' in drawer.inner_text(), '跟进后状态/记录未更新'
            passed += 1

            PHASE[0] = 'clue-convert'
            print('== 4. 转商机')
            drawer.locator('.el-drawer__footer button', has_text='转为商机').click()
            page.wait_for_selector('.el-dialog', timeout=10000)
            cdlg = page.locator('.el-dialog').last
            amt = cdlg.locator('.el-form-item', has_text='预计金额').locator('input')
            if not amt.input_value():
                amt.fill('500000')
            cdlg.locator('.el-form-item', has_text='预计签约').locator('input').fill(time.strftime('%Y-%m-%d', time.localtime(time.time() + 45 * 86400)))
            page.keyboard.press('Enter')
            page.wait_for_timeout(300)
            shot(page, 'convert_dialog')
            cdlg.locator('button', has_text='确认转化').click()
            page.wait_for_selector('.el-message-box', timeout=10000)
            page.locator('.el-message-box button', has_text='留在本页').click()
            page.wait_for_timeout(1200)
            shot(page, 'clue_converted')
            row = page.locator('.el-table__row', has_text=clue_name).first
            assert '已转商机' in row.inner_text(), '线索状态不是已转商机'
            opp_id = sql(f"select opportunity_id from ts_clue where clue_name='{clue_name}'")
            assert opp_id, '线索未回链 opportunity_id'
            passed += 1

            PHASE[0] = 'board-drag'
            print('== 5. 商机看板拖拽 → 需求确认')
            page.goto(a.base + '/eco-admin/crm/opportunity?view=board')
            page.wait_for_selector('.board', timeout=20000)
            page.wait_for_timeout(1200)
            shot(page, 'opp_board')
            card = page.locator('.opp-card', has_text=clue_name).first
            assert card.count(), '看板未出现新商机'
            target = page.locator('.board-col').nth(1)
            card.drag_to(target.locator('.board-col__body'))
            page.wait_for_selector('.el-dialog', timeout=10000)
            page.wait_for_timeout(500)
            sdlg = page.locator('.el-dialog').last
            assert '需求确认' in sdlg.inner_text(), '拖拽确认弹窗未预选需求确认'
            sdlg.locator('textarea').fill('E2E：客户确认需求范围')
            shot(page, 'stage_dialog')
            sdlg.locator('button', has_text='确认变更').click()
            page.wait_for_timeout(1500)
            shot(page, 'board_after_drag')
            assert page.locator('.board-col').nth(1).locator('.opp-card', has_text=clue_name).count(), '商机未出现在需求确认列'
            assert sql(f"select stage||'|'||win_rate from ts_opportunity where opportunity_id={opp_id}") == 'CONFIRM|40', '库中阶段未更新'
            passed += 1

            PHASE[0] = 'win'
            print('== 6. 详情关联订单并赢单')
            page.locator('.board-col').nth(1).locator('.opp-card', has_text=clue_name).first.click()
            odr = drawer_of(page, '商机编号')
            page.wait_for_timeout(800)
            assert odr.locator('.el-timeline-item').count() >= 2, '阶段日志不足 2 条'
            shot(page, 'opp_detail')
            odr.locator('.el-drawer__footer button', has_text='赢单').click()
            page.wait_for_selector('.el-dialog', timeout=10000)
            wdlg = page.locator('.el-dialog').last
            wdlg.locator('.order-picker .el-select').click()
            page.wait_for_timeout(300)
            wdlg.locator('.order-picker input').first.fill(order_no)
            page.wait_for_timeout(1200)
            page.locator('.el-select-dropdown:visible .el-select-dropdown__item', has_text=order_no).first.click()
            page.wait_for_timeout(500)
            shot(page, 'win_dialog')
            wdlg.locator('button', has_text='确认赢单').click()
            page.wait_for_selector('.el-message-box', timeout=15000)
            assert '自动生成交付项目' in page.locator('.el-message-box').inner_text(), '赢单成功提示缺失'
            page.locator('.el-message-box button', has_text='留在本页').click()
            page.wait_for_timeout(1500)
            shot(page, 'won_detail')
            assert '已赢单' in drawer_of(page, '商机编号').inner_text(), '详情未显示已赢单'
            passed += 1

            PHASE[0] = 'verify'
            print('== 7. 列表显示 WON + 项目自动生成')
            page.keyboard.press('Escape')
            page.goto(a.base + '/eco-admin/crm/opportunity')
            page.wait_for_selector('.el-table', timeout=20000)
            page.locator('.query-card input').first.fill(TAG)
            page.locator('.query-card button', has_text='查询').click()
            page.wait_for_timeout(1200)
            shot(page, 'opp_list_won')
            orow = page.locator('.el-table__row', has_text=clue_name).first
            assert orow.count() and '赢单' in orow.inner_text() and order_no in orow.inner_text(), '列表未显示赢单/订单'
            prow = sql(f"select project_status||'|'||order_no||'|'||owner_user_id from ts_project where opportunity_id={opp_id}")
            assert prow.startswith('PENDING|' + order_no), f'项目未自动生成或字段不符: {prow}'
            assert sql(f"select count(*) from ts_opportunity where opportunity_id={opp_id} and stage='WON' and sign_date is not null and sign_amount > 0") == '1', 'sign_* 未回填'
            print('   项目已生成:', sql(f"select project_no from ts_project where opportunity_id={opp_id}"))
            passed += 1
        finally:
            browser.close()

    noise = ('favicon', 'sse', '/resource/sse', 'unreadCount')
    real = [e for e in ERRORS if not any(n in e for n in noise)]
    print(f'\n== 步骤通过：{passed}/7')
    print('== 控制台/请求异常：', len(real))
    for e in real[:30]:
        print('  ', e[:300])
    if ERRORS and not real:
        print('  （仅已知噪音：', len(ERRORS), '条，已忽略）')
    cleanup()
    print('  数据已清理；截图目录:', SHOTS)
    sys.exit(1 if real or passed < 7 else 0)


if __name__ == '__main__':
    try:
        main()
    except SystemExit:
        raise
    except Exception as e:  # noqa: BLE001
        print('EXCEPTION:', repr(e)[:500])
        cleanup()
        sys.exit(2)
