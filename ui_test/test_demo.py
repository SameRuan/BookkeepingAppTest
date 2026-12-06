import time
from hypium import UiDriver, BY

print("====== 开始执行 UI 自动化测试 ======")

print("正在连接模拟器...")
driver = UiDriver.connect(device_sn="127.0.0.1:5555")

try:
    print("清理环境，强制关闭 App...")
    driver.stop_app('com.example.jizhangapp')
    time.sleep(2)

    print("启动记账本 App...")
    driver.start_app('com.example.jizhangapp')

    # 死等 5 秒，给页面渲染留足时间
    print("等待页面加载...")
    time.sleep(5)

    print("通过 ID 定位：输入账号 admin...")
    driver.touch(BY.id('login_username'))
    driver.input_text(BY.id('login_username'), 'admin')
    time.sleep(1)

    print("通过 ID 定位：输入密码 123456...")
    driver.touch(BY.id('login_password'))
    driver.input_text(BY.id('login_password'), '123456')
    time.sleep(1)

    print("收起软键盘...")
    driver.press_key(2)
    time.sleep(1.5)

    print("通过 ID 定位：点击登录按钮...")
    driver.touch(BY.id('btn_login'))

    print("等待页面跳转...")
    # 死等 5 秒，给网络请求和页面跳转留时间
    time.sleep(5)

    print("验证是否成功进入主界面...")
    # 真实的断言
    assert driver.check_component_exist(BY.id('tab_0')), "登录失败，未找到主界面的账本Tab！"

    print("\n✅ 测试通过！已成功登录并进入主界面！")

except AssertionError as ae:
    print(f"\n❌ 断言失败: {ae}")
except Exception as e:
    print(f"\n❌ 运行发生异常: {e}")

finally:
    print("====== 测试结束 ======")