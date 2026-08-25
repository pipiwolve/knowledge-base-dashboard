# 📚 知识库看板 - GitHub Pages 数据同步

本仓库用于通过 **GitHub Pages** 托管 `dashboardData.json`，让秒哒看板能够实时获取知识库的最新统计数据。

---

## 🚀 快速开始

### 1. 在 GitHub 创建仓库

- 登录 [github.com](https://github.com)
- 新建仓库：`knowledge-base-dashboard`
- **重要**：设置为 **Public**（公开仓库）
- 勾选 **Add a README file**

### 2. 克隆仓库到本地

```bash
# 请将 <your-username> 替换为你的 GitHub 用户名
git clone https://github.com/<your-username>/knowledge-base-dashboard.git ~/github/knowledge-base-dashboard
```

### 3. 初始化仓库内容

将本目录下的两个文件复制到仓库中：

```bash
cp index.html ~/github/knowledge-base-dashboard/
cp -r .github ~/github/knowledge-base-dashboard/
```

### 4. 推送并启用 Pages

```bash
cd ~/github/knowledge-base-dashboard
git add .
git commit -m "init: 初始化知识库看板数据页"
git push origin main
```

在 GitHub 仓库页面 → Settings → Pages → Source 选择 `GitHub Actions`。

### 5. 配置同步脚本

编辑 `sync-to-github.sh` 中的 `GITHUB_REPO_DIR` 路径：

```bash
# 打开脚本并修改第15行
vi /Users/chenpengjian/Documents/百度项目管理/baidu/.workbuddy/github-pages-config/sync-to-github.sh
```

修改为实际的仓库路径（如果你克隆到了其他地方）。

### 6. 第一次手动运行

```bash
# 给脚本执行权限
chmod +x /Users/chenpengjian/Documents/百度项目管理/baidu/.workbuddy/github-pages-config/sync-to-github.sh

# 运行
/Users/chenpengjian/Documents/百度项目管理/baidu/.workbuddy/github-pages-config/sync-to-github.sh
```

---

## 📡 数据接口

数据推送后，秒哒看板可以通过以下 URL 获取实时 JSON：

```
https://<your-username>.github.io/knowledge-base-dashboard/dashboardData.json
```

示例：
```
https://jacky12ppp.github.io/knowledge-base-dashboard/dashboardData.json
```

---

## ⚙️ 秒哒看板改造

在秒哒看板的 App.tsx 中，将硬编码的 `dashboardData` 替换为动态 fetch：

```typescript
// App.tsx 顶部添加状态
const [dashboardData, setDashboardData] = useState<any>(null);
const [isLoading, setIsLoading] = useState(true);
const [loadError, setLoadError] = useState(false);

// 你的 GitHub Pages 数据 URL（替换为你的用户名）
const DATA_URL = 'https://<your-username>.github.io/knowledge-base-dashboard/dashboardData.json';

// useEffect 中加载数据
useEffect(() => {
  const fetchData = async () => {
    try {
      const response = await fetch(DATA_URL, { cache: 'no-store' });
      if (!response.ok) throw new Error('fetch failed');
      const data = await response.json();
      setDashboardData(data);
      setLoadError(false);
    } catch (err) {
      console.warn('GitHub 数据加载失败，使用本地缓存:', err);
      setLoadError(true);
      // 回退到硬编码数据
      setDashboardData(FALLBACK_DATA);
    } finally {
      setIsLoading(false);
    }
  };

  fetchData();
}, []);
```

---

## 🔄 自动同步

同步脚本已经集成到 DuMate 定时任务中：

| 任务 | 时间 | 动作 |
|------|------|------|
| 每日数据同步 | 每天 22:00 | 扫描知识库 → 生成 JSON → 推送 GitHub |
| 每周全量备份 | 每周日 02:00 | 打包知识库 → 上传到百度网盘 |

---

## 🎨 设计风格

- 背景：暖米色 `#FAF9F5`
- 强调色：赤陶色 `#D97757`
- 标题字体：Georgia 衬线体
- 圆角：8px
- 边框：1px 暖灰 `#E8E6DD`
