#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
山西（太原）可信数据空间 · 二期 — R12 WD 生态管理模块迁入 DataTradePlatform 浏览器级联调（Playwright / Chromium headless，复制 e2e_w5_crm 结构）

用途：
  在一期 Platform 工程（5174，根路径 /ecosystem）内跑通生态管理主链路：
    1. ts_manager1 需求库录入 → 2. 详情发布到需求超市 → 3. ts_admin 上下架审批通过 → 4. ts_manager1 认领
    5. 转为线索（已转化页签）→ 6. 线索详情转商机 → 7. 商机赢单关联一期订单 → 项目自动生成（无一期订单数据时记为跳过）
    8. ts_admin 创建任务分派给卖方伙伴（接口直调）→ 9. ts_seller「我的任务」受理 → 10. 进度填报 → 11. 上传交付物（种子 ossId 直调）
    12. 工作台「站内信」按钮 → 消息中心 /space-admin/eco/message 可达；知识详情页面态 ?view=page 渲染
  每步截图到 shots/r12_eco/，收集 console error / 页面异常 / 失败请求（/dev-api/ 与 /ts-api/），任一出现即判失败。结束后清理本次数据，可重复运行。
前置：pnpm dev:platform(5174) 与后端(8080) 已启动；bootstrap_dev.sh 已建库；验证码经 redis-cli 直读。
用法：python3 e2e_r12_eco.py [--base http://localhost:5174] [--redis-pwd trustspace123]

版本：v2.0.0-r12   创建：AI研发（WD）   日期：2026-12-15
"""
import argparse
import os
import subprocess
import sys
import time

from playwright.sync_api import sync_playwright

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

SHOTS = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'shots', 'r12_eco')
ROOT = '/ecosystem'
CLIENT_ID = 'e5cd7e4891bf95d1d19206ce24a7b32e'
ERRORS = []
STEP = 0
PHASE = ['init']
TAG = 'E2ER12-' + time.strftime('%H%M%S')


def shot(page, name):
    global STEP
    STEP += 1
    os.makedirs(SHOTS, exist_ok=True)
    page.screenshot(path=os.path.join(SHOTS, f'{STEP:02d}_{name}.png'), full_page=True)


def sql(q, db='trustspace'):
    env = dict(os.environ, PGPASSWORD=os.environ.get('TS_DB_PASSWORD', 'trustspace123'))
    return subprocess.run(['psql', '-h', 'localhost', '-U', 'trustspace', '-d', db, '-tAc', q],
                          capture_output=True, text=True, env=env).stdout.strip()


def captcha_code(redis_pwd, uuid):
    return subprocess.run(['redis-cli', '-a', redis_pwd, '--no-auth-warning', 'get', f'global:captcha_codes:{uuid}'],
                          capture_output=True, text=True).stdout.strip().strip('"')


def login(page, base, redis_pwd, user, pwd):
    """一期 Platform 登录页：账号 / 手机两个 .login-form 并存（v-show），取第一个；验证码经 Redis 直读"""
    holder = {}

    def on_resp(r):
        if '/auth/code' in r.url and r.status == 200:
            try:
                holder['uuid'] = r.json()['data']['uuid']
            except Exception:
                pass
    page.on('response', on_resp)
    page.goto(base + '/login')
    page.wait_for_selector('.login-form input', timeout=20000)
    for _ in range(40):
        if holder.get('uuid'):
            break
        page.wait_for_timeout(250)
    assert holder.get('uuid'), '未拿到验证码 uuid'
    page.wait_for_timeout(300)
    form = page.locator('.login-form').first
    inputs = form.locator('input')
    inputs.nth(0).fill(user)
    inputs.nth(1).fill(pwd)
    inputs.nth(2).fill(captcha_code(redis_pwd, holder['uuid']))
    shot(page, f'login_{user}')
    form.locator('button').first.click()
    page.wait_for_url(lambda u: '/login' not in u, timeout=20000)
    page.wait_for_timeout(800)
    page.remove_listener('response', on_resp)


def logout(page, base):
    page.context.clear_cookies()
    page.evaluate("localStorage.clear(); sessionStorage.clear();")


def api(page, method, url, body=None, space_id='1001'):
    """页面内直调二期接口（/ts-api → 8080），携带当前登录 token；用于无 UI 入口 / 沙箱无 MinIO 的步骤"""
    return page.evaluate("""async ([m, u, b, sid]) => {
        const raw = localStorage.getItem('Admin-Token') || ''; let tk = raw; try { tk = JSON.parse(raw); } catch (e) {}
        const h = { Authorization: 'Bearer ' + tk, clientid: '%s', 'Content-Type': 'application/json', 'X-Space-Id': sid };
        const r = await fetch('/ts-api' + u, { method: m, headers: h, body: b ? JSON.stringify(b) : undefined });
        return await r.json(); }""" % CLIENT_ID, [method, url, body, space_id])


def cleanup():
    like = f"'{TAG}%'"
    pj = f"select project_id from ts_project where project_name like {like}"
    sql(f"delete from ts_todo where (biz_type='DEMAND' and biz_id in (select demand_id from ts_demand where demand_name like {like}))"
        f" or (biz_type='DEMAND_SHELF' and biz_id in (select shelf_id from ts_demand_shelf where demand_id in (select demand_id from ts_demand where demand_name like {like})))"
        f" or (biz_type='CLUE' and biz_id in (select clue_id from ts_clue where clue_name like {like}))"
        f" or (biz_type='OPPORTUNITY' and biz_id in (select opportunity_id from ts_opportunity where opportunity_name like {like}))"
        f" or (biz_type='PROJECT' and biz_id in ({pj}))"
        f" or (biz_type='TASK' and biz_id in (select task_id from ts_task where title like {like}))")
    for t in ('ts_project_member', 'ts_project_milestone', 'ts_project_weekly', 'ts_project_deliverable', 'ts_project_minutes', 'ts_project_acceptance'):
        sql(f"delete from {t} where project_id in ({pj})")
    sql(f"delete from ts_project where project_name like {like}")
    sql(f"delete from ts_opportunity_stage_log where opportunity_id in (select opportunity_id from ts_opportunity where opportunity_name like {like})")
    sql(f"delete from ts_opportunity_member where opportunity_id in (select opportunity_id from ts_opportunity where opportunity_name like {like})")
    sql(f"delete from ts_opportunity where opportunity_name like {like}")
    sql(f"delete from ts_clue_follow where clue_id in (select clue_id from ts_clue where clue_name like {like})")
    sql(f"delete from ts_clue where clue_name like {like}")
    sql(f"delete from ts_demand_shelf where demand_id in (select demand_id from ts_demand where demand_name like {like})")
    for t in ('ts_demand_follow',):
        sql(f"delete from {t} where demand_id in (select demand_id from ts_demand where demand_name like {like})")
    sql(f"delete from ts_demand where demand_name like {like}")
    tk = f"select task_id from ts_task where title like {like}"
    sql(f"delete from ts_message_read where message_id in (select message_id from ts_message where biz_type='TASK' and biz_id in ({tk}))")
    sql(f"delete from ts_message where biz_type='TASK' and biz_id in ({tk})")
    for t in ('ts_task_deliverable', 'ts_task_log', 'ts_task_receiver'):
        sql(f"delete from {t} where task_id in ({tk})")
    sql(f"delete from ts_task where title like {like}")


def dialog_of(page, text):
    d = page.locator('.el-dialog:visible').filter(has_text=text).first
    d.wait_for(state='visible', timeout=10000)
    return d


def goto(page, base, path, wait='.ts-page'):
    page.goto(base + ROOT + path)
    page.wait_for_selector(wait, timeout=20000)
    page.wait_for_timeout(1000)


def find_row(page, name):
    page.locator('.query-card input').first.fill(name)
    page.locator('.query-card button', has_text='查询').click()
    page.wait_for_timeout(1000)
    return page.locator('.el-table__row', has_text=name).first


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--base', default='http://localhost:5174')
    ap.add_argument('--redis-pwd', default='trustspace123')
    a = ap.parse_args()
    os.makedirs(SHOTS, exist_ok=True)
    name = f'{TAG}需求'
    task_title = f'{TAG}任务'
    passed = 0
    skipped = []

    with sync_playwright() as p:
        browser = p.chromium.launch()
        ctx = browser.new_context(viewport={'width': 1440, 'height': 900}, locale='zh-CN')
        page = ctx.new_page()
        # 一期顶栏自带 /data-trade/message/unread-count 探测（dev shim 未提供，一期既有 console.error）不计入本包异常
        page.on('console', lambda m: ERRORS.append(f'[{PHASE[0]}][console.{m.type}] {m.text}') if m.type == 'error' and '未读消息数获取失败' not in m.text else None)
        page.on('pageerror', lambda e: ERRORS.append(f'[{PHASE[0]}][pageerror] {e}'[:600]))
        page.on('response', lambda r: ERRORS.append(f'[{PHASE[0]}][http {r.status}] {r.url}')
                if r.status >= 400 and ('/dev-api/' in r.url or '/ts-api/' in r.url) and 'unread-count' not in r.url else None)
        try:
            PHASE[0] = 'demand-create'
            print('== 1. ts_manager1 登录 → 需求库录入')
            login(page, a.base, a.redis_pwd, 'ts_manager1', 'admin123')
            page.goto(a.base + ROOT + '/demand/library?action=create')
            page.wait_for_selector('.el-dialog:visible', timeout=20000)
            page.wait_for_timeout(800)
            dlg = page.locator('.el-dialog:visible').last
            dlg.locator('.el-form-item', has_text='需求名称').locator('input').fill(name)
            dlg.locator('.el-form-item', has_text='提出方').locator('input').last.fill('E2E 测试客户有限公司')
            dlg.locator('.el-form-item', has_text='所属行业').locator('.el-select').click()
            page.locator('.el-select-dropdown:visible .el-select-dropdown__item', has_text='金融').first.click()
            dlg.locator('.el-form-item', has_text='需求类型').locator('.el-select').click()
            page.locator('.el-select-dropdown:visible .el-select-dropdown__item', has_text='数据采购').first.click()
            dlg.locator('.el-form-item', has_text='联系人').locator('input').first.fill('E2E 联系人')
            dlg.locator('.el-form-item', has_text='联系电话').locator('input').fill('13900000002')
            dlg.locator('.el-form-item', has_text='需求描述').locator('textarea').fill('R12 E2E：需要小微企业征信评分数据，覆盖山西 11 地市，月度更新。')
            shot(page, 'demand_form')
            dlg.locator('button', has_text='录入并进入待认领').click()
            page.wait_for_timeout(1500)
            row = find_row(page, name)
            assert row.count() and '待认领' in row.inner_text(), '新需求未出现 / 状态不是待认领'
            shot(page, 'demand_created')
            passed += 1

            PHASE[0] = 'demand-publish'
            print('== 2. 详情 → 发布到需求超市')
            row.locator('b.link').click()
            dd = dialog_of(page, '需求详情') if page.locator('.el-dialog:visible').filter(has_text='需求详情').count() else page.locator('.demand-detail-dialog').last
            page.wait_for_timeout(600)
            dd.locator('.el-dialog__footer button', has_text='发布到需求超市').first.click()
            page.wait_for_selector('.demand-publish-dialog', timeout=10000)
            page.wait_for_timeout(400)
            pdlg = page.locator('.demand-publish-dialog')
            pdlg.locator('textarea').fill(f'R12 E2E 发布 {name}')
            pdlg.locator('.el-dialog__footer button', has_text='确认发布').click()
            page.wait_for_timeout(1800)
            shot(page, 'demand_published')
            dd = page.locator('.demand-detail-dialog').last
            assert '审核中' in dd.inner_text(), '发布后未显示审核中'
            dd.locator('.el-dialog__footer button', has_text='关闭').first.click()
            page.wait_for_timeout(400)
            passed += 1

            PHASE[0] = 'admin-approve'
            print('== 3. ts_admin 上下架审批（数据需求）通过')
            logout(page, a.base)
            login(page, a.base, a.redis_pwd, 'ts_admin', 'admin123')
            page.goto(a.base + '/space-admin/shelf/audit?tab=DEMAND')
            page.wait_for_selector('.el-tabs__item', timeout=20000)
            page.locator('.el-tabs__item', has_text='数据需求').first.click()
            page.wait_for_timeout(1200)
            drow = page.locator('.el-table__row', has_text=name).first
            assert drow.count(), '需求审核页签未看到该需求'
            drow.locator('button', has_text='通过').click()
            page.wait_for_timeout(500)
            page.locator('.el-message-box button', has_text='通过').click()
            page.wait_for_timeout(1500)
            shot(page, 'admin_approved')
            passed += 1

            PHASE[0] = 'claim'
            print('== 4. ts_manager1 认领')
            logout(page, a.base)
            login(page, a.base, a.redis_pwd, 'ts_manager1', 'admin123')
            goto(page, a.base, '/demand/library', '.el-table')
            row = find_row(page, name)
            assert row.count() and '超市已发布' in row.inner_text(), '审核通过后列表未显示「超市已发布」'
            row.locator('button', has_text='认领').click()
            page.wait_for_selector('.demand-claim-dialog', timeout=10000)
            page.wait_for_timeout(400)
            page.locator('.demand-claim-dialog textarea').fill('R12 E2E 认领说明')
            page.locator('.demand-claim-dialog .el-dialog__footer button', has_text='确认认领').click()
            page.wait_for_timeout(1500)
            row = page.locator('.el-table__row', has_text=name).first
            assert '跟进中' in row.inner_text(), '认领后状态不是跟进中'
            shot(page, 'demand_claimed')
            passed += 1

            PHASE[0] = 'toclue'
            print('== 5. 转为线索')
            row.locator('b.link').click()
            page.wait_for_selector('.demand-detail-dialog', timeout=10000)
            page.wait_for_timeout(600)
            drawer = page.locator('.demand-detail-dialog').last
            drawer.locator('.el-dialog__footer button', has_text='转为线索').first.click()
            page.wait_for_selector('.to-clue-dialog', timeout=10000)
            page.wait_for_timeout(500)
            cdlg = page.locator('.to-clue-dialog')
            cdlg.locator('.el-form-item', has_text='可靠度初评').locator('.el-select').click()
            page.locator('.el-select-dropdown:visible .el-select-dropdown__item', has_text='B').first.click()
            cdlg.locator('.el-dialog__footer button', has_text='确认转化').click()
            page.wait_for_timeout(1800)
            drawer = page.locator('.demand-detail-dialog').last
            assert 'XS' in drawer.inner_text(), '详情未显示线索编号'
            shot(page, 'demand_to_clue')
            drawer.locator('.el-dialog__footer button', has_text='关闭').first.click()
            page.wait_for_timeout(500)
            clue_id = sql(f"select clue_id from ts_demand where demand_name='{name}'")
            clue_name = sql(f"select clue_name from ts_clue where clue_id={clue_id}")
            assert clue_id and clue_name, '需求未回填 clue_id'
            passed += 1

            PHASE[0] = 'clue-convert'
            print('== 6. 线索详情 → 转商机')
            goto(page, a.base, f'/crm/clue?clueId={clue_id}', '.el-table')
            drawer = dialog_of(page, '线索详情')
            page.wait_for_timeout(800)
            shot(page, 'clue_detail')
            drawer.locator('.el-dialog__footer button', has_text='转为商机').click()
            page.wait_for_timeout(600)
            cdlg = page.locator('.el-dialog:visible').filter(has_text='预计金额').first
            amt = cdlg.locator('.el-form-item', has_text='预计金额').locator('input')
            if not amt.input_value():
                amt.fill('500000')
            cdlg.locator('.el-form-item', has_text='预计签约').locator('input').fill(time.strftime('%Y-%m-%d', time.localtime(time.time() + 45 * 86400)))
            page.keyboard.press('Enter')
            page.wait_for_timeout(300)
            cdlg.locator('button', has_text='确认转化').click()
            page.wait_for_selector('.el-message-box', timeout=10000)
            page.locator('.el-message-box button', has_text='留在本页').click()
            page.wait_for_timeout(1200)
            opp_id = sql(f"select opportunity_id from ts_clue where clue_id={clue_id}")
            assert opp_id, '线索未回链 opportunity_id'
            shot(page, 'clue_converted')
            passed += 1

            PHASE[0] = 'win'
            print('== 7. 商机赢单关联一期订单 → 项目自动生成')
            goto(page, a.base, f'/crm/opportunity?opportunityId={opp_id}', '.el-table')
            odr = dialog_of(page, '商机详情')
            page.wait_for_timeout(800)
            shot(page, 'opp_detail')
            odr.locator('.el-dialog__footer button', has_text='赢单').click()
            wdlg = page.locator('.el-dialog:visible').filter(has_text='关联订单并生成项目').first
            wdlg.wait_for(state='visible', timeout=10000)
            wdlg.locator('.order-picker input').first.fill('')
            page.keyboard.press('Enter')
            page.wait_for_timeout(1500)
            orows = wdlg.locator('.order-picker .el-table__row')
            if orows.count() == 0:
                skipped.append('7 赢单关联订单：一期订单数据为空（WA 种子合入前预期），跳过')
                shot(page, 'win_no_orders')
                page.keyboard.press('Escape')
                page.wait_for_timeout(400)
            else:
                orows.first.click()
                page.wait_for_timeout(400)
                shot(page, 'win_dialog')
                wdlg.locator('button', has_text='确认赢单').click()
                page.wait_for_selector('.el-message-box', timeout=15000)
                page.locator('.el-message-box button', has_text='留在本页').click()
                page.wait_for_timeout(1500)
                prow = sql(f"select project_status from ts_project where opportunity_id={opp_id}")
                assert prow == 'PENDING', f'项目未自动生成: {prow}'
                goto(page, a.base, '/crm/project', '.el-table')
                shot(page, 'project_list')
                passed += 1

            PHASE[0] = 'task-create'
            print('== 8. ts_admin 创建任务分派给卖方伙伴（接口直调）')
            logout(page, a.base)
            login(page, a.base, a.redis_pwd, 'ts_admin', 'admin123')
            partner_id = sql("select partner_id from ts_partner where account_user_id=(select user_id from sys_user where user_name='ts_seller') and coop_status='ACTIVE' limit 1", 'trustspace_p1') \
                or sql("select partner_id from ts_partner where account_user_id=1006 and coop_status='ACTIVE' limit 1")
            assert partner_id, '未找到 ts_seller 绑定的 ACTIVE 伙伴'
            res = api(page, 'POST', '/trustspace/task/create', {
                'spaceId': 1001, 'title': task_title, 'taskType': 'MATERIAL', 'priority': 'HIGH',
                'deadline': '2030-12-31 18:00:00', 'description': 'R12 E2E 自动化任务，可删除。',
                'receivers': [{'receiverType': 'PARTNER', 'partnerId': int(partner_id)}]})
            assert res.get('code') == 200, f'创建任务失败: {res}'
            page.goto(a.base + '/space-admin/eco/task')
            page.wait_for_selector('.el-table', timeout=20000)
            page.wait_for_timeout(1000)
            assert page.locator('.el-table__row', has_text=task_title).count(), 'P20 任务列表未出现新任务'
            shot(page, 'task_created')
            passed += 1

            PHASE[0] = 'task-accept'
            print('== 9. ts_seller 我的任务 → 受理')
            logout(page, a.base)
            login(page, a.base, a.redis_pwd, 'ts_seller', 'admin123')
            goto(page, a.base, '/task/my', '.el-table')
            row = page.locator('.el-table__row', has_text=task_title).first
            assert row.count(), '我的任务未看到新任务'
            shot(page, 'my_task_list')
            row.locator('button', has_text='受理').click()
            page.wait_for_timeout(400)
            page.locator('.el-message-box button', has_text='确定').click()
            page.wait_for_timeout(1500)
            row = page.locator('.el-table__row', has_text=task_title).first
            assert '进行中' in row.inner_text(), '受理后状态不是进行中'
            shot(page, 'my_task_accepted')
            passed += 1

            PHASE[0] = 'task-progress'
            print('== 10. 进度填报 60%')
            row.locator('button', has_text='填报进度').click()
            pdlg = dialog_of(page, '填报进度')
            pdlg.locator('.el-input-number input').fill('60')
            pdlg.locator('textarea').fill('R12 E2E：已完成资料收集 60%')
            shot(page, 'my_task_progress_dialog')
            pdlg.locator('.el-dialog__footer button', has_text='保存').click()
            page.wait_for_timeout(1500)
            task_id = sql(f"select task_id from ts_task where title='{task_title}'")
            prog = sql(f"select max(progress) from ts_task_receiver where task_id={task_id}")
            assert prog == '60', f'进度未写入: {prog}'
            shot(page, 'my_task_progress_saved')
            passed += 1

            PHASE[0] = 'task-deliver'
            print('== 11. 上传交付物并提交验收（沙箱无 MinIO：弹窗打开后用种子 ossId 直调接口）')
            row = page.locator('.el-table__row', has_text=task_title).first
            row.locator('button', has_text='上传交付物').click()
            page.wait_for_selector('.el-dialog:visible', timeout=10000)
            page.wait_for_timeout(500)
            shot(page, 'my_task_deliver_dialog')
            page.keyboard.press('Escape')
            page.wait_for_timeout(300)
            res = api(page, 'POST', '/trustspace/task/deliver', {'taskId': str(task_id), 'ossIds': [5003], 'opinion': 'R12 E2E 交付 v1'})
            assert res.get('code') == 200, f'交付失败: {res}'
            page.reload()
            page.wait_for_selector('.el-table', timeout=20000)
            page.wait_for_timeout(1000)
            row = page.locator('.el-table__row', has_text=task_title).first
            assert '待验收' in row.inner_text() or '已提交' in row.inner_text(), f'提交后状态异常: {row.inner_text()[:80]}'
            shot(page, 'my_task_submitted')
            passed += 1

            PHASE[0] = 'workbench-message'
            print('== 12. 工作台「站内信」→ 消息中心；知识详情页面态 ?view=page')
            logout(page, a.base)
            login(page, a.base, a.redis_pwd, 'ts_leader', 'admin123')
            goto(page, a.base, '/workbench', '.stat-card')
            shot(page, 'eco_workbench')
            page.locator('.ts-page-head__extra button', has_text='站内信').click()
            page.wait_for_url(lambda u: '/space-admin/eco/message' in u, timeout=10000)
            page.wait_for_timeout(1200)
            shot(page, 'message_center')
            # 回归 e2e_w4_demand 第 14 步选择器：列表 b.link → .knowledge-detail-dialog → 「独立页面」→ 页面态（R12：URL 为 ?view=page&knowledgeId=，不再是 /knowledge/:id）
            goto(page, a.base, '/support/knowledge', '.el-table')
            page.locator('.el-table__row').first.locator('b.link').click()
            page.wait_for_selector('.knowledge-detail-dialog', timeout=10000)
            page.wait_for_timeout(600)
            page.locator('.knowledge-detail-dialog').last.locator('button', has_text='独立页面').click()
            page.wait_for_url(lambda u: 'view=page' in u and 'knowledgeId=' in u, timeout=10000)
            page.wait_for_selector('.knowledge-page', timeout=20000)
            page.wait_for_timeout(800)
            assert '阅读' in page.inner_text('body'), '知识详情页面态渲染异常'
            shot(page, 'knowledge_page_mode')
            page.locator('.ts-page-head__extra button', has_text='返回知识库').click()
            page.wait_for_timeout(1000)
            assert page.locator('.col-tree__item').count() >= 1, '返回知识库列表失败'
            passed += 1
        finally:
            shot(page, 'final')
            browser.close()
            cleanup()

    print('\n== 步骤通过：', passed, ' 跳过：', skipped or '无', ' 截图：', SHOTS)
    print('== 控制台/请求异常：', len(ERRORS))
    for e in ERRORS:
        print('   ', e[:300])
    sys.exit(1 if ERRORS else 0)


if __name__ == '__main__':
    main()
