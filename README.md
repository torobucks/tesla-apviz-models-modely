# Tesla 车机 AP 可视化自车模型 —— Model Y（Intel Atom / MCU2）版

> **这是 [DooperJ/tesla-apviz-models](https://github.com/DooperJ/tesla-apviz-models) 的车型适配分支。**
> 原项目只适配 Tesla **Model 3**（`load_ego:MODEL_3`，加载 `res://Ego/3/Model_3.tscn`），本仓库把两款 2026 规则 F1 自车模型改成
> **Model Y**（`load_ego:MODEL_Y`，加载 `res://Ego/Y/Model_Y_High.tscn`）可以直接用。模型资产、动效、涂装全部来自原作者，
> 本仓库只做车型适配，不含任何 Tesla 原厂资产。

| 编号 | 模型 | 版本 | 车手 | 适配车型 |
| --- | --- | --- | --- | --- |
| `rb22y` | Red Bull RB22 | v1.3 | 维斯塔潘 #3 | Model Y（MCU2） |
| `sf26y` | Ferrari SF-26 | v1.1 | 汉密尔顿 #44 | Model Y（MCU2） |

同一时间只能使用其中一款。

## 和上游的区别

| 项 | 上游（Model 3） | 本仓库（Model Y） |
| --- | --- | --- |
| `requires.cars` | `["MODEL_3"]` | `["MODEL_Y"]` |
| 替换的原厂文件 | `Ego/3/Model_3.tscn` | `Ego/Y/Model_Y_High.tscn` |
| 新增的文件 | 54 个（`.import/F1_*.stex` 5 个 + `Ego/F1/**` 49 个） | 完全相同 |
| 原厂 `Ego/3/Model_3.tscn` | 被替换 | **不动** |
| 已测固件原包 SHA-256 | `de19bdb3…` / `a2581d40…` | `de19bdb307f9d75a5684745602d7da0356d2a789592e6d827d0462460f74bcce`（2026.26.200.11） |

适配原理：Model Y 的自车场景文件名就是 `Ego/Y/Model_Y_High.tscn`，而 F1 场景的对外接口全部通过 ROOT 节点导出的 NodePath
（`body_path`、`trunk_path`、`wheel_model_path_override`、`charge_port_path`、`marker_locators_paths` 等 100 余项）指向自身层级，
`Model_Y.gd` 本身是 `Model_3.gd` 的子类。所以把 F1 场景以 `Ego/Y/Model_Y_High.tscn` 这个名字放进包，替换掉原厂同名场景即可，
其余 54 个资产照原样追加，原厂 `Ego/3/Model_3.tscn` 一个字都不需要改。

## 安装（推荐：车机应用内一键切换）

配套应用：[MCU2-Model-Manager（车辆模型）](https://github.com/DooperJ/MCU2-Model-Manager)。
在车机里订阅本仓库后，模型页会出现 `F1 RB22 (Model Y)`、`F1 SF-26 (Model Y)` 两张卡，可预览 360°，点「使用」即自动
合成包 → bind mount → 重启 apviz → 校验出帧，失败自动换回原厂模型。

1. 车辆模型 App → 订阅 → 添加本仓库地址（`https://github.com/<你的账号>/tesla-apviz-models-modely`）。
2. 模型页点卡片 → 「使用」。切换过程在 **P 挡**下进行，画面黑十几秒属正常。

> 已实测：应用日志 `package for sf26y made: …, 1 files changed, 54 new` → `已换成 F1 SF-26 (Model Y)`，
> `load_ego:MODEL_Y` → `res://Ego/Y/Model_Y_High.tscn` → `added ego vehicle`，出帧正常。

## 手动合并（不想装应用时）

与上游流程一致，只把要覆盖的文件换成 Model Y 的那个：

```bash
# 1. 以原厂包副本为基准
cp /usr/tesla/UI/assets/ap_visualization.zip ~/ap_visualization_modely.zip

# 2. 把 models/rb22y/resources/ 的内容写入 zip 根目录
#    覆盖 1 个：Ego/Y/Model_Y_High.tscn
#    新增 54 个：.import/F1_*.stex（5 个）+ Ego/F1/**（49 个）
#    注意：.import/ 是隐藏目录，别用 * 通配漏掉；不要把 resources/ 这层套进 zip

# 3. 校验：条目数应比原包正好 +54，且 unzip -t 无错
unzip -t ~/ap_visualization_modely.zip && unzip -l ~/ap_visualization_modely.zip | tail -1

# 4. 挂载生效（P 挡）
mount --bind ~/ap_visualization_modely.zip /usr/tesla/UI/assets/ap_visualization.zip
sv restart apviz

# 5. 还原原厂
umount -l /usr/tesla/UI/assets/ap_visualization.zip && sv restart apviz
```

## 仓库结构

```
.
├── apviz.json          # 模型清单（名称、版本、适用范围、文件校验值），供车机应用读取
├── models/
│   ├── rb22y/
│   │   ├── preview/    # 预览图（72 张 360° 环绕 + 6 张动作图）
│   │   └── resources/  # 内部路径与 ap_visualization.zip 根目录一一对应，共 55 个文件
│   │       ├── .import/      # [新增 5 个] 预编译 S3TC 贴图（隐藏目录，合并时切勿遗漏）
│   │       └── Ego/
│   │           ├── Y/Model_Y_High.tscn   # [替换] 自车场景装配与动画定义
│   │           └── F1/                   # [新增 49 个] 车轮、网格、材质、刹车、脚本与 .import 描述
│   └── sf26y/          # Ferrari SF-26，结构与 rb22y 相同（共 55 个文件）
└── README.md
```

每款模型 **55 个文件**：替换原包 1 个，新增 54 个，其余原包文件全部保持不变。

## 适用前提

- **车机硬件**：仅限 Intel Atom（MCU2），不适用于 AMD Ryzen（MCU3）。
- **车型**：Tesla Model Y（`load_ego:MODEL_Y`）。Model 3 请用上游原仓库。
- **轮毂配置**：不限，任何轮毂配置都显示 F1 车轮。
- **引擎**：Godot 3.2.2 运行时的 `ap_visualization.zip`。
- **权限**：需自行具备车机 root SSH（能读写 `/home`、`mount --bind`、`sv restart apviz`）。
- **其他固件**：原包 SHA-256 与上表不同也能试，应用会先检查所需原厂文件是否齐备并在切换前提示；手动装请务必先备份。

## 车灯与动作映射

与原项目完全一致，详见 [上游 README](https://github.com/DooperJ/tesla-apviz-models#灯光与动作映射)。摘要：
日行灯 → 前翼端板白灯条；刹车 → 车尾椭圆红灯 + 尾翼端板竖灯 + 四轮刹车盘发红；转向 → 后视镜外侧琥珀灯 + 尾翼端板灯带上段；
后雾灯 → 1 Hz 脉冲（F1 雨灯）；倒车 → 端板灯带下段冰白 + 地面光斑；开前备箱 → 前翼襟翼偏转 21°；
开后备箱 → 尾翼上层襟翼翻转（RB22 160°/中央立柱托举，SF-26 155°/端板内置执行器）；开门 → 对应车轮向外拔出（进站换胎效果）。

## 免责声明

- 本项目为个人非商业车迷自制 Mod，仅供学习与技术研究；**模型资产版权归 [DooperJ](https://github.com/DooperJ/tesla-apviz-models) 所有**，本仓库仅提供车型适配。
- 与 Tesla, Inc.、Red Bull Racing、Scuderia Ferrari 及涂装中出现的任何品牌均无官方关联。
- 修改车机系统文件存在风险，操作前请充分理解步骤并自行承担后果。
